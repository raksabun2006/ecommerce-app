import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/app_strings.dart';
import '../core/user_role.dart';
import '../models/admin_models.dart';
import '../models/auth_models.dart';
import '../models/product.dart';
import '../models/store_models.dart';
import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../services/commerce_service.dart';
import '../services/store_service.dart';

class AppState extends ChangeNotifier {
  static const _kAccessToken = 'mart_access_token';
  static const _kRefreshToken = 'mart_refresh_token';
  static const _kUserJson = 'mart_user_json';
  static const _kIsKhmer = 'mart_is_khmer';
  static const _kHasSeenWelcome = 'mart_has_seen_welcome';

  final ApiClient apiClient = ApiClient();
  late final AuthService authService;
  late final StoreService storeService;
  late final CommerceService commerceService;
  late final AdminService adminService;

  bool isInitializing = true;
  bool isKhmer = true;
  bool hasSeenWelcome = true;

  // Auth & Role
  String? _accessToken;
  String? _refreshToken;
  UserProfile? user;
  bool _backofficeMode = false;
  int customerTabIndex = 0;

  // Public Store Catalog
  bool isLoadingStore = false;
  String? storeError;
  List<Product> products = const [];
  List<ProductCategory> categories = const [];
  List<DiscountPromotion> promotions = const [];
  List<DeliveryZone> deliveryZones = const [];

  // Authenticated Customer Data
  bool isLoadingUserData = false;
  CartModel cart = const CartModel.empty();
  WishlistModel wishlist = const WishlistModel.empty();
  List<OrderModel> orders = const [];
  List<CustomerAddress> addresses = const [];
  CustomerDashboard? dashboard;
  LoyaltyAccount? loyalty;
  List<CustomerNotification> notifications = const [];
  int unreadNotifications = 0;

  // Role-Based Backoffice Data (Staff / Manager / Admin)
  bool isLoadingAdminData = false;
  OrderStatistics? orderStats;
  FinancialDashboard? financialDashboard;
  List<OrderModel> adminOrders = const [];
  List<Product> adminProducts = const [];
  List<InventoryItem> lowStockItems = const [];
  List<StaffMember> staffList = const [];
  List<CustomerSummary> customersList = const [];

  AppState() {
    authService = AuthService(apiClient);
    storeService = StoreService(apiClient);
    commerceService = CommerceService(apiClient);
    adminService = AdminService(apiClient);

    apiClient.configureAuth(
      tokenGetter: () => _accessToken,
      onUnauthorizedRefresh: _tryRefreshToken,
    );
  }

  AppStrings get s => AppStrings(isKhmer);
  bool get isLoggedIn => _accessToken != null && _accessToken!.isNotEmpty;
  UserRole get currentRole =>
      isLoggedIn && user != null ? user!.userRole : UserRole.guest;
  bool get isBackofficeMode => currentRole.isBackoffice && _backofficeMode;

  @visibleForTesting
  void setTestSession({
    required String token,
    required UserProfile profile,
  }) {
    _accessToken = token;
    user = profile;
    _backofficeMode = profile.userRole.isBackoffice;
    notifyListeners();
  }

  void setCustomerTab(int index) {
    final clamped = index.clamp(0, 4);
    if (customerTabIndex == clamped) return;
    customerTabIndex = clamped;
    notifyListeners();
  }

  int cartQuantityFor(String productId) {
    int total = 0;
    for (final item in cart.items) {
      if (item.productId == productId) {
        total += item.quantity;
      }
    }
    return total;
  }

  void setBackofficeMode(bool enabled) {
    if (!currentRole.isBackoffice) {
      _backofficeMode = false;
      notifyListeners();
      return;
    }
    _backofficeMode = enabled;
    notifyListeners();
    if (enabled) {
      refreshAdminData();
    }
  }

