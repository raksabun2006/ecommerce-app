import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/constants/app_colors.dart';
import '../core/currency_formatter.dart';
import '../core/user_role.dart';
import '../models/store_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';

const List<String> kCambodiaProvinces = [
  'ភ្នំពេញ (Phnom Penh)',
  'សៀមរាប (Siem Reap)',
  'បាត់ដំបង (Battambang)',
  'ព្រះសីហនុ (Preah Sihanouk)',
  'កណ្តាល (Kandal)',
  'កំពង់ចាម (Kampong Cham)',
  'កំពត (Kampot)',
  'តាកែវ (Takeo)',
  'បន្ទាយមានជ័យ (Banteay Meanchey)',
  'ព្រៃវែង (Prey Veng)',
  'ស្វាយរៀង (Svay Rieng)',
  'កំពង់ស្ពឺ (Kampong Speu)',
  'កំពង់ឆ្នាំង (Kampong Chhnang)',
  'កំពង់ធំ (Kampong Thom)',
  'ពោធិ៍សាត់ (Pursat)',
  'ក្រចេះ (Kratie)',
  'កែប (Kep)',
  'កោះកុង (Koh Kong)',
];

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileDialog(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (_) => const _EditProfileDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;

    if (!state.isLoggedIn) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(s.navAccount),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 14),
              child: Center(child: LanguageToggleChip()),
            ),
          ],
        ),
        body: GuestAuthPrompt(
          icon: Icons.person_outline_rounded,
          promptContext: GuestPromptContext.account,
          onBrowseStore: () => state.setCustomerTab(0),
          onLogin: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          ),
          onRegister: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterScreen()),
          ),
        ),
      );
    }

    final user = state.user;
    final dash = state.dashboard;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(s.myProfile),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: state.refreshUserData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // User Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      (user?.bestName.isNotEmpty == true
                              ? user!.bestName[0]
                              : 'U')
                          .toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.bestName ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: state.currentRole.badgeColor,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                state.currentRole.icon,
                                size: 12,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                state.currentRole.label(isKhmer: state.isKhmer),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (user != null && user.email.isNotEmpty)
                          Text(
                            user.email,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showEditProfileDialog(context),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Backoffice Mode Switcher
            if (state.currentRole.isBackoffice) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        state.isBackofficeMode
                            ? Icons.storefront_rounded
                            : Icons.admin_panel_settings_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.isBackofficeMode
                                ? 'Customer Storefront'
                                : 'Management Console',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            state.isBackofficeMode
                                ? 'Preview and browse the store'
                                : 'Manage orders, stock & store',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: () =>
                          state.setBackofficeMode(!state.isBackofficeMode),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Text('Switch'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Customer Dashboard Stats
            if (dash != null) ...[
              Row(
                children: [
                  Expanded(
                    child: _statTile(
                      s.totalOrders,
                      '${dash.totalOrders}',
                      Icons.shopping_bag_outlined,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statTile(
                      s.pendingOrders,
                      '${dash.pendingOrders}',
                      Icons.hourglass_top_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statTile(
                      s.totalSpent,
                      CurrencyFormatter.usd(dash.totalSpent),
                      Icons.payments_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],

            // Profile Menu Items
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('My Orders'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => state.setCustomerTab(3),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.favorite_outline_rounded,
                      color: AppColors.error,
                    ),
                    title: Text(s.wishlist),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${state.wishlist.totalItems}'),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WishlistScreen()),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(s.myAddresses),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${state.addresses.length}'),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddressesScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.settings_outlined,
                      color: AppColors.textPrimary,
                    ),
                    title: const Text('Settings'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                await state.logout();
                if (!context.mounted) return;
                showAppSnackBar(
                  context,
                  'Signed out successfully',
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text('Logout', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _darkMode = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  value: _pushNotifications,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => _pushNotifications = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Light theme active'),
                  value: _darkMode,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setState(() => _darkMode = v),
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('Language'),
                  trailing: Text(
                    state.isKhmer ? 'ភាសាខ្មែរ' : 'English',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: state.toggleLanguage,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showAppSnackBar(context, 'Change password feature');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Privacy Policy'),
                        content: const Text(
                          'Mart System respects your privacy and is committed to protecting your personal data.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms & Conditions'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Terms & Conditions'),
                        content: const Text(
                          'By using Mart System, you agree to our store policies and terms of service.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About App'),
                  subtitle: const Text('Version 1.0.0 (Production)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final items = state.wishlist.items;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(s.wishlist)),
      body: items.isEmpty
          ? Center(child: Text(s.noData))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 60,
                          height: 60,
                          color: AppColors.background,
                          child: item.productImageUrl.isNotEmpty
                              ? Image.network(
                                  item.productImageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.shopping_bag_outlined,
                                  ),
                                )
                              : const Icon(Icons.shopping_bag_outlined),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              CurrencyFormatter.usd(item.productPrice),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          await state.addToCart(item.productId);
                          if (!context.mounted) return;
                          showAppSnackBar(
                            context,
                            'Added "${item.productName}" to cart',
                          );
                        },
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        onPressed: () => state.toggleWishlist(item.productId),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(s.myAddresses)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_add_address',
        onPressed: () => showAddAddressSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text(s.addAddress),
      ),
      body: state.addresses.isEmpty
          ? Center(child: Text(s.noData))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: state.addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final addr = state.addresses[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: addr.isDefault
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${addr.receiverName} • ${addr.phoneNumber}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (addr.isDefault)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Default',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        addr.fullAddress,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (!addr.isDefault)
                            TextButton(
                              onPressed: () => state.setDefaultAddress(addr.id),
                              child: const Text('Set Default'),
                            ),
                          TextButton(
                            onPressed: () async {
                              try {
                                await state.deleteAddress(addr.id);
                                if (!context.mounted) return;
                                showAppSnackBar(context, 'Address deleted');
                              } catch (e) {
                                if (!context.mounted) return;
                                final msg = ApiClient.extractErrorMessage(
                                  e,
                                  isKhmer: state.isKhmer,
                                );
                                showAppSnackBar(
                                  context,
                                  msg,
                                  isError: true,
                                );
                              }
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.error,
                            ),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

Future<CustomerAddress?> showAddAddressSheet(BuildContext context) {
  return showModalBottomSheet<CustomerAddress>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _AddAddressSheet(),
  );
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog();

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final state = AppStateScope.read(context);
      _nameCtrl = TextEditingController(text: state.user?.displayName ?? '');
      _emailCtrl = TextEditingController(text: state.user?.email ?? '');
      _phoneCtrl = TextEditingController(text: state.user?.phoneNumber ?? '');
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  try {
                    await state.updateProfile(
                      displayName: _nameCtrl.text,
                      email: _emailCtrl.text,
                      phoneNumber: _phoneCtrl.text,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context);
                    showAppSnackBar(
                      context,
                      'Profile updated successfully',
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      ApiClient.extractErrorMessage(
                        e,
                        isKhmer: state.isKhmer,
                      ),
                      isError: true,
                    );
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  late final TextEditingController _receiverCtrl;
  late final TextEditingController _phoneCtrl;
  final _addressCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _communeCtrl = TextEditingController();
  String _province = kCambodiaProvinces.first;
  bool _isDefault = false;
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final state = AppStateScope.read(context);
      _receiverCtrl = TextEditingController(text: state.user?.bestName ?? '');
      _phoneCtrl =
          TextEditingController(text: state.user?.phoneNumber ?? '+855');
      _isDefault = state.addresses.isEmpty;
    }
  }

  @override
  void dispose() {
    _receiverCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _districtCtrl.dispose();
    _communeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Add New Address',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _receiverCtrl,
              decoration: const InputDecoration(labelText: 'Receiver Name'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone Number'),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _province,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Province / City'),
              items: kCambodiaProvinces
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _province = v);
              },
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _districtCtrl,
                    decoration: const InputDecoration(labelText: 'District'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _communeCtrl,
                    decoration: const InputDecoration(labelText: 'Commune'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(labelText: 'House No. & Street'),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _isDefault,
              onChanged: (v) => setState(() => _isDefault = v ?? false),
              title: const Text('Set as default address'),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      if (_receiverCtrl.text.trim().isEmpty ||
                          _addressCtrl.text.trim().isEmpty) {
                        showAppSnackBar(
                          context,
                          'Please enter receiver name and address',
                          isError: true,
                        );
                        return;
                      }
                      setState(() => _saving = true);
                      try {
                        final created = await state.createAddress(
                          receiverName: _receiverCtrl.text,
                          phoneNumber: _phoneCtrl.text,
                          address: _addressCtrl.text,
                          province: _province,
                          district: _districtCtrl.text,
                          commune: _communeCtrl.text,
                          defaultAddress: _isDefault,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context, created);
                        showAppSnackBar(
                          context,
                          'Address saved successfully!',
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          ApiClient.extractErrorMessage(
                            e,
                            isKhmer: state.isKhmer,
                          ),
                          isError: true,
                        );
                      } finally {
                        if (mounted) setState(() => _saving = false);
                      }
                    },
              child: const Text('Save Address'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(s.notifications),
        actions: [
          if (state.unreadNotifications > 0)
            TextButton(
              onPressed: state.markAllNotificationsRead,
              child: const Text('Read All'),
            ),
        ],
      ),
      body: state.notifications.isEmpty
          ? Center(child: Text(s.noData))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final n = state.notifications[index];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: n.read ? Colors.white : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n.message,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
