import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import 'package:flutter/services.dart';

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
  PurchasePlan _selectedPlan = PurchasePlan.sixMonths;
  final _emailController = TextEditingController();
  final _referralController = TextEditingController();
  final _unlockController = TextEditingController();
  bool _isUnlocking = false;

  @override
  void dispose() {
    _emailController.dispose();
    _referralController.dispose();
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
        final msg = result.message.toLowerCase();
        if (msg.contains('format')) {
          tamilError = 'Unlock குறியீட்டின் வடிவம் தவறானது (முழு குறியீடும் ALP1. உடன் தொடங்க வேண்டும்).';
        } else if (msg.contains('email') || msg.contains('match')) {
          tamilError = 'இந்த Unlock குறியீடு கொடுக்கப்பட்டுள்ள மின்னஞ்சலுக்கு பொருந்தவில்லை.';
        } else if (msg.contains('expired')) {
          tamilError = 'Unlock குறியீடு காலாவதியானது.';
        } else if (msg.contains('signature')) {
          tamilError = 'Unlock குறியீட்டின் கையொப்பம் தவறானது அல்லது எழுத்துப் பிழை உள்ளது.';
        } else {
          tamilError = 'Unlock தோல்வி: ${result.message}';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEnglish ? result.message : tamilError,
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
              // TODO: Replace hero section — user will specify content later.
              // _SubscriptionHero(isEnglish: isEnglish),
              // const SizedBox(height: 16),
              _PlanSelector(
                isEnglish: isEnglish,
                selectedPlan: _selectedPlan,
                onPlanSelected: (plan) => setState(() => _selectedPlan = plan),
              ),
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
              const SizedBox(height: 16),
              _ReferralField(
                isEnglish: isEnglish,
                controller: _referralController,
              ),
              const SizedBox(height: 16),
              _HowToUnlockCard(isEnglish: isEnglish),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AlpBreakpoints.tablet) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final plan in PurchasePlan.values) ...[
                _PlanChip(
                  label: plan.label(isEnglish: isEnglish),
                  selected: selectedPlan == plan,
                  isEnglish: isEnglish,
                  onTap: () => onPlanSelected(plan),
                ),
                if (plan != PurchasePlan.values.last)
                  const SizedBox(height: AlpFormLayout.fieldGap * 0.625),
              ],
            ],
          );
        }

        return Row(
          children: [
            for (final plan in PurchasePlan.values) ...[
              Expanded(
                child: _PlanChip(
                  label: plan.label(isEnglish: isEnglish),
                  selected: selectedPlan == plan,
                  isEnglish: isEnglish,
                  onTap: () => onPlanSelected(plan),
                ),
              ),
              if (plan != PurchasePlan.values.last)
                const SizedBox(width: 10),
            ],
          ],
        );
      },
    );
  }
}

class _PlanChip extends StatelessWidget {
  const _PlanChip({
    required this.label,
    required this.selected,
    required this.isEnglish,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isEnglish;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected
                ? AlpBrandColors.primary.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? AlpBrandColors.primary
                  : Colors.black.withValues(alpha: 0.08),
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AlpBrandColors.primary.withValues(alpha: 0.12),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected) ...[
                const Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AlpBrandColors.primary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AlpTypography.forLanguage(isEnglish: isEnglish, textStyle: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AlpBrandColors.primary
                      : AlpBrandColors.textPrimary,
                )),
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

class _ReferralField extends StatelessWidget {
  const _ReferralField({
    required this.isEnglish,
    required this.controller,
  });

  final bool isEnglish;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: _inputDecoration(
        isEnglish ? 'Referral Code (Optional)' : 'Referral Code (விரும்பினால்)',
        isEnglish: isEnglish,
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
                  'Double click, select all, and copy the unique key generated below.',
            ),
            (
              icon: Icons.account_balance_outlined,
              title: 'Make Payment',
              body:
                  'Transfer the subscription amount using the bank or UPI details provided above.',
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
              body: 'கீழே உருவாக்கப்பட்ட unique key-ஐ copy செய்யுங்கள்.',
            ),
            (
              icon: Icons.account_balance_outlined,
              title: 'கட்டணம் செலுத்து',
              body: 'மேலே உள்ள வங்கி / UPI விவரங்களில் தொகை செலுத்துங்கள்.',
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
