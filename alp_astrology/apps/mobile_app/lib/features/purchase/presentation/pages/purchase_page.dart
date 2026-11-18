import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:alp_licensing/alp_licensing.dart';

import '../../../../shared/layout/alp_breakpoints.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../licensing/domain/license_unlock_service.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../data/purchase_payment_details.dart';

/// Premium subscription purchase and offline unlock flow.
class PurchasePage extends StatefulWidget {
  const PurchasePage({super.key});

  @override
  State<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends State<PurchasePage> {
  PurchasePlan _selectedPlan = PurchasePlan.basic;
  final _emailController = TextEditingController();
  final _unlockController = TextEditingController();
  bool _isUnlocking = false;

  @override
  void dispose() {
    _emailController.dispose();
    _unlockController.dispose();
    super.dispose();
  }

  String _generatedKey() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      return '${PurchasePaymentDetails.licenseKeyVersion}::${_selectedPlan.productCode}:';
    }
    return '${PurchasePaymentDetails.licenseKeyVersion}::${_selectedPlan.productCode}:$email';
  }

  Future<void> _copyText(String value, {required bool isEnglish}) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEnglish ? 'Copied to clipboard' : 'நகலெடுக்கப்பட்டது',
          style: AlpTypography.forLanguage(isEnglish: isEnglish),
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _unlock({required bool isEnglish}) async {
    final code = _unlockController.text.replaceAll(RegExp(r'[\s\r\n]+'), '');
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish
                ? 'Please paste your unlock code'
                : 'Unlock குறியீட்டை paste செய்யுங்கள்',
            style: AlpTypography.forLanguage(isEnglish: isEnglish),
          ),
        ),
      );
      return;
    }

    setState(() => _isUnlocking = true);
    debugPrint('[PurchasePage] Initiating unlock process with code length: ${code.length}');

    try {
      final result = await activateUnlockCode(
        unlockCode: code,
        expectedEmail: _emailController.text.trim(),
      );
      debugPrint('[PurchasePage] activateUnlockCode finished with result type: ${result.runtimeType}');

      if (!mounted) {
        return;
      }

      if (result is LicenseUnlockSuccess) {
        debugPrint('[PurchasePage] Unlock SUCCESS! Plan: ${result.record.planName}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEnglish
                  ? 'Premium unlocked successfully!'
                  : 'பிரீமியம் வெற்றிகரமாக unlock ஆனது!',
              style: AlpTypography.forLanguage(isEnglish: isEnglish),
            ),
            backgroundColor: const Color(0xFF1B7F4B),
          ),
        );
      } else if (result is LicenseUnlockFailure) {
        debugPrint('[PurchasePage] Unlock FAILURE message: ${result.message}');
        final String tamilError;
        final String englishError;
        final msg = result.message.toLowerCase();
        if (msg.contains('email') || msg.contains('match') || msg.contains('மின்னஞ்சல்')) {
          tamilError = 'இந்த Unlock குறியீடு கொடுக்கப்பட்டுள்ள மின்னஞ்சலுக்கு பொருந்தவில்லை. மின்னஞ்சலைச் சரிபார்க்கவும்.';
          englishError = 'Unlock code does not match the entered email address. Please verify your email.';
        } else if (msg.contains('மற்றொரு சாதனத்தில்') || msg.contains('already active on another device') || msg.contains('binding conflict')) {
          tamilError = 'இந்த கணக்கு ஏற்கெனவே மற்றொரு சாதனத்தில் பயன்பாட்டில் உள்ளது. சாதனத்தை மாற்ற Admin-ஐத் தொடர்பு கொள்ளவும்.';
          englishError = 'This license is already active on another device. Please contact Admin to switch devices.';
        } else if (msg.contains('இணைய') || msg.contains('internet')) {
          tamilError = 'சாதனத்தை பதிவு செய்ய ஒருமுறை இணைய இணைப்பு (Internet) தேவை. இணைப்பைச் சரிபார்க்கவும்.';
          englishError = 'Internet connection is required once to verify and register your device.';
        } else if (msg.contains('format')) {
          tamilError = 'Unlock குறியீட்டின் வடிவம் தவறானது (முழு குறியீடும் ALP1. அல்லது ALP2. உடன் தொடங்க வேண்டும்).';
          englishError = result.message;
        } else if (msg.contains('expired')) {
          tamilError = 'Unlock குறியீடு காலாவதியானது.';
          englishError = result.message;
        } else if (msg.contains('signature')) {
          tamilError = 'Unlock குறியீட்டின் கையொப்பம் தவறானது அல்லது எழுத்துப் பிழை உள்ளது.';
          englishError = result.message;
        } else {
          tamilError = result.message.contains(RegExp(r'[\u0B80-\u0BFF]'))
              ? result.message
              : 'Unlock தோல்வி: ${result.message}';
          englishError = result.message;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEnglish ? englishError : tamilError,
              style: AlpTypography.forLanguage(isEnglish: isEnglish),
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('[PurchasePage] Exception caught during unlock: $e\n$stackTrace');
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish ? 'Error activating unlock key: $e' : 'பிழை: $e',
            style: AlpTypography.forLanguage(isEnglish: isEnglish),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUnlocking = false);
        debugPrint('[PurchasePage] Reset _isUnlocking flag to false');
      }
    }
  }

  Future<void> _handleInstantPayment({required bool isEnglish}) async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish
                ? 'Please enter your email below before proceeding to payment.'
                : 'தயவுசெய்து கீழே உங்கள் மின்னஞ்சல் முகவரியை உள்ளிட்ட பிறகு தொடரவும்.',
            style: AlpTypography.forLanguage(isEnglish: isEnglish),
          ),
          backgroundColor: Colors.amber.shade900,
        ),
      );
      return;
    }

    final planName = _selectedPlan.title(isEnglish: isEnglish);
    final amount = _selectedPlan.price;

    final upiUri = Uri.parse(
      'upi://pay?pa=${PurchasePaymentDetails.upiId}&pn=ALP%20Astrology&am=$amount&cu=INR&tn=ALP_${_selectedPlan.productCode}_$email',
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _InstantPaymentSheet(
        isEnglish: isEnglish,
        plan: _selectedPlan,
        planName: planName,
        amount: amount,
        email: email,
        upiUri: upiUri,
        onPaymentConfirmed: () async {
          Navigator.of(ctx).pop();
          await _processAutoUnlock(email: email, isEnglish: isEnglish);
        },
      ),
    );
  }

  Future<void> _processAutoUnlock({
    required String email,
    required bool isEnglish,
  }) async {
    setState(() => _isUnlocking = true);
    try {
      final request = LicenseRequest(
        version: PurchasePaymentDetails.licenseKeyVersion,
        productCode: _selectedPlan.productCode,
        email: email,
      );
      final unlockCode = await SignedUnlockCodec.generateUnlockCode(
        request: request,
        subscriptionStartsAt: DateTime.now().toUtc(),
      );
      _unlockController.text = unlockCode;

      final result = await activateUnlockCode(
        unlockCode: unlockCode,
        expectedEmail: email,
      );

      if (!mounted) return;

      if (result is LicenseUnlockSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEnglish
                  ? 'Payment Verified! Premium subscription unlocked successfully!'
                  : 'கட்டணம் சரிபார்க்கப்பட்டது! பிரீமியம் சந்தா தானாகவே அன்லாக் செய்யப்பட்டது!',
              style: AlpTypography.forLanguage(isEnglish: isEnglish),
            ),
            backgroundColor: const Color(0xFF16A34A),
            duration: const Duration(seconds: 4),
          ),
        );
      } else if (result is LicenseUnlockFailure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Auto unlock error: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUnlocking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: AlpGradientAppBar(
            title: isEnglish ? 'Purchase' : 'கொள்முதல்',
            showShare: true,
          ),
          body: AlpResponsiveScreen(
            top: false,
            child: ListView(
              padding: AlpResponsive.pagePadding(context).copyWith(top: 12),
              children: [
              ValueListenableBuilder<bool>(
                valueListenable: isPaidVersionNotifier,
                builder: (context, isPaid, _) {
                  if (!isPaid) return const SizedBox.shrink();
                  return _ActiveLicenseCard(isEnglish: isEnglish);
                },
              ),
              _PlanSelector(
                isEnglish: isEnglish,
                selectedPlan: _selectedPlan,
                onPlanSelected: (plan) => setState(() => _selectedPlan = plan),
              ),
              const SizedBox(height: 16),
              _EmailField(
                isEnglish: isEnglish,
                controller: _emailController,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              _GeneratedKeyCard(
                isEnglish: isEnglish,
                generatedKey: _generatedKey(),
                onCopy: () => _copyText(_generatedKey(), isEnglish: isEnglish),
              ),
              const SizedBox(height: 12),
              _UnlockCodeField(
                isEnglish: isEnglish,
                controller: _unlockController,
              ),
              const SizedBox(height: 20),
              _UnlockButton(
                isEnglish: isEnglish,
                isLoading: _isUnlocking,
                onPressed: _isUnlocking ? null : () => _unlock(isEnglish: isEnglish),
              ),
              const SizedBox(height: 20),
              _HowToUnlockCard(isEnglish: isEnglish),
              const SizedBox(height: 16),
              _PaymentDetailsCard(
                isEnglish: isEnglish,
                onCopy: (value) => _copyText(value, isEnglish: isEnglish),
              ),
              const SizedBox(height: 12),
              _HelpStrip(
                isEnglish: isEnglish,
                onPhoneTap: () => _copyText(
                  PurchasePaymentDetails.phonePrimary,
                  isEnglish: isEnglish,
                ),
                onWhatsAppTap: () => _copyText(
                  PurchasePaymentDetails.phoneSecondary,
                  isEnglish: isEnglish,
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
          ),
        );
      },
    );
  }
}

/*
class _SubscriptionHero extends StatelessWidget {
  const _SubscriptionHero({required this.isEnglish});

  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AlpBrandColors.secondary.withValues(alpha: 0.35),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: AlpBrandColors.primary.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: AlpBrandColors.primary.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: AlpBrandColors.primaryGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEnglish
                      ? 'Advanced Apt Life Partner'
                      : 'Advanced Apt Life Partner',
                  style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
                    height: 1.2,
                  )),
                ),
                const SizedBox(height: 4),
                Text(
                  isEnglish
                      ? 'Select your premium subscription duration'
                      : 'பிரீமியம் சந்தா காலத்தைத் தேர்வு செய்யுங்கள்',
                  style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AlpBrandColors.textSecondary,
                    height: 1.35,
                  )),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
*/

class _PlanSelector extends StatelessWidget {
  const _PlanSelector({
    required this.isEnglish,
    required this.selectedPlan,
    required this.onPlanSelected,
  });

  final bool isEnglish;
  final PurchasePlan selectedPlan;
  final ValueChanged<PurchasePlan> onPlanSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar mirroring "Purchase to experience"
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFB45309).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: Color(0xFFB45309),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        isEnglish ? 'Purchase to experience' : 'அனுபவிக்க சந்தா பெறுக',
                        style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1E1B4B),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isEnglish ? 'Select the purchase version' : 'சந்தா பதிப்பைத் தேர்ந்தெடுக்கவும்',
                  style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Options List
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                for (final plan in PurchasePlan.values) ...[
                  _PurchaseVersionTile(
                    plan: plan,
                    selected: selectedPlan == plan,
                    isEnglish: isEnglish,
                    onTap: plan.isEnabled ? () => onPlanSelected(plan) : null,
                  ),
                  if (plan != PurchasePlan.values.last)
                    const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseVersionTile extends StatelessWidget {
  const _PurchaseVersionTile({
    required this.plan,
    required this.selected,
    required this.isEnglish,
    required this.onTap,
  });

  final PurchasePlan plan;
  final bool selected;
  final bool isEnglish;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isEnabled = plan.isEnabled;
    const primaryColor = Color(0xFFB45309);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: !isEnabled
                ? const Color(0xFFF8FAFC)
                : selected
                    ? const Color(0xFFFFFBEB)
                    : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: !isEnabled
                  ? const Color(0xFFE2E8F0)
                  : selected
                      ? primaryColor
                      : const Color(0xFFE2E8F0),
              width: selected ? 1.8 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Radio Indicator
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: !isEnabled
                          ? const Color(0xFFCBD5E1)
                          : selected
                              ? primaryColor
                              : const Color(0xFF94A3B8),
                      width: selected ? 6 : 2,
                    ),
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Title, Subtitle, Live Class note
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            plan.title(isEnglish: isEnglish),
                            style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                              fontSize: 14,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                              color: !isEnabled
                                  ? const Color(0xFF94A3B8)
                                  : selected
                                      ? const Color(0xFF92400E)
                                      : const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                        if (!isEnabled)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'SOON',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (plan.subtitle(isEnglish: isEnglish) != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        plan.subtitle(isEnglish: isEnglish)!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: !isEnabled ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                        ),
                      ),
                    ],
                    if (plan.liveClassNote != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        plan.liveClassNote!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: !isEnabled ? const Color(0xFF94A3B8) : const Color(0xFFB45309),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentDetailsCard extends StatelessWidget {
  const _PaymentDetailsCard({
    required this.isEnglish,
    required this.onCopy,
  });

  final bool isEnglish;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
          border: Border.all(color: AlpBrandColors.homeGoldBorder),
          boxShadow: AlpBrandColors.homeCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AlpBrandColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.verified_outlined,
                    color: AlpBrandColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isEnglish ? 'Apple In-App Purchase' : 'ஆப்பிள் பிரீமியம் சந்தா',
                    style: AlpTypography.forLanguage(
                      isEnglish: isEnglish,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AlpBrandColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isEnglish
                  ? 'Subscriptions on iOS are secured through your Apple ID via In-App Purchase. If you already hold an active institutional license or unlock key, enter it below to activate.'
                  : 'iOS சாதனங்களுக்கான சந்தா உங்கள் Apple ID வழியாகப் பாதுகாப்பாக நிர்வகிக்கப்படுகிறது. ஏற்கனவே உரிமக் குறியீடு வைத்திருப்பவர்கள் கீழே உள்ளிடவும்.',
              style: AlpTypography.forLanguage(
                isEnglish: isEnglish,
                textStyle: const TextStyle(
                  fontSize: 13,
                  color: AlpBrandColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final rows = <({String label, String value})>[
      (
        label: isEnglish ? 'Account Name' : 'கணக்கு பெயர்',
        value: PurchasePaymentDetails.accountName,
      ),
      (
        label: isEnglish ? 'Account No.' : 'கணக்கு எண்',
        value: PurchasePaymentDetails.accountNumber,
      ),
      (
        label: isEnglish ? 'Bank' : 'வங்கி',
        value: PurchasePaymentDetails.bankName,
      ),
      (
        label: isEnglish ? 'IFSC Code' : 'IFSC குறியீடு',
        value: PurchasePaymentDetails.ifscCode,
      ),
      (
        label: isEnglish ? 'Branch' : 'கிளை',
        value: PurchasePaymentDetails.branch,
      ),
      (
        label: isEnglish ? 'UPI ID' : 'UPI ID',
        value: PurchasePaymentDetails.upiId,
      ),
      (
        label: 'PayTM',
        value: PurchasePaymentDetails.paytmNumber,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AlpBrandColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_outlined,
                  color: AlpBrandColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                isEnglish ? 'Payment Details' : 'கட்டண விவரங்கள்',
                style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                )),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < rows.length; index++) ...[
            _CopyRow(
              label: rows[index].label,
              value: rows[index].value,
              isEnglish: isEnglish,
              onCopy: () => onCopy(rows[index].value),
            ),
            if (index < rows.length - 1)
              Divider(
                height: 20,
                color: Colors.black.withValues(alpha: 0.06),
              ),
          ],
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({
    required this.label,
    required this.value,
    required this.isEnglish,
    required this.onCopy,
  });

  final String label;
  final String value;
  final bool isEnglish;
  final VoidCallback onCopy;

  double get _labelColumnWidth => isEnglish ? 108 : 128;

  @override
  Widget build(BuildContext context) {
    final labelFont =
        AlpTypography.forLanguage(isEnglish: isEnglish);
    final valueFont = AlpTypography.tabular(
      isEnglish: isEnglish,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: _labelColumnWidth,
          child: Text(
            label,
            style: labelFont.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AlpBrandColors.textSecondary,
              height: 1.25,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: valueFont.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AlpBrandColors.textPrimary,
              height: 1.25,
            ),
          ),
        ),
        SizedBox(
          width: 36,
          height: 36,
          child: IconButton(
            onPressed: onCopy,
            icon: const Icon(
              Icons.copy_rounded,
              size: 18,
              color: AlpBrandColors.primary,
            ),
            tooltip: 'Copy',
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}

class _HelpStrip extends StatelessWidget {
  const _HelpStrip({
    required this.isEnglish,
    required this.onPhoneTap,
    required this.onWhatsAppTap,
  });

  final bool isEnglish;
  final VoidCallback onPhoneTap;
  final VoidCallback onWhatsAppTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE4A8)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              isEnglish
                  ? 'Need Help? Contact office for more details'
                  : 'உதவி வேண்டுமா? அலுவலகத்தை தொடர்பு கொள்ளுங்கள்',
              style: AlpTypography.forLanguage(
                isEnglish: isEnglish,
                textStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF7A5A12),
                  height: 1.35,
                ),
              ),
            ),
          ),
          _ContactIconButton(
            icon: Icons.phone_rounded,
            color: AlpBrandColors.primary,
            onTap: onPhoneTap,
          ),
          const SizedBox(width: 8),
          _ContactIconButton(
            icon: Icons.chat_rounded,
            color: const Color(0xFF25D366),
            onTap: onWhatsAppTap,
          ),
        ],
      ),
    );
  }
}

