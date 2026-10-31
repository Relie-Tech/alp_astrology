import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import '../../../../core/sync/cloud_sync_service.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../../../theme/alp_brand_colors.dart';

/// Ultra-premium Astrologer Cloud Account Dialog.
/// Features a luxury frosted glass backdrop, royal golden crest,
/// authentic 4-color Google sign-in, capsule segmented auth mode switcher,
/// and verified profile overview.
class AlpCloudAccountDialog extends StatefulWidget {
  const AlpCloudAccountDialog({
    super.key,
    required this.syncService,
    this.onSyncRequested,
    this.onStateChanged,
  });

  final CloudSyncService syncService;
  final Future<void> Function()? onSyncRequested;
  final VoidCallback? onStateChanged;

  static Future<void> show({
    required BuildContext context,
    required CloudSyncService syncService,
    Future<void> Function()? onSyncRequested,
    VoidCallback? onStateChanged,
  }) {
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionDuration: const Duration(milliseconds: 280),
      transitionBuilder: (context, anim1, anim2, child) {
        final curved = CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic);
        return ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
          child: FadeTransition(
            opacity: curved,
            child: child,
          ),
        );
      },
      pageBuilder: (ctx, _, __) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: AlpCloudAccountDialog(
              syncService: syncService,
              onSyncRequested: onSyncRequested,
              onStateChanged: onStateChanged,
            ),
          ),
        ),
      ),
    );
  }

  @override
  State<AlpCloudAccountDialog> createState() => _AlpCloudAccountDialogState();
}

