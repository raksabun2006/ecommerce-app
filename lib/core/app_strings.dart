class AppStrings {
  final bool isKhmer;

  const AppStrings(this.isKhmer);

  String t(String km, String en) => isKhmer ? km : en;

  // Brand
  String get appName => 'Ecommerce App';
  String get appTagline =>
      t('ទំនិញគុណភាព តម្លៃសមរម្យ ដឹកជញ្ជូនទូទាំងកម្ពុជា', 'Simple shopping across Cambodia');

  // Navigation
  String get navHome => t('ទំព័រដើម', 'Home');
  String get navExplore => t('ប្រភេទ', 'Explore');
  String get navCart => t('កន្ត្រក', 'Cart');
  String get navOrders => t('កម្ម៉ង់', 'Orders');
  String get navAccount => t('គណនី', 'Account');

  // Common
  String get all => t('ទាំងអស់', 'All');
  String get searchHint => t('ស្វែងរកទំនិញ ឬ បាកូដ...', 'Search products or barcode...');
  String get retry => t('ព្យាយាមម្តងទៀត', 'Retry');
  String get cancel => t('បោះបង់', 'Cancel');
  String get save => t('រក្សាទុក', 'Save');
  String get confirm => t('បញ្ជាក់', 'Confirm');
  String get loading => t('កំពុងផ្ទុកទិន្នន័យ...', 'Loading...');
  String get seeAll => t('មើលទាំងអស់', 'See All');
  String get inStock => t('មានក្នុងស្តុក', 'In Stock');
  String get outOfStock => t('អស់ស្តុក', 'Out of Stock');
  String get itemsLeft => t('នៅសល់', 'Left');
  String get addToCart => t('បន្ថែមចូលកន្ត្រក', 'Add to Cart');
  String get buyNow => t('ទិញឥឡូវនេះ', 'Buy Now');
  String get noData => t('មិនទាន់មានទិន្នន័យទេ', 'No data available');

  // Home
  String get welcomeGuest => t('សួស្តី អតិថិជនជាទីគោរព!', 'Welcome, Guest!');
  String get deliverToCambodia => t('ដឹកជញ្ជូនទូទាំង២៥រាជធានី-ខេត្ត', 'Delivery across all 25 provinces');
  String get hotPromotions => t('ប្រូម៉ូសិនពិសេស', 'Active Promotions');
  String get categories => t('ប្រភេទទំនិញ', 'Categories');
  String get featuredProducts => t('ទំនិញពេញនិយម', 'Featured Products');
  String get deliveryZones => t('តំបន់ដឹកជញ្ជូន', 'Delivery Zones');
  String get barcodeLookup => t('ស្វែងរកតាមបាកូដ', 'Barcode Lookup');

  // Auth
  String get login => t('ចូលគណនី', 'Sign In');
  String get register => t('បង្កើតគណនី', 'Create Account');
  String get logout => t('ចាកចេញ', 'Sign Out');
  String get usernameOrEmail => t('ឈ្មោះអ្នកប្រើ ឬ អ៊ីមែល', 'Username or Email');
  String get username => t('ឈ្មោះអ្នកប្រើ (Username)', 'Username');
  String get fullName => t('ឈ្មោះពេញ (ភាសាខ្មែរ ឬ អង់គ្លេស)', 'Full Name');
  String get email => t('អ៊ីមែល', 'Email Address');
  String get phone => t('លេខទូរស័ព្ទ (ឧ. +85512345678)', 'Phone Number (e.g. +85512345678)');
  String get password => t('ពាក្យសម្ងាត់', 'Password');
  String get confirmPassword => t('បញ្ជាក់ពាក្យសម្ងាត់', 'Confirm Password');
  String get forgotPassword => t('ភ្លេចពាក្យសម្ងាត់?', 'Forgot Password?');
  String get continueAsGuest => t('បន្តមើលទំនិញជាភ្ញៀវ', 'Continue as Guest');
  String get noAccountYet => t('មិនទាន់មានគណនីមែនទេ?', "Don't have an account?");
  String get alreadyHaveAccount => t('មានគណនីរួចហើយមែនទេ?', 'Already have an account?');
  String get loginRequired => t('សូមចូលគណនីជាមុនសិន', 'Please sign in first');
  String get loginRequiredDesc => t(
        'ចូលគណនី ឬ បង្កើតគណនីថ្មី ដើម្បីប្រើកន្ត្រកទំនិញ កម្ម៉ង់ទំនិញ និងសន្សំពិន្ទុ!',
        'Sign in or register to manage your cart, checkout with Bakong KHQR, and earn loyalty points!',
      );
  String get registerSuccess => t(
        'បង្កើតគណនីជោគជ័យ! សូមចូលគណនីរបស់អ្នក។',
        'Account created successfully! Please sign in.',
      );

  // Product Detail
  String get productDetails => t('ព័ត៌មានលម្អិតទំនិញ', 'Product Details');
  String get description => t('ការពិពណ៌នា', 'Description');
  String get noDescription => t('មិនមានការពិពណ៌នាបន្ថែមទេ', 'No additional description provided.');
  String get reviews => t('ការវាយតម្លៃពីអតិថិជន', 'Customer Reviews');
  String get writeReview => t('សរសេរការវាយតម្លៃ', 'Write a Review');
  String get noReviewsYet => t('មិនទាន់មានការវាយតម្លៃនៅឡើយទេ', 'No reviews yet');

  // Cart & Checkout
  String get myCart => t('កន្ត្រកទំនិញរបស់ខ្ញុំ', 'My Cart');
  String get emptyCart => t('កន្ត្រកទំនិញរបស់អ្នកទទេ', 'Your cart is empty');
  String get startShopping => t('ទៅមើលទំនិញ', 'Start Shopping');
  String get couponCode => t('កូដបញ្ចុះតម្លៃ (Coupon)', 'Coupon Code');
  String get apply => t('ប្រើកូដ', 'Apply');
  String get subtotal => t('សរុបរង', 'Subtotal');
  String get discount => t('បញ្ចុះតម្លៃ', 'Discount');
  String get deliveryFee => t('ថ្លៃដឹកជញ្ជូន', 'Delivery Fee');
  String get total => t('សរុបត្រូវបង់', 'Total');
  String get checkout => t('បញ្ជាទិញឥឡូវនេះ', 'Proceed to Checkout');
  String get deliveryMethod => t('វិធីសាស្ត្រទទួលទំនិញ', 'Delivery Method');
  String get homeDelivery => t('ដឹកជញ្ជូនដល់ទីតាំង', 'Home Delivery');
  String get storePickup => t('មកយកនៅហាងផ្ទាល់', 'Store Pickup');
  String get selectAddress => t('ជ្រើសរើសអាសយដ្ឋានដឹកជញ្ជូន', 'Delivery Address');
  String get addAddress => t('បន្ថែមអាសយដ្ឋានថ្មី', 'Add New Address');
  String get orderNote => t('កំណត់ចំណាំបន្ថែម (ស្រេចចិត្ត)', 'Order Note (optional)');

  // Bakong KHQR
  String get bakongKhqr => t('បង់ប្រាក់តាម Bakong KHQR', 'Bakong KHQR Payment');
  String get scanToPay => t('ស្កេន QR កូដតាមកម្មវិធីធនាគារកម្ពុជា', 'Scan with Bakong or any KHQR banking app');
  String get checkPaymentStatus => t('ពិនិត្យស្ថានភាពបង់ប្រាក់', 'Verify Payment Status');
  String get paymentPaid => t('បង់ប្រាក់ជោគជ័យ!', 'Payment Confirmed!');
  String get paymentPending => t('កំពុងរង់ចាំការបង់ប្រាក់...', 'Waiting for payment...');

  // Orders
  String get myOrders => t('ការកម្ម៉ង់របស់ខ្ញុំ', 'My Orders');
  String get noOrdersYet => t('អ្នកមិនទាន់មានការកម្ម៉ង់នៅឡើយទេ', 'You have no orders yet');
  String get payWithKhqr => t('បង់ប្រាក់ KHQR', 'Pay KHQR');
  String get cancelOrder => t('បោះបង់ការកម្ម៉ង់', 'Cancel Order');

  // Account
  String get myProfile => t('ព័ត៌មានគណនី', 'My Profile');
  String get editProfile => t('កែប្រែព័ត៌មានផ្ទាល់ខ្លួន', 'Edit Profile');
  String get wishlist => t('ទំនិញដែលចូលចិត្ត', 'Wishlist');
  String get myAddresses => t('អាសយដ្ឋានដឹកជញ្ជូន', 'Delivery Addresses');
  String get loyaltyPoints => t('ពិន្ទុសន្សំ', 'Loyalty Points');
  String get notifications => t('ការជូនដំណឹង', 'Notifications');
  String get language => t('ភាសា / Language', 'Language / ភាសា');
  String get totalOrders => t('ការកម្ម៉ង់សរុប', 'Total Orders');
  String get pendingOrders => t('កំពុងដំណើរការ', 'Pending');
  String get completedOrders => t('បានបញ្ចប់', 'Completed');
  String get totalSpent => t('ចំណាយសរុប', 'Total Spent');

  String orderStatusLabel(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING_PAYMENT':
        return t('រង់ចាំបង់ប្រាក់', 'Pending Payment');
      case 'PAID':
        return t('បានបង់ប្រាក់', 'Paid');
      case 'CONFIRMED':
        return t('បានបញ្ជាក់', 'Confirmed');
      case 'PREPARING':
        return t('កំពុងរៀបចំ', 'Preparing');
      case 'READY_FOR_DELIVERY':
      case 'READY':
        return t('រួចរាល់សម្រាប់ដឹក', 'Ready');
      case 'SHIPPED':
        return t('កំពុងដឹកជញ្ជូន', 'Shipped');
      case 'DELIVERED':
      case 'COMPLETED':
        return t('បានដឹកដល់', 'Delivered');
      case 'CANCELLED':
        return t('បានបោះបង់', 'Cancelled');
      case 'EXPIRED':
        return t('ផុតកំណត់', 'Expired');
      case 'REFUNDED':
        return t('បានបង្វិលប្រាក់', 'Refunded');
      default:
        return status;
    }
  }
}
