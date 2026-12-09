import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_keys.dart';
import '../core/constants/app_colors.dart';
import '../state/app_state.dart';

class LanguageToggleChip extends StatelessWidget {
  final bool light;

  const LanguageToggleChip({super.key, this.light = false});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return InkWell(
      onTap: state.toggleLanguage,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: light
              ? Colors.white.withValues(alpha: 0.18)
              : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: light
                ? Colors.white.withValues(alpha: 0.35)
                : AppColors.primary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.translate_rounded,
              size: 14,
              color: light ? Colors.white : AppColors.primary,
            ),
            const SizedBox(width: 5),
            Text(
              state.isKhmer ? 'ខ្មែរ' : 'EN',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: light ? Colors.white : AppColors.primary,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckoutStepBar extends StatelessWidget {
  final int currentStep;

  const CheckoutStepBar({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final steps = ['Cart', 'Checkout', 'Payment'];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: List.generate(steps.length, (index) {
          final isDone = index < currentStep;
          final isCurrent = index == currentStep;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isDone || isCurrent
                        ? AppColors.primary
                        : AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone || isCurrent
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check_rounded,
                            size: 13, color: Colors.white)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isCurrent
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  steps[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        isCurrent || isDone ? FontWeight.w700 : FontWeight.w500,
                    color: isCurrent || isDone
                        ? AppColors.primary
                        : AppColors.textMuted,
                  ),
                ),
                if (index < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: isDone ? AppColors.primary : AppColors.border,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

enum GuestPromptContext { account, cart, orders, general }

class _GuestPerk {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;

  const _GuestPerk({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });
}

class GuestAuthPrompt extends StatefulWidget {
  final VoidCallback onLogin;
  final VoidCallback onRegister;
  final VoidCallback? onBrowseStore;
  final IconData icon;
  final GuestPromptContext promptContext;

  const GuestAuthPrompt({
    super.key,
    required this.onLogin,
    required this.onRegister,
    this.onBrowseStore,
    this.icon = Icons.lock_outline_rounded,
    this.promptContext = GuestPromptContext.general,
  });

  @override
  State<GuestAuthPrompt> createState() => _GuestAuthPromptState();
}

class _GuestAuthPromptState extends State<GuestAuthPrompt> {
  bool _isGoogleLoading = false;

  Future<void> _signInWithGoogle() async {
    if (_isGoogleLoading) return;
    setState(() => _isGoogleLoading = true);
    final state = AppStateScope.read(context);
    try {
      final signedIn = await state.signInWithGoogle();
      if (!mounted) return;
      if (signedIn) {
        showAppSnackBar(
          context,
          state.s.t('ចូលគណនី Google ជោគជ័យ!', 'Signed in with Google!'),
        );
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  ({
    String badge,
    String title,
    String subtitle,
    IconData accentIcon,
    Color accentColor,
    List<_GuestPerk> perks,
  }) _resolveContent(AppState state) {
    final s = state.s;
    switch (widget.promptContext) {
      case GuestPromptContext.cart:
        return (
          badge: s.t('កន្ត្រកទំនិញឆ្លាតវៃ', 'SMART CART'),
          title: s.t(
            'រក្សាទុកកន្ត្រក និងទូទាត់កាន់តែរហ័ស',
            'Save Your Cart & Checkout Faster',
          ),
          subtitle: s.t(
            'ចូលគណនី ឬ បង្កើតគណនីថ្មី ដើម្បីរក្សាទុកទំនិញ ប្រើកូដបញ្ចុះតម្លៃ និងទូទាត់តាម Bakong KHQR។',
            'Sign in or create a free account to sync cart items, apply promo codes, and pay smoothly with Bakong KHQR.',
          ),
          accentIcon: Icons.local_offer_rounded,
          accentColor: AppColors.gold,
          perks: [
            _GuestPerk(
              icon: Icons.sync_rounded,
              iconColor: AppColors.primary,
              iconBg: AppColors.primarySoft,
              title: s.t('រក្សាទុកទំនិញស្វ័យប្រវត្តិ', 'Auto-Synced Cart'),
              subtitle: s.t(
                'ទំនិញក្នុងកន្ត្រករបស់អ្នកមិនបាត់បង់ឡើយ',
                'Keep your items ready whenever you return',
              ),
            ),
            _GuestPerk(
              icon: Icons.confirmation_number_outlined,
              iconColor: AppColors.gold,
              iconBg: AppColors.goldSoft,
              title: s.t('កូដបញ្ចុះតម្លៃ & ប្រូម៉ូសិន', 'Coupons & Promo Deals'),
              subtitle: s.t(
                'ប្រើប្រាស់កូដបញ្ចុះតម្លៃពិសេសសម្រាប់សមាជិក',
                'Unlock member-only vouchers at checkout',
              ),
            ),
            _GuestPerk(
              icon: Icons.qr_code_2_rounded,
              iconColor: AppColors.success,
              iconBg: AppColors.successSoft,
              title: s.t('ទូទាត់ភ្លាមៗតាម Bakong KHQR', 'Instant Bakong KHQR'),
              subtitle: s.t(
                'ស្កេនបង់ប្រាក់សុវត្ថិភាពជាមួយធនាគារកម្ពុជា',
                'Fast, secure checkout with any KHQR bank app',
              ),
            ),
          ],
        );

      case GuestPromptContext.orders:
        return (
          badge: s.t('តាមដានការកម្ម៉ង់', 'ORDER TRACKING'),
          title: s.t(
            'តាមដានរាល់ការកម្ម៉ង់របស់អ្នកផ្ទាល់',
            'Track Every Order in Real Time',
          ),
          subtitle: s.t(
            'ចូលគណនី ដើម្បីមើលស្ថានភាពដឹកជញ្ជូន វិក្កយបត្រ KHQR និងកម្ម៉ង់ទំនិញឡើងវិញដោយងាយស្រួល។',
            'Sign in or register to view live delivery updates, payment receipts, and reorder your favorites in one tap.',
          ),
          accentIcon: Icons.local_shipping_rounded,
          accentColor: AppColors.success,
          perks: [
            _GuestPerk(
              icon: Icons.track_changes_rounded,
              iconColor: AppColors.primary,
              iconBg: AppColors.primarySoft,
              title: s.t('ស្ថានភាពដឹកជញ្ជូនផ្ទាល់', 'Live Delivery Updates'),
              subtitle: s.t(
                'ដឹងពីដំណើរការចាប់ពីរៀបចំរហូតដល់ដឹកដល់ដៃ',
                'Follow each step from packing to doorstep delivery',
              ),
            ),
            _GuestPerk(
              icon: Icons.receipt_outlined,
              iconColor: AppColors.success,
              iconBg: AppColors.successSoft,
              title: s.t('វិក្កយបត្រ & ការបង់ប្រាក់', 'Receipts & Quick Pay'),
              subtitle: s.t(
                'ពិនិត្យប្រវត្តិការបង់ប្រាក់ និងបង់ KHQR គ្រប់ពេល',
                'Complete pending KHQR payments anytime',
              ),
            ),
            _GuestPerk(
              icon: Icons.replay_rounded,
              iconColor: AppColors.gold,
              iconBg: AppColors.goldSoft,
              title: s.t('កម្ម៉ង់ឡើងវិញយ៉ាងរហ័ស', 'One-Tap Reorder'),
              subtitle: s.t(
                'ទិញទំនិញដែលអ្នកធ្លាប់ទិញម្តងទៀតបានភ្លាមៗ',
                'Quickly repurchase items from past orders',
              ),
            ),
          ],
        );

      case GuestPromptContext.account:
      case GuestPromptContext.general:
        return (
          badge: s.t('សមាជិក • ឥតគិតថ្លៃ', 'FREE MEMBERSHIP'),
          title: s.t(
            'ចូលរួមជាសមាជិក ដើម្បីទទួលអត្ថប្រយោជន៍',
            'Unlock Your Member Experience',
          ),
          subtitle: s.t(
            'បង្កើតគណនីឥតគិតថ្លៃ ឬ ចូលប្រើប្រាស់ ដើម្បីសន្សំពិន្ទុ រក្សាទុកអាសយដ្ឋាន និងតាមដានការកម្ម៉ង់។',
            'Create a free account or sign in to save favorites, manage addresses, and earn loyalty points on every purchase.',
          ),
          accentIcon: Icons.auto_awesome_rounded,
          accentColor: AppColors.gold,
          perks: [
            _GuestPerk(
              icon: Icons.stars_rounded,
              iconColor: AppColors.gold,
              iconBg: AppColors.goldSoft,
              title: s.t('សន្សំពិន្ទុ & ប្រូម៉ូសិនពិសេស', 'Earn Loyalty Points'),
              subtitle: s.t(
                'ទទួលបានពិន្ទុរាល់ការកម្ម៉ង់ និងការបញ្ចុះតម្លៃពិសេស',
                'Collect rewards and member-only offers every order',
              ),
            ),
            _GuestPerk(
              icon: Icons.favorite_rounded,
              iconColor: AppColors.crimson,
              iconBg: AppColors.crimsonSoft,
              title: s.t('ទំនិញចូលចិត្ត & អាសយដ្ឋាន', 'Wishlist & Saved Addresses'),
              subtitle: s.t(
                'រក្សាទុកទំនិញដែលពេញចិត្ត និងទីតាំងដឹកជញ្ជូន',
                'Save favorite products for faster repeat checkout',
              ),
            ),
            _GuestPerk(
              icon: Icons.local_shipping_outlined,
              iconColor: AppColors.primary,
              iconBg: AppColors.primarySoft,
              title: s.t('ដឹកជញ្ជូនទូទាំង ២៥ ខេត្ត-ក្រុង', '25-Province Delivery'),
              subtitle: s.t(
                'ដឹកជញ្ជូនរហ័ស និងទូទាត់សុវត្ថិភាពតាម KHQR',
                'Fast nationwide delivery with Bakong KHQR',
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final content = _resolveContent(state);

    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Clean Elevated Hero Card
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x08000000),
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Clean Circular Avatar Emblem
                      Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              widget.icon == Icons.lock_outline_rounded
                                  ? Icons.person_rounded
                                  : widget.icon,
                              size: 28,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Pill Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          content.badge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        content.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        content.subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Primary CTA: Create Free Account
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isGoogleLoading ? null : widget.onRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                    label: Text(
                      s.t('បង្កើតគណនីថ្មី (ឥតគិតថ្លៃ)', 'Create Free Account'),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Secondary CTA: Sign In
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: _isGoogleLoading ? null : widget.onLogin,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.border, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.login_rounded, size: 19),
                    label: Text(
                      s.t('មានគណនីរួចហើយ? ចូលគណនី', 'Already have an account? Sign In'),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: Divider(color: AppColors.border)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        s.t('ឬ ចូលរហ័ស', 'OR QUICK ACCESS'),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: AppColors.border)),
                  ],
                ),
                const SizedBox(height: 16),

                GoogleSignInButton(
                  loading: _isGoogleLoading,
                  onPressed: _signInWithGoogle,
                  label: s.t('បន្តជាមួយគណនី Google', 'Continue with Google'),
                ),

                const SizedBox(height: 18),

                // "Why create an account?" Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('អត្ថប្រយោជន៍ពេលមានគណនី', 'Why create an account?'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...List.generate(content.perks.length, (index) {
                        final perk = content.perks[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index < content.perks.length - 1 ? 14 : 0,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: perk.iconBg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  perk.icon,
                                  size: 18,
                                  color: perk.iconColor,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      perk.title,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      perk.subtitle,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                if (widget.onBrowseStore != null) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: widget.onBrowseStore,
                    icon: const Icon(Icons.storefront_outlined, size: 18),
                    label: Text(
                      s.t('បន្តមើលទំនិញជាភ្ញៀវ', 'Continue browsing products'),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      minimumSize: const Size(double.infinity, 42),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger =
      rootScaffoldMessengerKey.currentState ?? ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 13.5),
      ),
      backgroundColor: isError ? AppColors.error : AppColors.primary,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: Colors.white,
              onPressed: onAction,
            )
          : null,
    ),
  );
}

class GoogleSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool loading;
  final String label;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.loading = false,
    this.label = 'Continue with Google',
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomPaint(
                    size: const Size(18, 18),
                    painter: GoogleLogoPainter(),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final center = Offset(w / 2, h / 2);
    final radius = w / 2;

    final redPaint = Paint()..color = const Color(0xFFEA4335);
    final bluePaint = Paint()..color = const Color(0xFF4285F4);
    final greenPaint = Paint()..color = const Color(0xFF34A853);
    final yellowPaint = Paint()..color = const Color(0xFFFBBC05);

    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawArc(rect, -0.5, 1.8, true, redPaint);
    canvas.drawArc(rect, 1.3, 1.2, true, yellowPaint);
    canvas.drawArc(rect, 2.5, 1.1, true, greenPaint);
    canvas.drawArc(rect, 3.6, 1.5, true, bluePaint);

    final whitePaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, radius * 0.58, whitePaint);

    final blueBar = Rect.fromLTWH(
      center.dx,
      center.dy - (radius * 0.22),
      radius * 0.95,
      radius * 0.44,
    );
    canvas.drawRect(blueBar, bluePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
