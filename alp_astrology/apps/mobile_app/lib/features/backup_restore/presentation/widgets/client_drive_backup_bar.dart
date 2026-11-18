import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/repository_providers.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../client_management/presentation/providers/clients_provider.dart';
import '../../domain/backup_restore_repository.dart';

/// Client backup / restore bar with Local File (WhatsApp/Files) and Google Drive options.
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

  Future<void> _run(Future<String> Function() action) async {
    if (_busy) {
      return;
    }

    setState(() => _busy = true);
    try {
      final message = await action();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AlpBrandColors.homeGold,
        ),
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

  Future<void> _shareBackupFile() {
    final isEnglish = widget.isEnglish;
    return _run(() async {
      final box = context.findRenderObject() as RenderBox?;
      final origin =
          box != null ? box.localToGlobal(Offset.zero) & box.size : null;
      final count = await _repo.shareBackupFile(sharePositionOrigin: origin);
      return isEnglish
          ? 'Backup created with $count clients. Share or save anywhere.'
          : '$count வாடிக்கையாளர்கள் கொண்ட backup கோப்பு தயார். எங்கு வேண்டுமானாலும் பகிரலாம்.';
    });
  }

  Future<void> _backupToDrive() {
    final isEnglish = widget.isEnglish;
    return _run(() async {
      final result = await _repo.backupToGoogleDrive();
      return isEnglish
          ? 'Backed up ${result.clientCount} clients to Google Drive'
          : '${result.clientCount} clients Google Drive-ல் backup ஆனது';
    });
  }

  Future<void> _showBackupOptions() async {
    final isEnglish = widget.isEnglish;
    final textFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEnglish ? 'Choose Backup Method' : 'பேக்கப் முறையைத் தேர்ந்தெடுக்கவும்',
                  style: textFont.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE8F5E9),
                    child: Icon(Icons.share, color: Color(0xFF2E7D32)),
                  ),
                  title: Text(
                    isEnglish ? 'Share / Save Backup File' : 'கோப்பாகப் பகிர / சேமிக்க',
                    style: textFont.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    isEnglish
                        ? 'Save to device or share via WhatsApp, Email, Drive'
                        : 'மொபைலில் சேமிக்க அல்லது வாட்ஸ்அப், ஜிமெயிலில் பகிர',
                    style: textFont.copyWith(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _shareBackupFile();
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF8E1),
                    child: Icon(Icons.cloud_upload_outlined, color: AlpBrandColors.homeGold),
                  ),
                  title: Text(
                    isEnglish ? 'Google Drive Cloud Backup' : 'Google Drive கிளவுட் பேக்கப்',
                    style: textFont.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    isEnglish
                        ? 'Direct cloud sync to your Google Account'
                        : 'உங்கள் கூகுள் கணக்கிற்கு நேரடி கிளவுட் சேமிப்பு',
                    style: textFont.copyWith(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _backupToDrive();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showRestoreOptions() async {
    final isEnglish = widget.isEnglish;
    final textFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEnglish ? 'Choose Restore Method' : 'ரீஸ்டோர் முறையைத் தேர்ந்தெடுக்கவும்',
                  style: textFont.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE3F2FD),
                    child: Icon(Icons.paste_rounded, color: Color(0xFF1565C0)),
                  ),
                  title: Text(
                    isEnglish ? 'Restore from Backup JSON Text' : 'JSON கோப்பு / Text மூலம் Restore',
                    style: textFont.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    isEnglish
                        ? 'Paste the JSON contents of a shared backup file'
                        : 'பகிர்ந்த பேக்கப் JSON உரையை உள்ளிட்டு மீட்டெடுக்க',
                    style: textFont.copyWith(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _restoreFromJsonDialog();
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFFFF8E1),
                    child: Icon(Icons.cloud_download_outlined, color: AlpBrandColors.homeGold),
                  ),
                  title: Text(
                    isEnglish ? 'Google Drive Cloud Restore' : 'Google Drive-ல் இருந்து Restore',
                    style: textFont.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    isEnglish
                        ? 'Download and restore from your Google Drive backup'
                        : 'கூகுள் டிரைவ் கிளவுடில் இருந்து மீட்டெடுக்க',
                    style: textFont.copyWith(fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _restoreFromDrive();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _restoreFromJsonDialog() async {
    final isEnglish = widget.isEnglish;
    final textController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            isEnglish ? 'Restore from JSON' : 'JSON மூலம் Restore',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isEnglish
                    ? 'Paste the JSON text from your backup file here:'
                    : 'உங்கள் பேக்கப் JSON உள்ளடக்கத்தை இங்கே ஒட்டவும் (Paste):',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                maxLines: 6,
                decoration: InputDecoration(
                  hintText: '{"version": 1, "clients": [...]}',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.all(10),
                ),
              ),
            ],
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

    if (confirmed == true && textController.text.trim().isNotEmpty) {
      await _run(() async {
        final result = await _repo.restoreFromJson(textController.text.trim());
        await ref.read(clientsProvider.notifier).loadClients();
        return isEnglish
            ? 'Successfully restored ${result.restoredCount} clients!'
            : '${result.restoredCount} வாடிக்கையாளர்கள் வெற்றிகரமாக மீட்டெடுக்கப்பட்டனர்!';
      });
    }
  }

  Future<void> _restoreFromDrive() async {
    final isEnglish = widget.isEnglish;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            isEnglish ? 'Restore from Drive?' : 'Drive-ல் இருந்து restore?',
          ),
          content: Text(
            isEnglish
                ? 'Clients in the backup will be merged into this phone. '
                    'Local-only clients are kept.'
                : 'Backup clients இந்த phone-ல merge ஆகும். Local-only '
                    'clients நீங்காது.',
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
              ? 'Backup client horoscopes to File / WhatsApp or Google Drive.'
              : 'வாடிக்கையாளர் ஜாதகங்களை கோப்பாகவோ (வாட்ஸ்அப்) அல்லது கூகுள் டிரைவிலோ சேமிக்கலாம்.',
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
                label: isEnglish ? 'Backup' : 'பேக்கப்',
                icon: Icons.cloud_upload_outlined,
                onPressed: _busy ? null : _showBackupOptions,
                textFont: textFont,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BackupActionButton(
                label: isEnglish ? 'Restore' : 'ரீஸ்டோர்',
                icon: Icons.cloud_download_outlined,
                onPressed: _busy ? null : _showRestoreOptions,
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