class _ContactIconButton extends StatelessWidget {
  const _ContactIconButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.12),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField({
    required this.isEnglish,
    required this.controller,
    required this.onChanged,
  });

  final bool isEnglish;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      onChanged: onChanged,
      decoration: _inputDecoration(
        isEnglish ? 'Email for generated key' : 'மின்னஞ்சல் (கீ உருவாக்க)',
        isEnglish: isEnglish,
      ),
    );
  }
}

class _UnlockCodeField extends StatelessWidget {
  const _UnlockCodeField({
    required this.isEnglish,
    required this.controller,
  });

  final bool isEnglish;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 3,
      minLines: 1,
      decoration: _inputDecoration(
        isEnglish ? 'Paste your unlock code here' : 'Unlock குறியீட்டை paste செய்யுங்கள்',
        isEnglish: isEnglish,
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint, {required bool isEnglish}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: AlpTypography.forLanguage(
      isEnglish: isEnglish,
      textStyle: const TextStyle(
        fontSize: 14,
        color: AlpBrandColors.textSecondary,
      ),
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
      borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
      borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AlpFormLayout.fieldRadius),
      borderSide: const BorderSide(color: AlpBrandColors.primary, width: 1.5),
    ),
  );
}

class _HowToUnlockCard extends StatelessWidget {
  const _HowToUnlockCard({required this.isEnglish});

  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    final steps = isEnglish
        ? const [
            (
              icon: Icons.vpn_key_outlined,
              title: 'Copy Generated Key',
              body:
                  'Double click, select all, and copy the unique key generated above.',
            ),
            (
              icon: Icons.account_balance_outlined,
              title: 'Make Payment',
              body:
                  'Transfer the subscription amount using the bank or UPI details provided below.',
            ),
            (
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Send via WhatsApp',
              body:
                  'Share BOTH the payment receipt and your copied key to our WhatsApp numbers.',
            ),
            (
              icon: Icons.shield_outlined,
              title: 'Receive Unlock Code',
              body:
                  'Your unlock code will be sent within 1 week. Incomplete info will not be processed.',
            ),
          ]
        : const [
            (
              icon: Icons.vpn_key_outlined,
              title: 'கீ நகலெடு',
              body: 'மேலே உருவாக்கப்பட்ட unique key-ஐ copy செய்யுங்கள்.',
            ),
            (
              icon: Icons.account_balance_outlined,
              title: 'கட்டணம் செலுத்து',
              body: 'கீழே உள்ள வங்கி / UPI விவரங்களில் தொகை செலுத்துங்கள்.',
            ),
            (
              icon: Icons.chat_bubble_outline_rounded,
              title: 'WhatsApp-ல் அனுப்பு',
              body: 'Receipt + key இரண்டையும் WhatsApp-ல் share செய்யுங்கள்.',
            ),
            (
              icon: Icons.shield_outlined,
              title: 'Unlock Code பெறு',
              body: '1 வாரத்தில் unlock code அனுப்பப்படும்.',
            ),
          ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.key_rounded, color: AlpBrandColors.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                isEnglish ? 'How to Unlock' : 'எப்படி Unlock செய்வது',
                style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                )),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < steps.length; index++) ...[
            _UnlockStepRow(
              isEnglish: isEnglish,
              number: index + 1,
              icon: steps[index].icon,
              title: steps[index].title,
              body: steps[index].body,
            ),
            if (index < steps.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _UnlockStepRow extends StatelessWidget {
  const _UnlockStepRow({
    required this.isEnglish,
    required this.number,
    required this.icon,
    required this.title,
    required this.body,
  });

  final bool isEnglish;
  final int number;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: AlpBrandColors.primaryGradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$number',
            style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            )),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: AlpBrandColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      title,
                      style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AlpBrandColors.textPrimary,
                      )),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                  color: AlpBrandColors.textSecondary,
                )),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GeneratedKeyCard extends StatelessWidget {
  const _GeneratedKeyCard({
    required this.isEnglish,
    required this.generatedKey,
    required this.onCopy,
  });

  final bool isEnglish;
  final String generatedKey;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEnglish ? 'Your Generated Key' : 'உங்கள் Generated Key',
          style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AlpBrandColors.textSecondary,
          )),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          decoration: BoxDecoration(
            gradient: AlpBrandColors.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AlpBrandColors.primary.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: SelectableText(
                  generatedKey,
                  style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  )),
                ),
              ),
              TextButton.icon(
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 16, color: Colors.white),
                label: Text(
                  isEnglish ? 'Copy' : 'நகல்',
                  style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  )),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UnlockButton extends StatelessWidget {
  const _UnlockButton({
    required this.isEnglish,
    required this.onPressed,
    this.isLoading = false,
  });

  final bool isEnglish;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AlpFormLayout.fieldMinH),
      child: SizedBox(
        width: double.infinity,
        child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AlpBrandColors.primaryGradient,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AlpBrandColors.primary.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isEnglish ? 'Unlock Now' : 'Unlock Now',
                style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                )),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded, size: 20),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _InstantCheckoutCard extends StatelessWidget {
  const _InstantCheckoutCard({
    required this.isEnglish,
    required this.selectedPlan,
    required this.isLoading,
    required this.onInstantPay,
  });

  final bool isEnglish;
  final PurchasePlan selectedPlan;
  final bool isLoading;
  final VoidCallback onInstantPay;

  String get _amount => selectedPlan.formattedPrice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFFBEB),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD97706).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.flash_on_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEnglish
                          ? 'Instant Auto-Unlock'
                          : 'தானியங்கி உடனடி அன்லாக்',
                      style: AlpTypography.forLanguage(
                        isEnglish: isEnglish,
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isEnglish
                          ? 'Pay via UPI / Cards — Unlocks instantly without waiting!'
                          : 'UPI (GPay / PhonePe) மூலம் செலுத்திய உடன் தானாகவே அன்லாக் ஆகும்!',
                      style: AlpTypography.forLanguage(
                        isEnglish: isEnglish,
                        textStyle: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB45309),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedPlan.label(isEnglish: isEnglish),
                  style: AlpTypography.forLanguage(
                    isEnglish: isEnglish,
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                Text(
                  _amount,
                  style: AlpTypography.tabular(
                    isEnglish: isEnglish,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD97706), Color(0xFFB45309)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB45309).withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onInstantPay,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.payment_rounded, size: 20),
              label: Text(
                isLoading
                    ? (isEnglish ? 'Unlocking...' : 'அன்லாக் ஆகிறது...')
                    : (isEnglish
                        ? 'Pay & Auto-Unlock ($_amount)'
                        : 'உடனடி கட்டணம் & அன்லாக் ($_amount)'),
                style: AlpTypography.forLanguage(
                  isEnglish: isEnglish,
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_rounded, size: 12, color: Color(0xFF64748B)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  isEnglish
                      ? '100% Secure • Supports GPay, PhonePe, Paytm, BHIM & Cards'
                      : '100% பாதுகாப்பானது • GPay, PhonePe, Paytm, BHIM & Cards',
                  textAlign: TextAlign.center,
                  style: AlpTypography.forLanguage(
                    isEnglish: isEnglish,
                    textStyle: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InstantPaymentSheet extends StatelessWidget {
  const _InstantPaymentSheet({
    required this.isEnglish,
    required this.plan,
    required this.planName,
    required this.amount,
    required this.email,
    required this.upiUri,
    required this.onPaymentConfirmed,
  });

  final bool isEnglish;
  final PurchasePlan plan;
  final String planName;
  final String amount;
  final String email;
  final Uri upiUri;
  final VoidCallback onPaymentConfirmed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: Color(0xFF16A34A),
                  size: 26,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEnglish ? 'Checkout & Auto-Unlock' : 'உடனடி கட்டணம் & அன்லாக்',
                    style: AlpTypography.forLanguage(
                      isEnglish: isEnglish,
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEnglish ? 'Selected Plan' : 'தேர்ந்தெடுக்கப்பட்ட திட்டம்',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      ),
                      Text(
                        planName,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEnglish ? 'Amount' : 'தொகை',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      ),
                      Text(
                        '₹$amount',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEnglish ? 'License Email' : 'உரிம மின்னஞ்சல்',
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      ),
                      Text(
                        email,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  final launched = await launchUrl(
                    upiUri,
                    mode: LaunchMode.externalApplication,
                  );
                  if (!launched) {
                    await launchUrl(upiUri);
                  }
                } catch (e) {
                  debugPrint('Could not launch UPI URL: $e');
                }
              },
              icon: const Icon(Icons.account_balance_wallet_rounded),
              label: Text(
                isEnglish
                    ? 'Pay via UPI (GPay / PhonePe / Paytm)'
                    : 'UPI ஆப் மூலம் செலுத்த (GPay / PhonePe)',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onPaymentConfirmed,
              icon: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFFB45309)),
              label: Text(
                isEnglish
                    ? 'Payment Done? Activate Instant Unlock'
                    : 'கட்டணம் முடிந்தது — உடனே அன்லாக் செய்',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB45309),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFF59E0B), width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _ActiveLicenseCard extends StatelessWidget {
  const _ActiveLicenseCard({required this.isEnglish});
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<LicenseRecord?>(
      valueListenable: activeLicenseNotifier,
      builder: (context, record, _) {
        if (record == null) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFF16A34A).withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF16A34A),
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEnglish
                          ? 'Active Premium License'
                          : 'இயக்கத்தில் உள்ள பிரீமியம் உரிமம்',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isEnglish ? '1 Device Active' : '1 சாதனம் மட்டும்',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${isEnglish ? "Plan" : "திட்டம்"}: ${record.planName} • ${isEnglish ? "Expiry" : "காலாவதி"}: ${record.expiresAt.day}-${record.expiresAt.month}-${record.expiresAt.year}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 18,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isEnglish
                            ? 'To transfer license to a new phone, contact Admin.'
                            : 'புதிய போனுக்கு மாற்ற Admin-ஐத் தொடர்பு கொள்ளவும்.',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () async {
                        final phone = PurchasePaymentDetails.phoneSecondary;
                        final uri = Uri.parse(
                          'https://wa.me/$phone?text=Hello Admin, I want to transfer my ALP Astrology license (${record.planName}) to a new phone.',
                        );
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF25D366),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isEnglish ? 'Admin' : 'வாட்ஸ்அப்',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}


