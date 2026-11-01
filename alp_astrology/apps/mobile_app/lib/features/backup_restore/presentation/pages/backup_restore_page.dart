import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/repository_providers.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../client_management/presentation/providers/clients_provider.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../domain/backup_restore_repository.dart';

/// Paid Google Drive backup / restore for all client horoscopes.
class BackupRestorePage extends ConsumerStatefulWidget {
  const BackupRestorePage({super.key});

  @override
  ConsumerState<BackupRestorePage> createState() => _BackupRestorePageState();
}

class _BackupRestorePageState extends ConsumerState<BackupRestorePage> {
  bool _busy = false;
  String? _statusMessage;

  BackupRestoreRepository get _repo =>
      ref.read(backupRestoreRepositoryProvider);

  Future<void> _run(
    Future<String> Function() action,
  ) async {
    if (_busy) {
      return;
    }
    setState(() {
      _busy = true;
      _statusMessage = null;
    });
    try {
      final message = await action();
      if (!mounted) {
        return;
      }
      setState(() => _statusMessage = message);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      final errStr = error.toString();
      final isEnglish = appLanguageNotifier.value == 'en';
      final text = (errStr.contains('Null check operator') ||
              errStr.contains('NullCheckError') ||
              errStr.contains('popup_closed') ||
              errStr.contains('popup-closed') ||
              errStr.contains('cancelled') ||
              errStr.contains('denied') ||
              errStr.contains('not supported'))
          ? (isEnglish
              ? 'Google Drive Sign-In was cancelled or not authorized on this device.'
              : 'Google Drive அனுமதி பெற முடியவில்லை அல்லது சாளரம் மூடப்பட்டுவிட்டது.')
          : errStr
              .replaceFirst('Bad state: ', '')
              .replaceFirst('StateError: ', '')
              .replaceFirst('Exception: ', '');
      setState(() => _statusMessage = text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(text),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _backup(bool isEnglish) {
    return _run(() async {
      final result = await _repo.backupToGoogleDrive();
      return isEnglish
          ? 'Backed up ${result.clientCount} clients to Google Drive '
              '(${result.fileName}).'
          : '${result.clientCount} வாடிக்கையாளர் Google Drive-ல் '
              'backup ஆனது (${result.fileName}).';
    });
  }

  Future<void> _restore(bool isEnglish) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            isEnglish ? 'Restore from Drive?' : 'Drive-ல் இருந்து restore?',
          ),
          content: Text(
            isEnglish
                ? 'Clients in the backup will be merged into this phone '
                    '(same id updates; new ids are added). Existing local-only '
                    'clients are kept.'
                : 'Backup-ல இருக்கிற clients இந்த phone-ல merge ஆகும் '
                    '(same id update; புதிய id add). Local-only clients நீங்காது.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(isEnglish ? 'Cancel' : 'ரத்து'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(isEnglish ? 'Restore' : 'Restore செய்'),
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
          ? 'Restored ${result.restoredCount} clients from '
              '${result.fileName}.'
          : '${result.fileName}-ல் இருந்து ${result.restoredCount} '
              'clients restore ஆனது.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        final bodyFont = AlpTypography.forLanguage(isEnglish: isEnglish);
        return Scaffold(
          backgroundColor: AlpBrandColors.homeCream,
          appBar: AlpGradientAppBar(
            title: isEnglish
                ? 'Backup & Restore'
                : 'Backup & Restore',
          ),
          body: AlpResponsiveScreen(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                Text(
                  isEnglish
                      ? 'Save all client horoscopes to your Google Drive, '
                          'or restore them on this phone.'
                      : 'எல்லா client jathagangal-ஐயும் Google Drive-ல் '
                          'save பண்ணலாம் / இந்த phone-ல restore பண்ணலாம்.',
                  style: bodyFont.copyWith(
                    fontSize: 14,
                    height: 1.45,
                    color: AlpBrandColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                _ActionCard(
                  icon: Icons.cloud_upload_outlined,
                  title: isEnglish
                      ? 'Backup to Google Drive'
                      : 'Google Drive-க்கு Backup',
                  subtitle: isEnglish
                      ? 'Uploads / updates ALP_Astrology_Clients_Backup.json'
                      : 'ALP_Astrology_Clients_Backup.json upload / update',
                  onPressed: _busy ? null : () => _backup(isEnglish),
                  bodyFont: bodyFont,
                ),
                const SizedBox(height: 12),
                _ActionCard(
                  icon: Icons.cloud_download_outlined,
                  title: isEnglish
                      ? 'Restore from Google Drive'
                      : 'Google Drive-ல் இருந்து Restore',
                  subtitle: isEnglish
                      ? 'Merges clients from the Drive backup file'
                      : 'Drive backup file-ல இருந்து clients merge',
                  onPressed: _busy ? null : () => _restore(isEnglish),
                  bodyFont: bodyFont,
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _run(() async {
                            await _repo.signOutGoogle();
                            return isEnglish
                                ? 'Signed out of Google.'
                                : 'Google-ல் இருந்து sign out ஆனது.';
                          }),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(
                    isEnglish ? 'Sign out of Google' : 'Google-ல் இருந்து வெளியேறு',
                    style: bodyFont.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (_busy) ...[
                  const SizedBox(height: 24),
                  const Center(
                    child: CircularProgressIndicator(
                      color: AlpBrandColors.homeGold,
                    ),
                  ),
                ],
                if (_statusMessage != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    _statusMessage!,
                    style: bodyFont.copyWith(
                      fontSize: 13,
                      height: 1.4,
                      color: AlpBrandColors.textPrimary,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                Text(
                  isEnglish
                      ? 'Note: First use needs a Google account and Drive '
                          'permission. Google Cloud OAuth must include package '
                          'com.relietech.alp (and your signing SHA-1).'
                      : 'குறிப்பு: முதல் முறை Google account + Drive permission '
                          'வேண்டும். Google Cloud OAuth-ல package '
                          'com.relietech.alp (signing SHA-1 உடன்) configure '
                          'செய்ய வேண்டும்.',
                  style: bodyFont.copyWith(
                    fontSize: 12,
                    height: 1.4,
                    color: AlpBrandColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
    required this.bodyFont,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onPressed;
  final TextStyle bodyFont;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.9),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AlpBrandColors.homeGoldLight.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AlpBrandColors.homeGold),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: bodyFont.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AlpBrandColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: bodyFont.copyWith(
                        fontSize: 12,
                        height: 1.35,
                        color: AlpBrandColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AlpBrandColors.homeGold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