  Future<void> init() async {
    isInitializing = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      isKhmer = prefs.getBool(_kIsKhmer) ?? true;
      hasSeenWelcome = prefs.getBool(_kHasSeenWelcome) ?? false;
      _accessToken = prefs.getString(_kAccessToken);
      _refreshToken = prefs.getString(_kRefreshToken);

      final userStr = prefs.getString(_kUserJson);
      if (userStr != null && userStr.isNotEmpty) {
        try {
          user = UserProfile.fromJson(
            jsonDecode(userStr) as Map<String, dynamic>,
          );
          _backofficeMode = user!.userRole.isBackoffice;
        } catch (_) {}
      }
    } catch (_) {
      hasSeenWelcome = false;
    }

    isInitializing = false;
    notifyListeners();

    await refreshStoreData();
    if (isLoggedIn) {
      await refreshUserData();
      if (currentRole.isBackoffice) {
        await refreshAdminData();
      }
    }
  }

  Future<void> completeWelcome() async {
    if (hasSeenWelcome) return;
    hasSeenWelcome = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kHasSeenWelcome, true);
    } catch (_) {}
  }

  Future<void> toggleLanguage() async {
    isKhmer = !isKhmer;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kIsKhmer, isKhmer);
    } catch (_) {}
  }

  Future<void> _persistSession(AuthSession session) async {
    _accessToken = session.accessToken;
    if (session.refreshToken != null && session.refreshToken!.isNotEmpty) {
      _refreshToken = session.refreshToken;
    }
    user = session.user;
    _backofficeMode = session.user.userRole.isBackoffice;
    hasSeenWelcome = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccessToken, session.accessToken);
    await prefs.setBool(_kHasSeenWelcome, true);
    if (_refreshToken != null) {
      await prefs.setString(_kRefreshToken, _refreshToken!);
    }
    await prefs.setString(_kUserJson, jsonEncode(session.user.toJson()));
  }

  Future<String?> _tryRefreshToken() async {
    if (_refreshToken == null || _refreshToken!.isEmpty) return null;
    try {
      final session = await authService.refreshToken(_refreshToken!);
      if (session.accessToken.isNotEmpty) {
        await _persistSession(session);
        notifyListeners();
        return session.accessToken;
      }
    } catch (_) {
      await logout(silent: true);
    }
    return null;
  }

  // --- Public Store Data ---
  Future<void> refreshStoreData({String? category}) async {
    isLoadingStore = true;
    storeError = null;
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        storeService.getProducts(category: category, page: 0, size: 100),
        storeService.getCategories().catchError((_) => <ProductCategory>[]),
        storeService
            .getActiveDiscounts()
            .catchError((_) => <DiscountPromotion>[]),
        storeService.getDeliveryZones().catchError((_) => <DeliveryZone>[]),
      ]);

      final paged = results[0] as PagedResponse<Product>;
      products = paged.content;
      categories = results[1] as List<ProductCategory>;
      promotions = results[2] as List<DiscountPromotion>;
      deliveryZones = results[3] as List<DeliveryZone>;
    } catch (e) {
      storeError = ApiClient.extractErrorMessage(e, isKhmer: isKhmer);
    } finally {
      isLoadingStore = false;
      notifyListeners();
    }
  }

  Future<Product?> lookupBarcode(String barcode) async {
    return storeService.getProductByBarcode(barcode);
  }

  // --- Auth Actions ---
  Future<void> login({
    required String username,
    required String password,
  }) async {
    final session = await authService.login(
      username: username,
      password: password,
    );
    if (session.accessToken.isEmpty) {
      throw Exception(
        isKhmer
            ? 'មិនទទួលបាន Token ចូលគណនីទេ'
            : 'Authentication token was not returned.',
      );
    }
    await _persistSession(session);
    notifyListeners();
    await refreshUserData();
    if (currentRole.isBackoffice) {
      _backofficeMode = true;
      await refreshAdminData();
    }
  }

  GoogleSignIn _createGoogleSignIn() {
    return GoogleSignIn(
      scopes: const ['email', 'profile'],
      serverClientId: ApiConfig.googleServerClientId.isNotEmpty
          ? ApiConfig.googleServerClientId
          : null,
    );
  }

  /// Signs in with Google and exchanges the Google ID token at `/auth/google`.
  /// Returns `false` if the user cancelled the Google picker.
  Future<bool> signInWithGoogle() async {
    final googleSignIn = _createGoogleSignIn();
    try {
      await googleSignIn.signOut();
    } catch (_) {}

    final GoogleSignInAccount? account;
    try {
      account = await googleSignIn.signIn();
    } on MissingPluginException {
      throw Exception(
        isKhmer
            ? 'សូមបិទកម្មវិធី ហើយ Run ឡើងវិញពេញលេញ (Stop & Run) ដើម្បីដំណើរការ Google Sign-In។'
            : 'Please stop and do a full rebuild (Stop & Run) to initialize the native Google Sign-In plugin.',
      );
    } on PlatformException catch (e) {
      throw Exception(
        e.message ??
            (isKhmer
                ? 'មិនអាចចូលគណនី Google បានទេ (${e.code})'
                : 'Google Sign-In failed (${e.code}).'),
      );
    }
    if (account == null) {
      return false; // User cancelled
    }

    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception(
        isKhmer
            ? 'មិនទទួលបាន Google ID Token ទេ។ សូមកំណត់ GOOGLE_CLIENT_ID (Web Client ID) ក្នុង ApiConfig និងបន្ថែម SHA-1 ក្នុង Google Cloud Console។'
            : 'Google ID token is missing. Please configure ApiConfig.googleServerClientId (Web Client ID) and your Android SHA-1 in Google Cloud Console.',
      );
    }

    final session = await authService.loginWithGoogle(idToken);
    if (session.accessToken.isEmpty) {
      throw Exception(
        isKhmer
            ? 'មិនទទួលបាន Token ចូលគណនីទេ'
            : 'Authentication token was not returned.',
      );
    }
    await _persistSession(session);
    notifyListeners();
    await refreshUserData();
    if (currentRole.isBackoffice) {
      _backofficeMode = true;
      await refreshAdminData();
    }
    return true;
  }

  Future<RegisterResult> register({
    required String username,
    required String displayName,
    required String email,
    required String phone,
    required String password,
  }) async {
    return authService.register(
      username: username,
      displayName: displayName,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<String> forgotPassword(String email) {
    return authService.forgotPassword(email);
  }

  Future<void> updateProfile({
    required String displayName,
    required String email,
    required String phoneNumber,
  }) async {
    final updated = await authService.updateProfile(
      displayName: displayName,
      email: email,
      phoneNumber: phoneNumber,
    );
    user = updated;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserJson, jsonEncode(updated.toJson()));
    notifyListeners();
  }

  Future<void> logout({bool silent = false}) async {
    if (!silent && isLoggedIn) {
      await authService.logout();
      try {
        await _createGoogleSignIn().signOut();
      } catch (_) {}
    }
    _accessToken = null;
    _refreshToken = null;
    user = null;
    _backofficeMode = false;
    customerTabIndex = 0;
    cart = const CartModel.empty();
    wishlist = const WishlistModel.empty();
    orders = const [];
    addresses = const [];
    dashboard = null;
    loyalty = null;
    notifications = const [];
    unreadNotifications = 0;

    orderStats = null;
    financialDashboard = null;
    adminOrders = const [];
    adminProducts = const [];
    lowStockItems = const [];
    staffList = const [];
    customersList = const [];

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAccessToken);
    await prefs.remove(_kRefreshToken);
    await prefs.remove(_kUserJson);
    notifyListeners();
  }

  // --- Authenticated Customer Data ---
  Future<void> refreshUserData() async {
    if (!isLoggedIn) return;
    isLoadingUserData = true;
    notifyListeners();

    await Future.wait<void>([
      authService.getProfile().then<void>((p) async {
        user = p;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_kUserJson, jsonEncode(p.toJson()));
      }).catchError((_) {}),
      commerceService.getCart().then<void>((c) => cart = c).catchError((_) {}),
      commerceService
          .getWishlist()
          .then<void>((w) => wishlist = w)
          .catchError((_) {}),
      commerceService
          .getMyOrders()
          .then<void>((o) => orders = o.content)
          .catchError((_) {}),
      commerceService
          .getAddresses()
          .then<void>((a) => addresses = a)
          .catchError((_) {}),
      commerceService
          .getDashboard()
          .then<void>((d) => dashboard = d)
          .catchError((_) {}),
      commerceService
          .getLoyaltyAccount()
          .then<void>((l) => loyalty = l)
          .catchError((_) {}),
      commerceService
          .getNotifications()
          .then<void>((n) => notifications = n.content)
          .catchError((_) {}),
      commerceService
          .getUnreadNotificationCount()
          .then<void>((cnt) => unreadNotifications = cnt)
          .catchError((_) {}),
    ]);

    isLoadingUserData = false;
    notifyListeners();
  }

  // --- Role-Based Backoffice Data (Staff / Manager / Admin) ---
  Future<void> refreshAdminData() async {
    if (!isLoggedIn || !currentRole.isBackoffice) return;
    isLoadingAdminData = true;
    notifyListeners();

    final role = currentRole;
    final tasks = <Future<void>>[];

    if (role.canManageOrders) {
      tasks.add(
        adminService
            .getOrderStatistics()
            .then<void>((s) => orderStats = s)
            .catchError((_) {}),
      );
      tasks.add(
        adminService
            .getAdminOrders()
            .then<void>((o) => adminOrders = o.content)
            .catchError((_) {}),
      );
    }
    if (role.canViewReports) {
      tasks.add(
        adminService
            .getFinancialDashboard()
            .then<void>((f) => financialDashboard = f)
            .catchError((_) {}),
      );
    }
    if (role.canCreateEditProducts) {
      tasks.add(
        adminService
            .getAdminProducts()
            .then<void>((p) => adminProducts = p.content)
            .catchError((_) {}),
      );
    }
    if (role.canManageStock) {
      tasks.add(
        adminService
            .getLowStockInventory()
            .then<void>((l) => lowStockItems = l)
            .catchError((_) {}),
      );
    }
    if (role.canViewCustomers) {
      tasks.add(
        adminService
            .getCustomers()
            .then<void>((c) => customersList = c)
            .catchError((_) {}),
      );
    }
    if (role.canManageStaff) {
      tasks.add(
        adminService
            .getStaffList()
            .then<void>((st) => staffList = st)
            .catchError((_) {}),
      );
    }

    await Future.wait(tasks);
    isLoadingAdminData = false;
    notifyListeners();
  }

  // --- Backoffice Actions ---
  Future<void> updateAdminOrderStatus({
    required String orderId,
    required String status,
    String? note,
  }) async {
    await adminService.updateOrderStatus(
      orderId: orderId,
      status: status,
      note: note,
    );
    await refreshAdminData();
  }

  Future<void> createAdminProduct({
    required String sku,
    required String barcode,
    required String name,
    required String imageUrl,
    required String description,
    required double price,
    required double costPrice,
    required int stockQuantity,
    ProductCategory? category,
    String status = 'ACTIVE',
  }) async {
    await adminService.createProduct(
      sku: sku,
      barcode: barcode,
      name: name,
      imageUrl: imageUrl,
      description: description,
      price: price,
      costPrice: costPrice,
      stockQuantity: stockQuantity,
      category: category,
      status: status,
    );
    await Future.wait([refreshAdminData(), refreshStoreData()]);
  }

  Future<void> updateAdminProduct({
    required String id,
    required String sku,
    required String barcode,
    required String name,
    required String imageUrl,
    required String description,
    required double price,
    required double costPrice,
    required int stockQuantity,
    ProductCategory? category,
    String status = 'ACTIVE',
  }) async {
    await adminService.updateProduct(
      id: id,
      sku: sku,
      barcode: barcode,
      name: name,
      imageUrl: imageUrl,
      description: description,
      price: price,
      costPrice: costPrice,
      stockQuantity: stockQuantity,
      category: category,
      status: status,
    );
    await Future.wait([refreshAdminData(), refreshStoreData()]);
  }

  Future<void> deleteAdminProduct(String id) async {
    await adminService.deleteProduct(id);
    await Future.wait([refreshAdminData(), refreshStoreData()]);
  }

  Future<void> createCategory(String name) async {
    await adminService.createCategory(name);
    await refreshStoreData();
  }

  Future<void> updateCategory({
    required String id,
    required String name,
  }) async {
    await adminService.updateCategory(id: id, name: name);
    await Future.wait([refreshStoreData(), refreshAdminData()]);
  }

  Future<void> deleteCategory(String id) async {
    await adminService.deleteCategory(id);
    await Future.wait([refreshStoreData(), refreshAdminData()]);
  }

  Future<void> adjustProductStock({
    required String productId,
    required String type,
    int? quantity,
    int? targetQuantity,
    String? reason,
  }) async {
    await adminService.updateProductStock(
      productId: productId,
      type: type,
      quantity: quantity,
      targetQuantity: targetQuantity,
      reason: reason,
    );
    await Future.wait([refreshAdminData(), refreshStoreData()]);
  }

  Future<void> createStaffMember({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await adminService.createStaff(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
    );
    await refreshAdminData();
  }

  Future<void> toggleStaffStatus(String id, bool active) async {
    await adminService.updateStaffStatus(id: id, active: active);
    await refreshAdminData();
  }

  // --- Cart Actions ---
  Future<void> addToCart(String productId, {int quantity = 1}) async {
    cart = await commerceService.addToCart(
      productId: productId,
      quantity: quantity,
    );
    notifyListeners();
  }

  Future<void> updateCartItemQuantity(String itemId, int quantity) async {
    if (quantity <= 0) {
      cart = await commerceService.removeCartItem(itemId);
    } else {
      cart = await commerceService.updateCartItem(
        itemId: itemId,
        quantity: quantity,
      );
    }
    notifyListeners();
  }

  Future<void> removeCartItem(String itemId) async {
    cart = await commerceService.removeCartItem(itemId);
    notifyListeners();
  }

  Future<void> clearCart() async {
    cart = await commerceService.clearCart();
    notifyListeners();
  }

  // --- Wishlist Actions ---
  Future<void> toggleWishlist(String productId) async {
    if (wishlist.containsProduct(productId)) {
      wishlist = await commerceService.removeFromWishlist(productId);
    } else {
      wishlist = await commerceService.addToWishlist(productId);
    }
    notifyListeners();
  }

  // --- Address Actions ---
  Future<CustomerAddress> createAddress({
    required String receiverName,
    required String phoneNumber,
    required String address,
    required String province,
    String district = '',
    String commune = '',
    String village = '',
    String note = '',
    bool defaultAddress = false,
  }) async {
    final created = await commerceService.createAddress(
      receiverName: receiverName,
      phoneNumber: phoneNumber,
      address: address,
      province: province,
      district: district,
      commune: commune,
      village: village,
      note: note,
      defaultAddress: defaultAddress,
    );
    addresses = await commerceService.getAddresses();
    notifyListeners();
    return created;
  }

  Future<void> deleteAddress(String id) async {
    await commerceService.deleteAddress(id);
    addresses = await commerceService.getAddresses();
    notifyListeners();
  }

  Future<void> setDefaultAddress(String id) async {
    await commerceService.setDefaultAddress(id);
    addresses = await commerceService.getAddresses();
    notifyListeners();
  }

  // --- Checkout & Orders ---
  Future<CouponValidation> validateCoupon(String code, double subtotal) {
    return commerceService.validateCoupon(code: code, subtotal: subtotal);
  }

  Future<CheckoutResult> checkout({
    String? deliveryAddressId,
    required String deliveryMethod,
    double? deliveryFee,
    String? couponCode,
    String? note,
  }) async {
    final result = await commerceService.checkout(
      deliveryAddressId: deliveryAddressId,
      deliveryMethod: deliveryMethod,
      deliveryFee: deliveryFee,
      couponCode: couponCode,
      note: note,
    );
    await refreshUserData();
    return result;
  }

  Future<void> cancelOrder(String orderId) async {
    await commerceService.cancelOrder(orderId);
    await refreshUserData();
  }

  Future<void> markAllNotificationsRead() async {
    await commerceService.markAllNotificationsRead();
    unreadNotifications = 0;
    final paged = await commerceService.getNotifications();
    notifications = paged.content;
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  /// Subscribes [context] to rebuild when [AppState] changes. Use only in build().
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }

  /// Reads [AppState] without registering a rebuild dependency.
  /// Use inside callbacks, async methods, initState, dialogs, and sheets.
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
