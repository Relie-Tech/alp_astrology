import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/unlock_generator_service.dart';
import '../theme/admin_assets.dart';
import '../theme/admin_theme.dart';

class GenerateUnlockPage extends StatefulWidget {
  const GenerateUnlockPage({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  State<GenerateUnlockPage> createState() => _GenerateUnlockPageState();
}

class _GenerateUnlockPageState extends State<GenerateUnlockPage> {
  final _requestKeyController = TextEditingController();
  final _oldUnlockCodeController = TextEditingController();
  final _licenseDaysController = TextEditingController(text: '7');
  UnlockGeneratorService? _generator;

  UnlockGenerationMode _mode = UnlockGenerationMode.newSubscription;
  /// Default: keep plan from pasted user key (6/12). Overrides: days / lifetime.
  AdminLicensePlan _adminPlan = AdminLicensePlan.fromKey;
  ResolvedSubscriptionDates? _resolvedDates;
  GeneratedUnlockResult? _result;
  String? _error;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    UnlockGeneratorService.open().then((service) {
      if (!mounted) {
        return;
      }
      setState(() => _generator = service);
      _refreshResolvedDates();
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
    _licenseDaysController.dispose();
    super.dispose();
  }

  Future<void> _refreshResolvedDates() async {
    final generator = _generator;
    if (generator == null || _mode != UnlockGenerationMode.resetSubscription) {
      return;
    }

    final key = _requestKeyController.text.trim();
    final oldCode = _oldUnlockCodeController.text.trim();
    if (key.isEmpty && oldCode.isEmpty) {
      if (!mounted) {
        return;
      }
      setState(() => _resolvedDates = null);
      return;
    }

    if (oldCode.startsWith('ALP1.')) {
      try {
        final parsed = generator.parseExistingUnlockCode(oldCode);
        if (!mounted) {
          return;
        }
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
              ? 'Subscription already expired. Issue a new plan instead.'
              : null;
        });
        return;
      } on FormatException {
        if (!mounted) {
          return;
        }
        setState(() => _resolvedDates = null);
        return;
      }
    }

    if (!key.contains('::')) {
      return;
    }

    try {
      final dates = await generator.resolveSubscriptionDates(
        requestKey: key,
        oldUnlockCode: oldCode.isEmpty ? null : oldCode,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _resolvedDates = dates;
        if (_error != null && _error!.contains('Original start date')) {
          _error = null;
        }
      });
    } on FormatException {
      if (!mounted) {
        return;
      }
      setState(() => _resolvedDates = null);
    }
  }