class _AlpCloudAccountDialogState extends State<AlpCloudAccountDialog> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();

  bool _isRegisterMode = false;
  bool _isObscured = true;
  bool _isGoogleLoading = false;
  bool _isEmailLoading = false;
  bool _isProfileLoading = false;
  String? _errorMessage;

  bool get _isAnyLoading => _isGoogleLoading || _isEmailLoading || _isProfileLoading;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.syncService.signInWithGoogle().timeout(
        const Duration(minutes: 2),
        onTimeout: () => throw StateError('cancelled'),
      );
      if (!mounted) return;
      widget.onStateChanged?.call();
      Navigator.of(context).pop();
      if (widget.onSyncRequested != null) {
        await widget.onSyncRequested!();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isGoogleLoading = false;
        _errorMessage = _cleanErrorMessage(e);
      });
    }
  }

  Future<void> _handleEmailAuth() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final name = _nameCtrl.text.trim();

    if (email.isEmpty || pass.isEmpty) {
      setState(() {
        _errorMessage = appLanguageNotifier.value == 'en'
            ? 'Please enter both email and password.'
            : 'மின்னஞ்சல் மற்றும் கடவுச்சொல்லை உள்ளிடவும்.';
      });
      return;
    }

    if (pass.length < 6) {
      setState(() {
        _errorMessage = appLanguageNotifier.value == 'en'
            ? 'Password must be at least 6 characters.'
            : 'கடவுச்சொல் குறைந்தது 6 எழுத்துகள் இருக்க வேண்டும்.';
      });
      return;
    }

    setState(() {
      _isEmailLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isRegisterMode) {
        await widget.syncService.signUpWithEmail(email, pass, displayName: name.isNotEmpty ? name : null);
      } else {
        await widget.syncService.signInWithEmail(email, pass);
      }

      if (!mounted) return;
      widget.onStateChanged?.call();
      Navigator.of(context).pop();
      if (widget.onSyncRequested != null) {
        await widget.onSyncRequested!();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isEmailLoading = false;
        _errorMessage = _cleanErrorMessage(e);
      });
    }
  }

  Future<void> _handleSignOut() async {
    setState(() => _isProfileLoading = true);
    await widget.syncService.signOut();
    if (!mounted) return;
    widget.onStateChanged?.call();
    Navigator.of(context).pop();
  }

  String _cleanErrorMessage(Object error) {
    final str = error.toString();
    if (str.contains('popup-closed-by-user') || str.contains('cancelled')) {
      return appLanguageNotifier.value == 'en'
          ? 'Google Sign-In was closed before completion.'
          : 'Google உள்நுழைவு சாளரம் நிறைவடைவதற்குள் மூடப்பட்டுவிட்டது.';
    }
    if (str.contains('popup-blocked')) {
      return appLanguageNotifier.value == 'en'
          ? 'Popup was blocked by your browser. Please allow popups for this site.'
          : 'பிரவுசரில் பாப்-அப் தடுக்கப்பட்டுள்ளது. Pop-up அனுமதியை வழங்கி மீண்டும் முயற்சிக்கவும்.';
    }
    if (str.contains('configuration-not-found') || str.contains('operation-not-allowed')) {
      return appLanguageNotifier.value == 'en'
          ? 'Google Sign-In is not enabled yet in your Firebase Console (Authentication > Sign-in method > Google). Please enable it or sign in with Email below.'
          : 'Firebase Console-ல் Google Sign-In இன்னும் இயக்கப்படவில்லை (Authentication > Sign-in method > Google Enable செய்யவும்). அல்லது கீழே உள்ள மின்னஞ்சல் மூலம் உள்நுழையவும்.';
    }
    if (str.contains('unauthorized-domain')) {
      final host = kIsWeb ? Uri.base.host : '';
      final hostStr = host.isNotEmpty ? ' ($host)' : '';
      return appLanguageNotifier.value == 'en'
          ? 'Current domain$hostStr is not authorized in Firebase Authentication Console.'
          : 'இந்த டொமைன்$hostStr Firebase Console-ல் அனுமதிக்கப்படவில்லை (Authorized domains-ல் சேர்க்கவும்).';
    }
    if (str.contains('user-not-found')) {
      return appLanguageNotifier.value == 'en'
          ? 'No account found with this email. Please register.'
          : 'இந்த மின்னஞ்சலில் கணக்கு இல்லை. தயவுசெய்து பதிவு செய்யவும்.';
    }
    if (str.contains('wrong-password') || str.contains('invalid-credential')) {
      return appLanguageNotifier.value == 'en'
          ? 'Incorrect password. Please try again.'
          : 'தவறான கடவுச்சொல். மீண்டும் முயற்சிக்கவும்.';
    }
    if (str.contains('email-already-in-use')) {
      return appLanguageNotifier.value == 'en'
          ? 'This email is already registered. Please sign in.'
          : 'இந்த மின்னஞ்சல் ஏற்கனவே பதிவாகியுள்ளது. உள்நுழையவும்.';
    }
    if (str.contains('network-request-failed')) {
      return appLanguageNotifier.value == 'en'
          ? 'Network error. Please check your internet connection.'
          : 'இணைய இணைப்புப் பிழை. இணைப்பைச் சரிபார்க்கவும்.';
    }
    return str
        .replaceAll('Exception: ', '')
        .replaceAll('StateError: ', '')
        .replaceAll('firebase_auth/', '');
  }

  @override
  Widget build(BuildContext context) {
    final isEn = appLanguageNotifier.value == 'en';
    final isAuth = widget.syncService.isAuthenticated;

    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 450),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFFFFDF9)],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0xFFFDE68A).withValues(alpha: 0.9),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.18),
              blurRadius: 40,
              offset: const Offset(0, 16),
            ),
            BoxShadow(
              color: const Color(0xFFD97706).withValues(alpha: 0.14),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top decorative golden accent bar
              Container(
                height: 5,
                decoration: const BoxDecoration(
                  gradient: AlpBrandColors.homeGoldGradient,
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                child: isAuth ? _buildProfileView(isEn) : _buildAuthForm(isEn),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Profile view when user is already authenticated
  Widget _buildProfileView(bool isEn) {
    final ident = widget.syncService.userIdentifier;
    final user = widget.syncService.currentUser;
    final initial = (ident.isNotEmpty ? ident[0] : 'A').toUpperCase();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Close button
        Align(
          alignment: Alignment.topRight,
          child: _CloseButton(onTap: () => Navigator.of(context).pop()),
        ),

        // Astrologer Avatar & Badge
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AlpBrandColors.homeGoldGradient,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD97706).withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF16A34A),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.white, spreadRadius: 2),
                    ],
                  ),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // User Name & Email
        Text(
          ident,
          textAlign: TextAlign.center,
          style: context.alpFont(const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          )),
        ),
        if (user?.email != null && user!.email != ident) ...[
          const SizedBox(height: 2),
          Text(
            user.email!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
        ],
        const SizedBox(height: 16),

        // Cloud status badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFBBF7D0)),
          ),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFF16A34A),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isEn
                      ? 'Cloud Sync is Active • Horoscopes Synchronized'
                      : 'கிளவுட் ஒத்திசைவு இயக்கத்தில் உள்ளது • ஜாதகங்கள் பாதுகாப்பாக இணைக்கப்பட்டுள்ளன',
                  style: context.alpFont(const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF166534),
                  )),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Actions: Sync Now & Sign Out
        Row(
          children: [
            Expanded(
              flex: 3,
              child: ElevatedButton.icon(
                onPressed: _isAnyLoading
                    ? null
                    : () async {
                        setState(() => _isProfileLoading = true);
                        Navigator.of(context).pop();
                        if (widget.onSyncRequested != null) {
                          await widget.onSyncRequested!();
                        }
                      },
                icon: const Icon(Icons.sync_rounded, size: 20),
                label: Text(isEn ? 'Sync Now' : 'இப்போதே ஒத்திசை'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AlpBrandColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: OutlinedButton(
                onPressed: _isAnyLoading ? null : _handleSignOut,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFFCA5A5)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(isEn ? 'Sign Out' : 'வெளியேறு'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Authentication form for Google Sign-In and Email Sign-In/Register
  Widget _buildAuthForm(bool isEn) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header Row: Emblem & Close button
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Golden Cloud Crest
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const RadialGradient(
                  center: Alignment(-0.2, -0.2),
                  radius: 0.9,
                  colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                ),
                border: Border.all(color: const Color(0xFFD97706), width: 1.4),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD97706).withValues(alpha: 0.22),
                    blurRadius: 12,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.cloud_sync_rounded,
                color: Color(0xFFD97706),
                size: 26,
              ),
            ),
            _CloseButton(onTap: () => Navigator.of(context).pop()),
          ],
        ),
        const SizedBox(height: 14),

        // Title & Description
        Text(
          isEn ? 'Sign In with Google / Email' : 'Google கணக்கு & பேக்கப்',
          style: context.alpFont(const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
            letterSpacing: -0.3,
          )),
        ),
        const SizedBox(height: 5),
        Text(
          isEn
              ? 'Access and automatically backup your client horoscopes across phone, tablet, and laptop using your Google account.'
              : 'உங்கள் வழக்கமான Gmail கணக்கு மூலம் மொபைல், டேப்லெட், லேப்டாப்பில் ஜாதகங்களைப் பாதுகாப்பாக சேமித்து ஒத்திசைத்துக் கொள்ளுங்கள்.',
          style: context.alpFont(const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF64748B),
            height: 1.4,
          )),
        ),
        const SizedBox(height: 18),

        // Error message banner if any
        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: Color(0xFFDC2626), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: context.alpFont(const TextStyle(
                      color: Color(0xFFB91C1C),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    )),
                  ),
                ),
              ],
            ),
          ),
        ],

        // 1. Google Continue Button (Official-style card)
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _isAnyLoading ? null : _handleGoogleSignIn,
            borderRadius: BorderRadius.circular(14),
            hoverColor: const Color(0xFFF8FAFC),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isGoogleLoading ? AlpBrandColors.primary : const Color(0xFFE2E8F0),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isGoogleLoading) ...[
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AlpBrandColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        isEn ? 'Waiting for Google...' : 'Google ஒப்புதலுக்குக் காத்திருக்கிறது...',
                        overflow: TextOverflow.ellipsis,
                        style: context.alpFont(const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AlpBrandColors.primary,
                        )),
                      ),
                    ),
                  ] else ...[
                    const _GoogleLogo(size: 20),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        isEn ? 'Continue with Google' : 'Gmail / Google மூலம் உள்நுழைக',
                        overflow: TextOverflow.ellipsis,
                        style: context.alpFont(const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        )),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Divider
        Row(
          children: [
            const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                isEn ? 'OR WITH EMAIL' : 'அல்லது மின்னஞ்சல் மூலம்',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
            const Expanded(child: Divider(color: Color(0xFFE2E8F0))),
          ],
        ),
        const SizedBox(height: 14),

        // Segmented Switcher: [ Sign In ] vs [ Register ]
        Container(
          height: 40,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: _AuthTabPill(
                  label: isEn ? 'Sign In' : 'உள்நுழைக',
                  isSelected: !_isRegisterMode,
                  onTap: () => setState(() {
                    _isRegisterMode = false;
                    _errorMessage = null;
                  }),
                ),
              ),
              Expanded(
                child: _AuthTabPill(
                  label: isEn ? 'New Account' : 'புதிய கணக்கு',
                  isSelected: _isRegisterMode,
                  onTap: () => setState(() {
                    _isRegisterMode = true;
                    _errorMessage = null;
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Optional Name input (in Register mode)
        if (_isRegisterMode) ...[
          _InputField(
            controller: _nameCtrl,
            hint: isEn ? 'Astrologer Name (Optional)' : 'ஜோதிடர் பெயர் (விருப்பத்திற்குரியது)',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 10),
        ],

        // Email Input
        _InputField(
          controller: _emailCtrl,
          hint: isEn ? 'Email address' : 'மின்னஞ்சல் முகவரி',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 10),

        // Password Input with show/hide toggle
        _InputField(
          controller: _passCtrl,
          hint: isEn ? 'Password (6+ characters)' : 'கடவுச்சொல் (குறைந்தது 6 எழுத்துகள்)',
          icon: Icons.lock_outline_rounded,
          obscureText: _isObscured,
          suffixIcon: IconButton(
            icon: Icon(
              _isObscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: const Color(0xFF94A3B8),
              size: 20,
            ),
            onPressed: () => setState(() => _isObscured = !_isObscured),
          ),
        ),
        const SizedBox(height: 16),

        // Primary Submit Button
        Material(
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _isAnyLoading ? null : _handleEmailAuth,
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              height: 48,
              decoration: BoxDecoration(
                gradient: AlpBrandColors.homeGoldGradient,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFD97706).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: _isEmailLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isRegisterMode ? Icons.person_add_rounded : Icons.login_rounded,
                            color: Colors.white,
                            size: 19,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isRegisterMode
                                ? (isEn ? 'Create Account' : 'கணக்கு தொடங்குக')
                                : (isEn ? 'Sign In' : 'உள்நுழைக'),
                            style: context.alpFont(const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.2,
                            )),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Security trust footnote
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shield_outlined, size: 13, color: Color(0xFF94A3B8)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                isEn
                    ? '256-bit SSL Encrypted • Google Cloud'
                    : '256-பிட் SSL பாதுகாப்பு • Google Cloud',
                style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Circular close button for modal
class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
      ),
    );
  }
}

