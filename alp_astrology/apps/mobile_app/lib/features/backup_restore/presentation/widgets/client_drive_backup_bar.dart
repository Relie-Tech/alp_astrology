import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/repository_providers.dart';
import '../../../../shared/widgets/paid_feature_gate_page.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../client_management/presentation/providers/clients_provider.dart';
import '../../../licensing/presentation/controllers/app_license_controller.dart';
import '../../domain/backup_restore_repository.dart';

/// Google Drive backup / restore actions for the clients list (paid).
class ClientDriveBackupBar extends ConsumerStatefulWidget {
  const ClientDriveBackupBar({
    required this.isEnglish,
    super.key,
  });

  final bool isEnglish;

  @override
  ConsumerState<ClientDriveBackupBar> createState() =>
      _ClientDriveBackupBarState();
}

class _ClientDriveBackupBarState extends ConsumerState<ClientDriveBackupBar> {
  bool _busy = false;

  BackupRestoreRepository get _repo =>
      ref.read(backupRestoreRepositoryProvider);

  String _cleanError(Object error) {
    final str = error.toString();
    if (str.contains('Null check operator') ||
        str.contains('NullCheckError') ||
        str.contains('popup_closed') ||
        str.contains('popup-closed') ||
        str.contains('cancelled') ||
        str.contains('denied') ||
        str.contains('not supported')) {
      return widget.isEnglish
          ? 'Google Drive Sign-In was cancelled or not authorized on this device.'
          : 'Google Drive அனுமதி பெற முடியவில்லை அல்லது சாளரம் மூடப்பட்டுவிட்டது.';
    }
    return str
        .replaceFirst('Bad state: ', '')
        .replaceFirst('StateError: ', '')
        .replaceFirst('Exception: ', '');
  }

  Future<void> _ensurePaid() async {
    if (isPaidVersionNotifier.value) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PaidFeatureGatePage(
          titleEnglish: 'Backup & Restore',
          titleTamil: 'Backup & Restore',
        ),
      ),
    );
  }

  Future<void> _run(Future<String> Function() action) async {
    if (_busy) {
      return;
    }
    if (!isPaidVersionNotifier.value) {
      await _ensurePaid();
      return;
    }

    setState(() => _busy = true);
    try {
      final message = await action();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_cleanError(error)),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _backup() {
    final isEnglish = widget.isEnglish;
    return _run(() async {
      final result = await _repo.backupToGoogleDrive();
      return isEnglish
          ? 'Backed up ${result.clientCount} clients to Google Drive'
          : '${result.clientCount} clients Google Drive-ல் backup ஆனது';
    });
  }

  Future<void> _restore() async {
    final isEnglish = widget.isEnglish;
    if (!isPaidVersionNotifier.value) {
      await _ensurePaid();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isEnglish ? 'Restore from Drive?' : 'Drive-ல் இருந்து restore?',
          ),
          content: Text(
            isEnglish
                ? 'Clients in the backup will be merged into this phone. '
                    'Local-only clients are kept. Do Backup first if the file '
                    'does not exist yet.'
                : 'Backup clients இந்த phone-ல merge ஆகும். Local-only '
                    'clients நீங்காது. File இல்லன்னா முதல்ல Backup பண்ணுங்க.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(isEnglish ? 'Cancel' : 'ரத்து'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(isEnglish ? 'Restore' : 'Restore'),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }

    await _run(() async {
      final result = await _repo.restoreFromGoogleDrive();
      await ref.read(clientsProvider.notifier).loadClients();
      return isEnglish
          ? 'Restored ${result.restoredCount} clients from Google Drive'
          : '${result.restoredCount} clients Drive-ல் இருந்து restore ஆனது';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEnglish = widget.isEnglish;
    final textFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isEnglish
              ? 'Save all client horoscopes to your Google Drive, or restore them here.'
              : 'எல்லா client jathagangal-ஐயும் Google Drive-ல் save பண்ணலாம் / இங்கே restore பண்ணலாம்.',
          style: textFont.copyWith(
            fontSize: 12,
            height: 1.4,
            fontStyle: FontStyle.italic,
            color: AlpBrandColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BackupActionButton(
                label: isEnglish ? 'Backup' : 'Backup',
                icon: Icons.cloud_upload_outlined,
                onPressed: _busy ? null : _backup,
                textFont: textFont,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BackupActionButton(
                label: isEnglish ? 'Restore' : 'Restore',
                icon: Icons.cloud_download_outlined,
                onPressed: _busy ? null : _restore,
                textFont: textFont,
              ),
            ),
          ],
        ),
        if (_busy) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(
            minHeight: 3,
            color: AlpBrandColors.homeGold,
            backgroundColor: Color(0x33B8860B),
          ),
        ],
      ],
    );
  }
}

class _BackupActionButton extends StatelessWidget {
  const _BackupActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.textFont,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final TextStyle textFont;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.95),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AlpBrandColors.homeGoldLight.withValues(alpha: 0.55),
                Colors.white,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: AlpBrandColors.homeGold),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textFont.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
