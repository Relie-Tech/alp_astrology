import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/admin_auth_service.dart';
import '../theme/admin_assets.dart';
import '../theme/admin_theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.onLoginSuccess});

  final VoidCallback onLoginSuccess;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();
  bool _isLoading = false;
  String? _error;
  late AnimationController _animController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    // Auto-focus after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onKeypadTap(String value) {
    if (_isLoading) return;
    HapticFeedback.lightImpact();
    setState(() => _error = null);

    if (value == 'clear') {
      if (_pinController.text.isNotEmpty) {
        _pinController.text = _pinController.text.substring(0, _pinController.text.length - 1);
        setState(() {});
      }
      return;
    }

    if (_pinController.text.length < 6) {
      _pinController.text += value;
      setState(() {});
      if (_pinController.text.length == 6) {
        _submit();
      }
    }
  }

  Future<void> _submit() async {
    final pin = _pinController.text.trim();
    if (pin.isEmpty) {
      setState(() => _error = 'PIN உள்ளிடவும் (Enter PIN)');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final success = await AdminAuthService.login(pin);
      if (!mounted) return;

      setState(() => _isLoading = false);
      if (success) {
        HapticFeedback.heavyImpact();
        widget.onLoginSuccess();
        return;
      }

      HapticFeedback.vibrate();
      setState(() {
        _error = 'தவறான PIN எண்! (Incorrect PIN)';
        _pinController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = 'Login error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pinLength = _pinController.text.length;

    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: Stack(
        children: [
          // 1. Celestial Deep Ambient Glow
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AdminTheme.gold.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AdminTheme.purple.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Hidden real TextField for physical/soft keyboards
          Opacity(
            opacity: 0,
            child: SizedBox(
              width: 1,
              height: 1,
              child: TextField(
                controller: _pinController,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (val) {
                  setState(() {});
                  if (val.length == 6) _submit();
                },
              ),
            ),
          ),

          // Main Interactive Layout
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // 2. Glowing Founder Medallion
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [AdminTheme.goldLight, AdminTheme.goldDark],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AdminTheme.gold.withValues(alpha: 0.35),
                                blurRadius: 28,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(4),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AdminTheme.surface,
                            ),
                            padding: const EdgeInsets.all(4),
                            child: ClipOval(
                              child: Image.asset(
                                AdminAssets.logo,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.auto_awesome,
                                  color: AdminTheme.gold,
                                  size: 40,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // 3. Super Admin Badge & Titles
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        decoration: BoxDecoration(
                          color: AdminTheme.gold.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AdminTheme.gold.withValues(alpha: 0.35),
                            width: 1.2,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_user_rounded, color: AdminTheme.gold, size: 14),
                            SizedBox(width: 6),
                            Text(
                              'SUPER ADMIN VAULT',
                              style: TextStyle(
                                color: AdminTheme.goldLight,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'ALP ADMIN SUITE',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: AdminTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'அட்சய லக்ன பத்ததி நிர்வாக மையம்',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 32),

                      // 4. PIN Indicator Dots
                      GestureDetector(
                        onTap: () => _focusNode.requestFocus(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          decoration: BoxDecoration(
                            color: AdminTheme.surfaceElevated,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _error != null
                                  ? AdminTheme.error
                                  : (pinLength > 0
                                      ? AdminTheme.gold.withValues(alpha: 0.6)
                                      : AdminTheme.surfaceCardBorder),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: pinLength > 0
                                    ? AdminTheme.gold.withValues(alpha: 0.1)
                                    : Colors.black26,
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(6, (index) {
                              final filled = index < pinLength;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: filled ? 18 : 14,
                                height: filled ? 18 : 14,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: filled ? AdminTheme.gold : const Color(0xFF22314E),
                                  boxShadow: filled
                                      ? [
                                          BoxShadow(
                                            color: AdminTheme.gold.withValues(alpha: 0.6),
                                            blurRadius: 8,
                                            spreadRadius: 2,
                                          ),
                                        ]
                                      : null,
                                ),
                              );
                            }),
                          ),
                        ),
                      ),

                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AdminTheme.errorBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AdminTheme.errorBorder),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: AdminTheme.error, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                _error!,
                                style: const TextStyle(
                                  color: AdminTheme.error,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 28),

                      // 5. Tactile Glass Numeric Keypad (Instant Tap Login)
                      _GlassNumpad(
                        onTap: _onKeypadTap,
                        isLoading: _isLoading,
                      ),

                      const SizedBox(height: 24),
                      const Text(
                        'அங்கீகரிக்கப்பட்ட நிர்வாகிகளுக்கு மட்டுமே • Admin Phones Only',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AdminTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassNumpad extends StatelessWidget {
  const _GlassNumpad({required this.onTap, required this.isLoading});

  final ValueChanged<String> onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['clear', '0', 'enter'],
    ];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((key) {
              if (key == 'enter') {
                return _KeypadButton(
                  isSpecial: true,
                  backgroundColor: AdminTheme.gold,
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Color(0xFF0F172A),
                          ),
                        )
                      : const Icon(Icons.arrow_forward_rounded,
                          color: Color(0xFF0F172A), size: 24),
                  onTap: () => onTap('submit'),
                );
              }
              if (key == 'clear') {
                return _KeypadButton(
                  isSpecial: true,
                  child: const Icon(Icons.backspace_outlined,
                      color: AdminTheme.textSecondary, size: 20),
                  onTap: () => onTap('clear'),
                );
              }
              return _KeypadButton(
                child: Text(
                  key,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AdminTheme.textPrimary,
                  ),
                ),
                onTap: () => onTap(key),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.child,
    required this.onTap,
    this.isSpecial = false,
    this.backgroundColor,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool isSpecial;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: AdminTheme.gold.withValues(alpha: 0.2),
        child: Container(
          width: 72,
          height: 64,
          decoration: BoxDecoration(
            color: backgroundColor ??
                (isSpecial
                    ? AdminTheme.surfaceElevated.withValues(alpha: 0.6)
                    : AdminTheme.surfaceElevated),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: backgroundColor != null
                  ? Colors.transparent
                  : AdminTheme.surfaceCardBorder.withValues(alpha: 0.8),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
  }
}

