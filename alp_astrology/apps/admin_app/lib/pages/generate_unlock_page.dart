import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:alp_licensing/alp_licensing.dart';

import '../services/admin_license_history_store.dart';
import '../services/unlock_generator_service.dart';
import '../theme/admin_assets.dart';
import '../theme/admin_theme.dart';

class GenerateUnlockPage extends StatefulWidget {
  const GenerateUnlockPage({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  State<GenerateUnlockPage> createState() => _GenerateUnlockPageState();
}

enum AdminAppTab {
  trainingVideos,
  softwareLicense,
}

class _GenerateUnlockPageState extends State<GenerateUnlockPage> {
  // Navigation
  AdminAppTab _currentTab = AdminAppTab.trainingVideos;

  // Training Videos License State
  final _trainingEmailController = TextEditingController();
  final _trainingNameController = TextEditingController();
  final _trainingDaysController = TextEditingController(text: '90');
  final _trainingFocusNode = FocusNode();
  GeneratedUnlockResult? _trainingResult;
  String? _trainingError;
  bool _isGeneratingTraining = false;

  // Software License State
  final _requestKeyController = TextEditingController();
  final _oldUnlockCodeController = TextEditingController();
  UnlockGenerationMode _mode = UnlockGenerationMode.newSubscription;
  ResolvedSubscriptionDates? _resolvedDates;
  GeneratedUnlockResult? _result;
  String? _error;
  bool _isGenerating = false;

  UnlockGeneratorService? _generator;

  @override
  void initState() {
    super.initState();
    UnlockGeneratorService.open().then((service) {
      if (!mounted) return;
      setState(() => _generator = service);
      _refreshResolvedDates();
    }).catchError((e) {
      debugPrint('UnlockGeneratorService.open error: $e');
    });

    _requestKeyController.addListener(_refreshResolvedDates);
    _oldUnlockCodeController.addListener(_refreshResolvedDates);
  }

  @override
  void dispose() {
    _requestKeyController.removeListener(_refreshResolvedDates);
    _oldUnlockCodeController.removeListener(_refreshResolvedDates);
    _requestKeyController.dispose();
    _oldUnlockCodeController.dispose();
    _trainingEmailController.dispose();
    _trainingNameController.dispose();
    _trainingDaysController.dispose();
    _trainingFocusNode.dispose();
    super.dispose();
  }

  Future<void> _refreshResolvedDates() async {
    final generator = _generator;
    if (generator == null) return;

    final key = _requestKeyController.text.trim();

    if (_mode == UnlockGenerationMode.newSubscription) {
      if (!key.contains('::')) {
        if (mounted && _resolvedDates != null) {
          setState(() => _resolvedDates = null);
        }
        return;
      }

      try {
        final req = LicenseRequest.parse(key).withLifetimePlan();
        final now = DateTime.now().toUtc();
        final expiry = SignedUnlockCodec.expiryFor(req, now);

        if (!mounted) return;
        setState(() {
          _resolvedDates = ResolvedSubscriptionDates(
            subscriptionStartsAt: now,
            expiresAt: expiry,
            source: 'Lifetime License',
          );
        });
      } catch (_) {
        if (mounted && _resolvedDates != null) {
          setState(() => _resolvedDates = null);
        }
      }
      return;
    }

    final oldCode = _oldUnlockCodeController.text.trim();
    if (key.isEmpty && oldCode.isEmpty) {
      if (mounted) setState(() => _resolvedDates = null);
      return;
    }

    if (oldCode.startsWith('ALP1.') || oldCode.startsWith('ALP2.')) {
      try {
        final parsed = generator.parseExistingUnlockCode(oldCode);
        if (!mounted) return;
        setState(() {
          _requestKeyController.removeListener(_refreshResolvedDates);
          _requestKeyController.text = parsed.request.wireKey;
          _requestKeyController.addListener(_refreshResolvedDates);
          _resolvedDates = ResolvedSubscriptionDates(
            subscriptionStartsAt: parsed.subscriptionStartsAt,
            expiresAt: parsed.expiresAt,
            source: 'Old unlock code',
          );
          _error = parsed.isExpired
              ? 'சந்தா காலம் முடிந்துவிட்டது. புதிய திட்டத்தை உருவாக்கவும்.'
              : null;
        });
        return;
      } on FormatException {
        if (mounted) setState(() => _resolvedDates = null);
        return;
      }
    }

    if (!key.contains('::')) return;

    try {
      final dates = await generator.resolveSubscriptionDates(
        requestKey: key,
        oldUnlockCode: oldCode.isEmpty ? null : oldCode,
      );
      if (!mounted) return;
      setState(() {
        _resolvedDates = dates;
        if (_error != null && _error!.contains('Original start date')) {
          _error = null;
        }
      });
    } on FormatException {
      if (mounted) setState(() => _resolvedDates = null);
    }
  }

  Future<void> _pasteClipboardToTraining() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text == null || data!.text!.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('கிளிப்போர்டில் தகவல்கள் இல்லை (Clipboard is empty)'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() {
      _trainingEmailController.text = data.text!.trim();
      _trainingResult = null;
      _trainingError = null;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📋 WhatsApp Key ஒட்டப்பட்டது (Pasted successfully)'),
        backgroundColor: AdminTheme.purple,
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _pasteClipboardToSoftware() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text == null || data!.text!.trim().isEmpty) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _requestKeyController.text = data.text!.trim();
      _result = null;
      _error = null;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📋 User Key ஒட்டப்பட்டது (Pasted successfully)'),
        backgroundColor: AdminTheme.goldDark,
        duration: Duration(seconds: 1),
      ),
    );
  }