  Future<void> _generate() async {
    final generator = _generator;
    if (generator == null) {
      return;
    }

    final key = _requestKeyController.text.trim();
    if (key.isEmpty) {
      setState(() {
        _error = 'Paste the user Generated Key';
        _result = null;
      });
      return;
    }

    int? licenseDays;
    if (_adminPlan == AdminLicensePlan.customDays) {
      final daysRaw = _licenseDaysController.text.trim();
      licenseDays = int.tryParse(daysRaw);
      if (licenseDays == null || licenseDays <= 0) {
        setState(() {
          _error = 'Enter a valid number of license days (e.g. 7)';
          _result = null;
        });
        return;
      }
    }

    setState(() => _isGenerating = true);

    try {
      final GeneratedUnlockResult result;
      if (_mode == UnlockGenerationMode.newSubscription) {
        result = await generator.generateNew(
          key,
          plan: _adminPlan,
          licenseDays: licenseDays,
        );
      } else {
        result = await generator.generateResetAuto(
          requestKey: key,
          oldUnlockCode: _oldUnlockCodeController.text.trim().isEmpty
              ? null
              : _oldUnlockCodeController.text.trim(),
        );
      }

      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
        _error = null;
        _isGenerating = false;
      });
    } on FormatException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.message;
        _result = null;
        _isGenerating = false;
      });
    }
  }

  Future<void> _copy(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied'),
        duration: const Duration(seconds: 1),
        backgroundColor: const Color(0xFF1B7F4B),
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

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AdminTheme.background,
      body: Column(
        children: [
          _GeneratorHeader(
            topInset: topInset,
            onLogout: widget.onLogout,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _ModeSelector(
                  mode: _mode,
                  onChanged: (mode) {
                    setState(() {
                      _mode = mode;
                      _result = null;
                      _error = null;
                      _resolvedDates = null;
                    });
                    _refreshResolvedDates();
                  },
                ),
                const SizedBox(height: 16),
                if (_mode == UnlockGenerationMode.newSubscription) ...[
                  _AdminPlanSelector(
                    plan: _adminPlan,
                    onChanged: (plan) {
                      setState(() {
                        _adminPlan = plan;
                        _result = null;
                        _error = null;
                      });
                    },
                  ),
                  if (_adminPlan == AdminLicensePlan.customDays) ...[
                    const SizedBox(height: 14),
                    _LicenseDaysCard(controller: _licenseDaysController),
                  ],
                  const SizedBox(height: 14),
                ],
                _InputCard(
                  controller: _requestKeyController,
                  title: 'User Key',
                  subtitle: 'Paste the Generated Key from user WhatsApp',
                  hintText: '2.4.0::ADV6Apt:user@example.com',
                  icon: Icons.vpn_key_outlined,
                ),
                if (_mode == UnlockGenerationMode.resetSubscription) ...[
                  const SizedBox(height: 14),
                  _InputCard(
                    controller: _oldUnlockCodeController,
                    title: 'Old Unlock Code',
                    subtitle:
                        'Optional if this phone already issued the first code',
                    hintText: 'ALP1....',
                    icon: Icons.history_rounded,
                    minLines: 3,
                    maxLines: 5,
                  ),
                  if (_resolvedDates != null) ...[
                    const SizedBox(height: 12),
                    _ResolvedDatesCard(
                      dates: _resolvedDates!,
                      formatDateTime: _formatDateTime,
                    ),
                  ],
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  _ErrorBanner(message: _error!),
                ],
                const SizedBox(height: 18),
                _GradientButton(
                  label: _mode == UnlockGenerationMode.newSubscription
                      ? 'Generate Unlock Code'
                      : 'Generate Reset Code',
                  icon: _mode == UnlockGenerationMode.newSubscription
                      ? Icons.bolt_rounded
                      : Icons.refresh_rounded,
                  onPressed: _isGenerating ? null : _generate,
                  isLoading: _isGenerating,
                ),
                if (_result != null) ...[
                  const SizedBox(height: 20),
                  _ResultCard(
                    result: _result!,
                    formatDateTime: _formatDateTime,
                    onCopyUnlock: () => _copy(_result!.unlockCode, 'Unlock code'),
                    onCopyRequest: () =>
                        _copy(_result!.request.wireKey, 'Request key'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GeneratorHeader extends StatelessWidget {
  const _GeneratorHeader({
    required this.topInset,
    required this.onLogout,
  });

  final double topInset;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topInset + 10, 16, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AdminTheme.primaryLight, AdminTheme.primary],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(7),
            child: ClipOval(
              child: Image.asset(
                AdminAssets.logo,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.auto_awesome_rounded,
                  color: AdminTheme.primary,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unlock Generator',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Create & reset license codes',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: onLogout,
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.mode,
    required this.onChanged,
  });

  final UnlockGenerationMode mode;
  final ValueChanged<UnlockGenerationMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeChip(
              label: 'New',
              subtitle: 'First payment',
              icon: Icons.fiber_new_rounded,
              selected: mode == UnlockGenerationMode.newSubscription,
              onTap: () => onChanged(UnlockGenerationMode.newSubscription),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ModeChip(
              label: 'Reset',
              subtitle: 'Phone / code lost',
              icon: Icons.refresh_rounded,
              selected: mode == UnlockGenerationMode.resetSubscription,
              onTap: () => onChanged(UnlockGenerationMode.resetSubscription),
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
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [AdminTheme.primaryLight, AdminTheme.primary],
                  )
                : null,
            color: selected ? null : const Color(0xFFF8F9FC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AdminTheme.primary
                  : Colors.black.withValues(alpha: 0.06),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? Colors.white : AdminTheme.primary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.9)
                      : AdminTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminPlanSelector extends StatelessWidget {
  const _AdminPlanSelector({
    required this.plan,
    required this.onChanged,
  });

  final AdminLicensePlan plan;
  final ValueChanged<AdminLicensePlan> onChanged;

  @override
  Widget build(BuildContext context) {
    const options = <(AdminLicensePlan, String, String)>[
      (AdminLicensePlan.customDays, 'Custom days', 'e.g. 7'),
      (AdminLicensePlan.lifetime, 'Lifetime', 'ADVLife'),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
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
          const Text(
            'License plan',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AdminTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Optional: Custom days (testers) or Lifetime. '
            'Leave both off to keep 6/12 months from the user key.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in options)
                _PlanPickChip(
                  label: option.$2,
                  subtitle: option.$3,
                  selected: plan == option.$1,
                  onTap: () {
                    // Tap again to clear override → use pasted key plan.
                    if (plan == option.$1) {
                      onChanged(AdminLicensePlan.fromKey);
                    } else {
                      onChanged(option.$1);
                    }
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanPickChip extends StatelessWidget {
  const _PlanPickChip({
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [AdminTheme.primaryLight, AdminTheme.primary],
                  )
                : null,
            color: selected ? null : const Color(0xFFF8F9FC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? AdminTheme.primary
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : AdminTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.9)
                      : AdminTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LicenseDaysCard extends StatelessWidget {
  const _LicenseDaysCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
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
          const Row(
            children: [
              Icon(Icons.timer_outlined, color: AdminTheme.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'Number of days',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AdminTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Test / short license (e.g. 7). Same idea as old Guru Vashista days field.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AdminTheme.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              hintText: 'e.g. 7',
              prefixIcon: Icon(Icons.calendar_today_outlined, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard({
    required this.controller,
    required this.title,
    required this.subtitle,
    required this.hintText,
    required this.icon,
    this.minLines = 2,
    this.maxLines = 4,
  });

  final TextEditingController controller;
  final String title;
  final String subtitle;
  final String hintText;
  final IconData icon;
  final int minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.primary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AdminTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AdminTheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AdminTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AdminTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            minLines: minLines,
            maxLines: maxLines,
            textAlignVertical: TextAlignVertical.top,
            decoration: InputDecoration(
              hintText: hintText,
              alignLabelWithHint: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolvedDatesCard extends StatelessWidget {
  const _ResolvedDatesCard({
    required this.dates,
    required this.formatDateTime,
  });

  final ResolvedSubscriptionDates dates;
  final String Function(DateTime value) formatDateTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF6FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB8D9FF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.event_available_rounded,
                color: Color(0xFF1565C0),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Original dates loaded from ${dates.source}',
                  style: const TextStyle(
                    color: Color(0xFF1565C0),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _DetailRow(
            label: 'Starts',
            value: formatDateTime(dates.subscriptionStartsAt),
          ),
          _DetailRow(
            label: 'Expires',
            value: formatDateTime(dates.expiresAt),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFC9C9)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFD32F2F)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFB42318),
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;
  final Future<void> Function()? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AdminTheme.primaryLight, AdminTheme.primary],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.primary.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.formatDateTime,
    required this.onCopyUnlock,
    required this.onCopyRequest,
  });

  final GeneratedUnlockResult result;
  final String Function(DateTime value) formatDateTime;
  final VoidCallback onCopyUnlock;
  final VoidCallback onCopyRequest;

  @override
  Widget build(BuildContext context) {
    final isReset = result.mode == UnlockGenerationMode.resetSubscription;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: AdminTheme.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F8EE),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: Color(0xFF1B7F4B),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isReset ? 'Reset ready' : 'Code ready',
                      style: const TextStyle(
                        color: Color(0xFF1B7F4B),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DetailRow(label: 'Email', value: result.request.email),
          _DetailRow(label: 'Plan', value: result.request.productCode),
          if (result.request.isLifetimePlan)
            const _DetailRow(label: 'Duration', value: 'Lifetime')
          else if (result.request.planDays != null)
            _DetailRow(label: 'Days', value: '${result.request.planDays}')
          else
            _DetailRow(label: 'Months', value: '${result.request.planMonths}'),
          _DetailRow(
            label: 'Starts',
            value: formatDateTime(result.subscriptionStartsAt),
          ),
          _DetailRow(
            label: 'Expires',
            value: result.request.isLifetimePlan
                ? 'Lifetime'
                : formatDateTime(result.expiresAt),
          ),
          const SizedBox(height: 14),
          const Text(
            'Unlock code',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AdminTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AdminTheme.primaryLight, AdminTheme.primary],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AdminTheme.primary.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: SelectableText(
              result.unlockCode,
              style: const TextStyle(
                fontSize: 12,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCopyRequest,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy Key'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onCopyUnlock,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Copy Code'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: const TextStyle(
                color: AdminTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