/// Segmented tab pill switcher
class _AuthTabPill extends StatelessWidget {
  const _AuthTabPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? const Color(0xFFB45309) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}

/// Polished text input field
class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.suffixIcon,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(icon, size: 20, color: const Color(0xFFD97706)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A)),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (suffixIcon != null) suffixIcon!,
        ],
      ),
    );
  }
}

/// Official Google 4-Color 'G' Logo rendered crisply using CustomPainter
class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo({this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleLogoPainter(),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, scale);

    // Blue section
    final bluePaint = Paint()..color = const Color(0xFF4285F4);
    final bluePath = Path()
      ..moveTo(22.56, 12.25)
      ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
      ..lineTo(12.0, 10.0)
      ..lineTo(12.0, 14.26)
      ..lineTo(17.92, 14.26)
      ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
      ..lineTo(15.71, 20.34)
      ..lineTo(19.28, 20.34)
      ..cubicTo(21.36, 18.42, 22.56, 15.6, 22.56, 12.25)
      ..close();
    canvas.drawPath(bluePath, bluePaint);

    // Green section
    final greenPaint = Paint()..color = const Color(0xFF34A853);
    final greenPath = Path()
      ..moveTo(12.0, 23.0)
      ..cubicTo(14.97, 23.0, 17.46, 22.02, 19.28, 20.34)
      ..lineTo(15.71, 17.57)
      ..cubicTo(14.73, 18.23, 13.48, 18.63, 12.0, 18.63)
      ..cubicTo(9.14, 18.63, 6.71, 16.7, 5.84, 14.1)
      ..lineTo(2.18, 14.1)
      ..lineTo(2.18, 16.94)
      ..cubicTo(3.99, 20.53, 7.7, 23.0, 12.0, 23.0)
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    // Yellow section
    final yellowPaint = Paint()..color = const Color(0xFFFBBC05);
    final yellowPath = Path()
      ..moveTo(5.84, 14.1)
      ..cubicTo(5.62, 13.44, 5.49, 12.74, 5.49, 12.0)
      ..cubicTo(5.49, 11.26, 5.62, 10.56, 5.84, 9.9)
      ..lineTo(5.84, 7.06)
      ..lineTo(2.18, 7.06)
      ..cubicTo(1.43, 8.55, 1.0, 10.22, 1.0, 12.0)
      ..cubicTo(1.0, 13.78, 1.43, 15.45, 2.18, 16.94)
      ..lineTo(5.84, 14.1)
      ..close();
    canvas.drawPath(yellowPath, yellowPaint);

    // Red section
    final redPaint = Paint()..color = const Color(0xFFEA4335);
    final redPath = Path()
      ..moveTo(12.0, 5.38)
      ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
      ..lineTo(19.36, 3.87)
      ..cubicTo(17.45, 2.09, 14.97, 1.0, 12.0, 1.0)
      ..cubicTo(7.7, 1.0, 3.99, 3.47, 2.18, 7.06)
      ..lineTo(5.84, 9.9)
      ..cubicTo(6.71, 7.3, 9.14, 5.38, 12.0, 5.38)
      ..close();
    canvas.drawPath(redPath, redPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