  Future<void> _generateTrainingCode() async {
    final generator = _generator;
    if (generator == null) return;

    final input = _trainingEmailController.text.trim();
    if (input.isEmpty) {
      setState(() => _trainingError = 'மாணவர் Request Key அல்லது Email உள்ளிடவும்');
      return;
    }

    final days = int.tryParse(_trainingDaysController.text.trim()) ?? 90;

    setState(() {
      _isGeneratingTraining = true;
      _trainingError = null;
      _trainingResult = null;
    });

    try {
      final res = await generator.generateTrainingKey(
        requestOrEmail: input,
        days: days,
      );
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _trainingResult = res;
        _isGeneratingTraining = false;
      });
    } catch (e) {
      if (!mounted) return;
      HapticFeedback.vibrate();
      setState(() {
        _trainingError = e is FormatException ? e.message : e.toString();
        _isGeneratingTraining = false;
      });
    }
  }

  Future<void> _generateSoftwareLicense() async {
    final generator = _generator;
    if (generator == null) return;

    final key = _requestKeyController.text.trim();
    if (key.isEmpty) {
      setState(() {
        _error = 'மாணவர் அல்லது பயனரின் Generated Key உள்ளிடவும்';
        _result = null;
      });
      return;
    }

    setState(() => _isGenerating = true);

    try {
      final GeneratedUnlockResult result;
      if (_mode == UnlockGenerationMode.newSubscription) {
        result = await generator.generateNew(
          key,
          plan: AdminLicensePlan.lifetime,
        );
      } else {
        result = await generator.generateResetAuto(
          requestKey: key,
          oldUnlockCode: _oldUnlockCodeController.text.trim().isEmpty
              ? null
              : _oldUnlockCodeController.text.trim(),
        );
      }

      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() {
        _result = result;
        _error = null;
        _isGenerating = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      HapticFeedback.vibrate();
      setState(() {
        _error = error.message;
        _result = null;
        _isGenerating = false;
      });
    }
  }

  void _resetTrainingForm() {
    HapticFeedback.mediumImpact();
    setState(() {
      _trainingEmailController.clear();
      _trainingNameController.clear();
      _trainingDaysController.text = '90';
      _trainingResult = null;
      _trainingError = null;
    });
    _trainingFocusNode.requestFocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✨ அடுத்த மாணவருக்காக படிவம் தயார் (Ready for next student)'),
        backgroundColor: AdminTheme.surfaceCard,
        duration: Duration(seconds: 1),
      ),
    );
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    final date =
        '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
    final time =
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  String _buildTrainingWhatsAppMessage(GeneratedUnlockResult res) {
    final name = _trainingNameController.text.trim();
    final nameGreeting = name.isNotEmpty ? 'வணக்கம் $name,' : 'வணக்கம்,';
    final expiryFormatted = _formatDateTime(res.expiresAt);

    return '''$nameGreeting
உங்களுக்கான ALP ஜோதிட அடிப்படை பயிற்சி வகுப்பிற்கான (64 பாடங்கள்) 90-நாள் அனுமதி சாவி (Access Key):

🔑 Key: ${res.unlockCode}
📧 Email: ${res.request.email}
⏳ வேலிடிட்டி: 90 நாட்கள் (முடிவடையும் நாள்: $expiryFormatted)

பயிற்சி பாடங்களை ஆப் அல்லது வெப்சைட்டில் (https://alpastrology.info) "பயிற்சி பாடங்கள்" பகுதியில் உங்கள் Email மற்றும் இந்த Key உள்ளிட்டு படிக்கத் தொடங்கலாம்.

வாழ்த்துகளுடன்,
அட்சய லக்ன பத்ததி (ALP)''';
  }

  Future<void> _shareTrainingDirectWhatsApp(GeneratedUnlockResult res) async {
    HapticFeedback.lightImpact();
    final message = _buildTrainingWhatsAppMessage(res);
    final whatsappUri = Uri.parse('whatsapp://send?text=${Uri.encodeComponent(message)}');
    try {
      final launched = await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      if (!launched) {
        await _copyTrainingFullMessage(res);
      }
    } catch (_) {
      await _copyTrainingFullMessage(res);
    }
  }

  Future<void> _copyTrainingKeyOnly(GeneratedUnlockResult res) async {
    HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: res.unlockCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('சாவி மட்டும் பிரதி செய்யப்பட்டது (Access Key Copied!)'),
          ],
        ),
        backgroundColor: AdminTheme.purple,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _copyTrainingFullMessage(GeneratedUnlockResult res) async {
    HapticFeedback.lightImpact();
    final message = _buildTrainingWhatsAppMessage(res);
    await Clipboard.setData(ClipboardData(text: message));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('வாட்ஸ்அப் தகவல் முழுமையாக பிரதி செய்யப்பட்டது'),
          ],
        ),
        backgroundColor: AdminTheme.whatsapp,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _copyText(String text, String label) async {
    HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label பிரதி செய்யப்பட்டது (Copied)'),
        backgroundColor: AdminTheme.goldDark,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: Column(
        children: [
          // 1. Executive Floating Header Bar
          _ExecutiveHeader(
            topInset: topInset,
            onLogout: widget.onLogout,
          ),

          // 2. Dual Luxury Segmented Tab Switcher
          _LuxuryTabSwitcher(
            currentTab: _currentTab,
            onTabChanged: (tab) {
              HapticFeedback.selectionClick();
              setState(() => _currentTab = tab);
            },
          ),

          // 3. Main Scrollable Content Area
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                if (_currentTab == AdminAppTab.trainingVideos)
                  _buildTrainingVideosContent()
                else
                  _buildSoftwareLicenseContent(),

                // 4. Recent Generated Keys Section (History)
                if (_generator != null && _generator!.recentHistory.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _RecentHistorySection(
                    entries: _generator!.recentHistory.take(6).toList(),
                    formatDateTime: _formatDateTime,
                    onCopy: (txt) => _copyText(txt, 'Key'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= TRAINING VIDEOS VIEW =================
  Widget _buildTrainingVideosContent() {
    final isEmailValid = _trainingEmailController.text.contains('@') ||
        _trainingEmailController.text.contains('::');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hero Academy Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6B5B95), Color(0xFF54437A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AdminTheme.purple.withValues(alpha: 0.25),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AdminTheme.purple.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                    ),
                    child: const Icon(
                      Icons.play_lesson_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'பயிற்சி பாடங்கள் அனுமதிச் சாவி',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '64 வகுப்புகள் • 90-Days Anti-Theft Access',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _BadgePill(
                    icon: Icons.timer_outlined,
                    label: '90 நாட்கள் மட்டுமே அனுமதி',
                    color: Colors.white,
                  ),
                  _BadgePill(
                    icon: Icons.security_rounded,
                    label: '100% திருட்டு பாதுகாப்பு',
                    color: Color(0xFFD1FAE5),
                  ),
                  _BadgePill(
                    icon: Icons.devices_rounded,
                    label: 'ஆப் & வெப் சப்போர்ட்',
                    color: Color(0xFFFEF08A),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Smart Form Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AdminTheme.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AdminTheme.surfaceCardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Field 1: Email / Request Key with 1-Tap Paste Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'மாணவர் Request Key அல்லது Email *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  InkWell(
                    onTap: _pasteClipboardToTraining,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AdminTheme.purple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AdminTheme.purple.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.content_paste_rounded, color: AdminTheme.purpleLight, size: 14),
                          SizedBox(width: 5),
                          Text(
                            '📋 WhatsApp Key ஒட்டு',
                            style: TextStyle(
                              color: AdminTheme.purpleLight,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _trainingEmailController,
                focusNode: _trainingFocusNode,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: AdminTheme.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'e.g. 3.4.0::ALP3TBsc3:student@gmail.com',
                  prefixIcon: const Icon(Icons.vpn_key_rounded, size: 18, color: AdminTheme.purpleLight),
                  suffixIcon: _trainingEmailController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.cancel_rounded, size: 18, color: AdminTheme.textMuted),
                          onPressed: () => setState(() {
                            _trainingEmailController.clear();
                            _trainingResult = null;
                            _trainingError = null;
                          }),
                        )
                      : null,
                ),
              ),

              if (isEmailValid) ...[
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: AdminTheme.emerald, size: 14),
                    SizedBox(width: 6),
                    Text(
                      'செல்லுபடியாகும் வடிவம் (Valid Request Key)',
                      style: TextStyle(
                        color: AdminTheme.emeraldLight,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 18),

              // Field 2: Student Name / WhatsApp Note (Optional)
              const Text(
                'மாணவர் பெயர் / வாட்ஸ்அப் குறிப்பு (விருப்பம்)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _trainingNameController,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: AdminTheme.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'e.g. Ramesh Kumar (9876543210)',
                  prefixIcon: const Icon(Icons.person_rounded, size: 18, color: AdminTheme.textSecondary),
                  suffixIcon: _trainingNameController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.cancel_rounded, size: 18, color: AdminTheme.textMuted),
                          onPressed: () => setState(() => _trainingNameController.clear()),
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 18),

              // Field 3: Validity Days
              const Text(
                'செல்லுபடியாகும் காலம் (Validity Period)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: AdminTheme.purple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AdminTheme.purple, width: 1.5),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.star_rounded, color: AdminTheme.gold, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '⭐ 90 நாட்கள் (Standard Plan)',
                              style: TextStyle(
                                color: AdminTheme.purpleLight,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              if (_trainingError != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminTheme.errorBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminTheme.errorBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AdminTheme.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _trainingError!,
                          style: const TextStyle(
                            color: AdminTheme.error,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 22),

              // Generate Action Button
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AdminTheme.purpleLight, AdminTheme.purpleDark],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AdminTheme.purple.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _isGeneratingTraining ? null : _generateTrainingCode,
                  icon: _isGeneratingTraining
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
                  label: const Text(
                    '✨ 90-நாள் பயிற்சி சாவி உருவாக்குக (Generate Key)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Generated VIP Digital Pass Result
        if (_trainingResult != null) ...[
          const SizedBox(height: 20),
          _VIPAccessTicketCard(
            result: _trainingResult!,
            formatDateTime: _formatDateTime,
            onCopyKeyOnly: () => _copyTrainingKeyOnly(_trainingResult!),
            onCopyFullMessage: () => _copyTrainingFullMessage(_trainingResult!),
            onShareWhatsApp: () => _shareTrainingDirectWhatsApp(_trainingResult!),
            onNextStudent: _resetTrainingForm,
          ),
        ],
      ],
    );
  }

  // ================= SOFTWARE LICENSE VIEW =================
  Widget _buildSoftwareLicenseContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mode Selector (New vs Reset)
        Row(
          children: [
            Expanded(
              child: _ModeChip(
                label: 'புதிய சாவி',
                subtitle: 'New Subscription',
                icon: Icons.fiber_new_rounded,
                selected: _mode == UnlockGenerationMode.newSubscription,
                activeColor: AdminTheme.gold,
                onTap: () {
                  setState(() {
                    _mode = UnlockGenerationMode.newSubscription;
                    _result = null;
                    _error = null;
                    _resolvedDates = null;
                  });
                  _refreshResolvedDates();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ModeChip(
                label: 'சாவி மீட்டமைப்பு',
                subtitle: 'Reset Key / Lost',
                icon: Icons.refresh_rounded,
                selected: _mode == UnlockGenerationMode.resetSubscription,
                activeColor: AdminTheme.gold,
                onTap: () {
                  setState(() {
                    _mode = UnlockGenerationMode.resetSubscription;
                    _result = null;
                    _error = null;
                    _resolvedDates = null;
                  });
                  _refreshResolvedDates();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (_mode == UnlockGenerationMode.newSubscription) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AdminTheme.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminTheme.gold.withValues(alpha: 0.35), width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AdminTheme.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.all_inclusive_rounded, color: AdminTheme.goldDark, size: 24),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'BASIC SOFTWARE — LIFETIME VERSION',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AdminTheme.goldDark,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'வாழ்நாள் சந்தா மட்டுமே (2099 வரை காலாவதி இல்லை)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AdminTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AdminTheme.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AdminTheme.goldDark.withValues(alpha: 0.4)),
                  ),
                  child: const Text(
                    'LIFETIME',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AdminTheme.goldDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Input Card for User Key
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AdminTheme.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AdminTheme.surfaceCardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'User Generated Key *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AdminTheme.textPrimary,
                    ),
                  ),
                  InkWell(
                    onTap: _pasteClipboardToSoftware,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AdminTheme.gold.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AdminTheme.gold.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.content_paste_rounded, color: AdminTheme.gold, size: 14),
                          SizedBox(width: 5),
                          Text(
                            '📋 ஒட்டு (Paste)',
                            style: TextStyle(
                              color: AdminTheme.gold,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _requestKeyController,
                style: const TextStyle(color: AdminTheme.textPrimary, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: '3.4.0::ALPASBasic:user@example.com',
                  prefixIcon: Icon(Icons.key_rounded, color: AdminTheme.gold),
                ),
              ),

              if (_mode == UnlockGenerationMode.resetSubscription) ...[
                const SizedBox(height: 16),
                const Text(
                  'Old Unlock Code (பழைய சாவி - Optional)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AdminTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _oldUnlockCodeController,
                  minLines: 2,
                  maxLines: 4,
                  style: const TextStyle(color: AdminTheme.textPrimary, fontSize: 12),
                  decoration: const InputDecoration(
                    hintText: 'ALP1....',
                    prefixIcon: Icon(Icons.history_rounded, color: AdminTheme.textSecondary),
                  ),
                ),
              ],

              if (_resolvedDates != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminTheme.gold.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('திட்டம் (Plan):', style: TextStyle(color: AdminTheme.textMuted, fontSize: 12)),
                          const Text(
                            'Lifetime (வாழ்நாள் சந்தா - 2099 வரை)',
                            style: TextStyle(color: AdminTheme.purple, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('ஆரம்ப நாள் (Starts):', style: TextStyle(color: AdminTheme.textMuted, fontSize: 12)),
                          Text(_formatDateTime(_resolvedDates!.subscriptionStartsAt), style: const TextStyle(color: AdminTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('முடிவு நாள் (Expires):', style: TextStyle(color: AdminTheme.textMuted, fontSize: 12)),
                          Text(
                            _resolvedDates!.expiresAt.year >= 2099
                                ? 'Lifetime (வாழ்நாள் - 2099)'
                                : _formatDateTime(_resolvedDates!.expiresAt),
                            style: const TextStyle(color: AdminTheme.goldDark, fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              if (_error != null) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminTheme.errorBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminTheme.errorBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AdminTheme.error, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: AdminTheme.error, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AdminTheme.goldLight, AdminTheme.goldDark],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AdminTheme.gold.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _isGenerating ? null : _generateSoftwareLicense,
                  icon: _isGenerating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(
                          _mode == UnlockGenerationMode.newSubscription ? Icons.bolt_rounded : Icons.refresh_rounded,
                          color: Colors.white,
                        ),
                  label: Text(
                    _mode == UnlockGenerationMode.newSubscription
                        ? 'Generate Unlock Code (சாவி உருவாக்குக)'
                        : 'Generate Reset Code (சாவி மீட்டமைக்க)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_result != null) ...[
          const SizedBox(height: 20),
          _VIPSoftwareResultCard(
            result: _result!,
            formatDateTime: _formatDateTime,
            onCopyUnlock: () => _copyText(_result!.unlockCode, 'Unlock code'),
            onCopyRequest: () => _copyText(_result!.request.wireKey, 'Request key'),
          ),
        ],
      ],
    );
  }
}

// ================= UI ARCHITECTURE WIDGETS =================

class _ExecutiveHeader extends StatelessWidget {
  const _ExecutiveHeader({
    required this.topInset,
    required this.onLogout,
  });

  final double topInset;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 14),
      decoration: const BoxDecoration(
        color: AdminTheme.surface,
        border: Border(
          bottom: BorderSide(color: AdminTheme.surfaceCardBorder),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AdminTheme.gold, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AdminTheme.gold.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                AdminAssets.logo,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.person, color: AdminTheme.gold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'ALP ADMIN SUITE',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AdminTheme.textPrimary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.verified_rounded, color: AdminTheme.gold, size: 16),
                  ],
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      '● Online',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AdminTheme.emerald,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      '• Akshaya Lagna Paddhati',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AdminTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'வெளியேறு (Logout)',
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, color: AdminTheme.textSecondary),
            style: IconButton.styleFrom(
              backgroundColor: AdminTheme.surfaceElevated,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuxuryTabSwitcher extends StatelessWidget {
  const _LuxuryTabSwitcher({
    required this.currentTab,
    required this.onTabChanged,
  });

  final AdminAppTab currentTab;
  final ValueChanged<AdminAppTab> onTabChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminTheme.surfaceCardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _LuxuryTabButton(
              label: 'பயிற்சி வகுப்புகள்',
              subtitle: '64 வீடியோக்கள் (90 Days)',
              icon: Icons.play_lesson_rounded,
              isSelected: currentTab == AdminAppTab.trainingVideos,
              activeColor: AdminTheme.purple,
              activeGlow: AdminTheme.purpleGlow,
              onTap: () => onTabChanged(AdminAppTab.trainingVideos),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _LuxuryTabButton(
              label: 'ஜாதக மென்பொருள்',
              subtitle: 'Software License',
              icon: Icons.auto_awesome_rounded,
              isSelected: currentTab == AdminAppTab.softwareLicense,
              activeColor: AdminTheme.gold,
              activeGlow: AdminTheme.goldGlow,
              onTap: () => onTabChanged(AdminAppTab.softwareLicense),
            ),
          ),
        ],
      ),
    );
  }
}

class _LuxuryTabButton extends StatelessWidget {
  const _LuxuryTabButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.activeColor,
    required this.activeGlow,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final Color activeColor;
  final Color activeGlow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: activeGlow,
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? Colors.white : AdminTheme.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: isSelected ? Colors.white : AdminTheme.textSecondary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.85)
                            : AdminTheme.textMuted,
                      ),
                    ),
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

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? activeColor.withValues(alpha: 0.15) : AdminTheme.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? activeColor : AdminTheme.surfaceCardBorder,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? activeColor : AdminTheme.textMuted, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: selected ? activeColor : AdminTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? activeColor : AdminTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// ================= VIP ACCESS TICKET (RESULT) =================

class _VIPAccessTicketCard extends StatelessWidget {
  const _VIPAccessTicketCard({
    required this.result,
    required this.formatDateTime,
    required this.onCopyKeyOnly,
    required this.onCopyFullMessage,
    required this.onShareWhatsApp,
    required this.onNextStudent,
  });

  final GeneratedUnlockResult result;
  final String Function(DateTime) formatDateTime;
  final VoidCallback onCopyKeyOnly;
  final VoidCallback onCopyFullMessage;
  final VoidCallback onShareWhatsApp;
  final VoidCallback onNextStudent;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AdminTheme.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AdminTheme.purple.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.purple.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Ticket Banner Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6B5B95), Color(0xFF54437A)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Row(
              children: [
                Icon(Icons.stars_rounded, color: AdminTheme.gold, size: 24),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '✨ 90-DAY ACCESS PASS READY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'மாணவருக்கான சாவி தயாராகிவிட்டது',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Grid
                _TicketRow(label: 'Email', value: result.request.email),
                _TicketRow(label: 'Plan', value: 'ALP Basic Lessons (64 Classes)'),
                _TicketRow(label: 'Issued At', value: formatDateTime(result.subscriptionStartsAt)),
                _TicketRow(label: 'Expires', value: formatDateTime(result.expiresAt), isHighlight: true),

                const SizedBox(height: 16),
                const Divider(color: AdminTheme.surfaceCardBorder),
                const SizedBox(height: 12),

                // Access Key Box
                const Text(
                  'ACCESS KEY (அனுமதிச் சாவி):',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AdminTheme.purpleLight,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onCopyKeyOnly,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: AdminTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AdminTheme.purple.withValues(alpha: 0.3), width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            result.unlockCode,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: AdminTheme.purpleDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AdminTheme.purple.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.copy_rounded, color: AdminTheme.purpleLight, size: 18),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // 1-Tap Copy Key Only Action Button
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AdminTheme.purple, AdminTheme.purpleDark],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AdminTheme.purple.withValues(alpha: 0.25),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: onCopyKeyOnly,
                    icon: const Icon(Icons.key_rounded, color: Colors.white, size: 20),
                    label: const Text(
                      '🔑 சாவி மட்டும் Copy (Copy Key Only)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // WhatsApp and Full Message Copy
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: OutlinedButton.icon(
                        onPressed: onCopyFullMessage,
                        icon: const Icon(Icons.content_copy_rounded, size: 16),
                        label: const Text(
                          'முழு செய்தி Copy',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminTheme.textPrimary,
                          side: const BorderSide(color: AdminTheme.surfaceCardBorder),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 5,
                      child: ElevatedButton.icon(
                        onPressed: onShareWhatsApp,
                        icon: const Icon(Icons.send_rounded, size: 18, color: Colors.white),
                        label: const Text(
                          'WhatsApp-ல் அனுப்பு',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.whatsapp,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 3,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                const Divider(color: AdminTheme.surfaceCardBorder),
                const SizedBox(height: 14),

                // Next Student Button (1-Click Smooth Reset)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onNextStudent,
                    icon: const Icon(Icons.person_add_alt_1_rounded, color: AdminTheme.gold, size: 20),
                    label: const Text(
                      '➕ அடுத்த மாணவருக்கு சாவி உருவாக்க (Next Student)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AdminTheme.surface,
                      foregroundColor: AdminTheme.textPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: AdminTheme.surfaceCardBorder),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VIPSoftwareResultCard extends StatelessWidget {
  const _VIPSoftwareResultCard({
    required this.result,
    required this.formatDateTime,
    required this.onCopyUnlock,
    required this.onCopyRequest,
  });

  final GeneratedUnlockResult result;
  final String Function(DateTime) formatDateTime;
  final VoidCallback onCopyUnlock;
  final VoidCallback onCopyRequest;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AdminTheme.surfaceCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AdminTheme.gold, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.gold.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB45309), Color(0xFF92400E)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_rounded, color: AdminTheme.goldLight, size: 24),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SOFTWARE UNLOCK CODE READY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        'ஜாதக மென்பொருள் சாவி தயாராகிவிட்டது',
                        style: TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TicketRow(label: 'Email', value: result.request.email),
                _TicketRow(
                  label: 'Plan',
                  value: 'Lifetime (வாழ்நாள் சந்தா - 2099 வரை)',
                ),
                _TicketRow(label: 'Product', value: result.request.productCode),
                _TicketRow(label: 'Starts', value: formatDateTime(result.subscriptionStartsAt)),
                _TicketRow(
                  label: 'Expires',
                  value: result.request.isLifetimePlan ? 'Lifetime (வாழ்நாள் - 2099)' : formatDateTime(result.expiresAt),
                  isHighlight: true,
                ),
                const SizedBox(height: 14),
                const Text(
                  'UNLOCK CODE:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AdminTheme.goldDark),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AdminTheme.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AdminTheme.gold.withValues(alpha: 0.35)),
                  ),
                  child: SelectableText(
                    result.unlockCode,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AdminTheme.goldDark,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCopyRequest,
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy Key'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AdminTheme.textPrimary,
                          side: const BorderSide(color: AdminTheme.surfaceCardBorder),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onCopyUnlock,
                        icon: const Icon(Icons.copy_rounded, size: 16, color: Colors.white),
                        label: const Text('Copy Unlock Code', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AdminTheme.gold,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  final String label;
  final String value;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: AdminTheme.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isHighlight ? AdminTheme.goldDark : AdminTheme.textPrimary,
                fontSize: 13,
                fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================= RECENT HISTORY SECTION =================

class _RecentHistorySection extends StatelessWidget {
  const _RecentHistorySection({
    required this.entries,
    required this.formatDateTime,
    required this.onCopy,
  });

  final List<AdminLicenseHistoryEntry> entries;
  final String Function(DateTime) formatDateTime;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AdminTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdminTheme.surfaceCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history_rounded, color: AdminTheme.gold, size: 18),
              SizedBox(width: 8),
              Text(
                'சமீபத்தில் வழங்கிய சாவிகள் (Recent Keys)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const Divider(color: AdminTheme.surfaceCardBorder, height: 16),
            itemBuilder: (context, index) {
              final item = entries[index];
              final isTraining = item.productCode.contains('3T') || item.productCode.contains('TRAIN');
              return Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isTraining
                          ? AdminTheme.purple.withValues(alpha: 0.15)
                          : AdminTheme.gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isTraining ? Icons.play_lesson_rounded : Icons.auto_awesome,
                      color: isTraining ? AdminTheme.purpleLight : AdminTheme.gold,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AdminTheme.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${item.productCode} • ${formatDateTime(item.subscriptionStartsAt)}',
                          style: const TextStyle(
                            color: AdminTheme.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 16, color: AdminTheme.textSecondary),
                    onPressed: () => onCopy(item.requestKey),
                    tooltip: 'Copy Request Key',
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
