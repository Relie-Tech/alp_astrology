import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../services/training_license_service.dart';

class TrainingActivationDialog extends StatefulWidget {
  const TrainingActivationDialog({
    super.key,
    required this.service,
    required this.isEnglish,
    required this.onSuccess,
  });

  final TrainingLicenseService service;
  final bool isEnglish;
  final ValueChanged<ActiveTrainingState> onSuccess;

  @override
  State<TrainingActivationDialog> createState() => _TrainingActivationDialogState();
}

class _TrainingActivationDialogState extends State<TrainingActivationDialog> {
  final _emailController = TextEditingController();
  final _keyController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _keyController.dispose();
    super.dispose();
  }

  String _generatedKey() {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      return '2.4.0::ALP3TBsc3:';
    }
    return '2.4.0::ALP3TBsc3:$email';
  }

  Future<void> _copyRequestKey() async {
    final key = _generatedKey();
    await Clipboard.setData(ClipboardData(text: key));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isEnglish
              ? 'Request key copied to clipboard'
              : 'கோரிக்கை குறியீடு நகலெடுக்கப்பட்டது (Copied)',
        ),
        backgroundColor: const Color(0xFF7C3AED),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final key = _keyController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _errorMessage = widget.isEnglish
            ? 'Please enter your email address'
            : 'தயவுசெய்து உங்கள் மின்னஞ்சல் (Email) உள்ளிடவும்';
      });
      return;
    }

    if (key.isEmpty) {
      setState(() {
        _errorMessage = widget.isEnglish
            ? 'Please paste the unlock code received from Admin'
            : 'நிர்வாகி தந்த Unlock குறியீட்டை உள்ளிடவும்';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final active = await widget.service.activateKey(
        email: email,
        key: key,
      );
      if (!mounted) return;
      widget.onSuccess(active);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e is FormatException ? e.message : e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEn = widget.isEnglish;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.8),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AlpBrandColors.primary.withValues(alpha: 0.12),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_lesson_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEn ? 'ALP Training Lessons' : 'ALP பயிற்சி பாடங்கள்',
                          style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AlpBrandColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          isEn
                              ? '3 Months (90 Days) Curriculum Access'
                              : '3 மாத (90 நாட்கள்) பயிற்சி பாட அனுமதி',
                          style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                            fontSize: 13,
                            color: AlpBrandColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Step 1: Email & Request Key
              Text(
                isEn
                    ? '1. Enter Email to Generate Request Key'
                    : '1. மின்னஞ்சலை உள்ளிட்டு கோரிக்கை குறியீடு பெறுக',
                style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(fontSize: 14),
                decoration: InputDecoration(
                  hintText: isEn ? 'e.g. student@gmail.com' : 'எ.கா: veettusamayalhub@gmail.com',
                  prefixIcon: const Icon(Icons.email_outlined, size: 20),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Generated Request Key Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFDDD6FE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.key_rounded, size: 16, color: Color(0xFF7C3AED)),
                        const SizedBox(width: 6),
                        Text(
                          isEn ? 'Your Video Request Key:' : 'உங்கள் பயிற்சி கோரிக்கை குறியீடு:',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF5B21B6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      _generatedKey(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4C1D95),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: _emailController.text.trim().isEmpty ? null : _copyRequestKey,
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: Text(
                          isEn ? 'Copy Request Key' : 'கோரிக்கை குறியீட்டை நகலெடு (Copy)',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF7C3AED),
                          backgroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Color(0xFFC4B5FD)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isEn
                    ? 'Copy & send this request key to Admin. Admin will send your Unlock Code.'
                    : 'இந்தக் குறியீட்டை காப்பி செய்து நிர்வாகிக்கு (Admin) அனுப்பவும். நிர்வாகி உங்களுக்கு Unlock Code தருவார்.',
                style: TextStyle(
                  fontSize: 11,
                  color: AlpBrandColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),

              // Step 2: Unlock Code Field
              Text(
                isEn
                    ? '2. Enter Unlock Code from Admin'
                    : '2. நிர்வாகி தந்த Unlock குறியீட்டை உள்ளிடவும்',
                style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AlpBrandColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _keyController,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 13,
                  fontFamily: 'monospace',
                ),
                decoration: InputDecoration(
                  hintText: isEn ? 'Paste Unlock Code (ALP2...)' : 'Unlock குறியீட்டை ஒட்டவும் (ALP2...)',
                  prefixIcon: const Icon(Icons.vpn_key_outlined, size: 20),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF7C3AED), width: 1.5),
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Color(0xFFDC2626), size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        isEn ? 'Unlock & Start Learning' : 'அணுகலை செயல்படுத்துக (Unlock)',
                        style: AlpTypography.forLanguage(isEnglish: isEn).copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
