import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import '../../../../app/providers/isar_providers.dart';
import '../../../../core/sync/cloud_sync_service.dart';
import '../../../../theme/alp_brand_colors.dart';
import 'alp_cloud_account_dialog.dart';

class AlpCloudSyncCard extends ConsumerStatefulWidget {
  const AlpCloudSyncCard({super.key, this.compact = false});
  
  final bool compact;
  
  @override
  ConsumerState<AlpCloudSyncCard> createState() => _AlpCloudSyncCardState();
}

class _AlpCloudSyncCardState extends ConsumerState<AlpCloudSyncCard> {
  bool _isSyncing = false;
  String? _lastSyncStatus;

  CloudSyncService _getSyncService() {
    final clientDataSource = ref.read(clientLocalDataSourceProvider);
    final isarDb = kIsWeb ? null : ref.read(isarDatabaseProvider);
    return CloudSyncService(isarDb, clientDataSource: clientDataSource);
  }

  Future<void> _handleSync() async {
    final syncService = _getSyncService();
    if (!syncService.isAuthenticated && syncService.currentUser == null) {
      await _showAccountDialog();
      return;
    }

    setState(() {
      _isSyncing = true;
      _lastSyncStatus = null;
    });

    try {
      final result = await syncService.syncBidirectional();
      
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _lastSyncStatus = 'Synced (${result.uploaded} sent, ${result.downloaded} received)';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sync completed! ↑${result.uploaded} sent, ↓${result.downloaded} received.'),
            backgroundColor: const Color(0xFF16A34A),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _lastSyncStatus = 'Sync failed';
        });
        String message = 'Backup failed: $e';
        if (e.toString().contains('permission-denied')) {
          message = 'Firestore Permission Denied: Firebase Console -> Firestore Database -> Rules-ல் விதிகளை Publish செய்யவும்.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: const Color(0xFFDC2626)),
        );
      }
    }
  }

  Future<void> _showAccountDialog() async {
    final syncService = _getSyncService();
    await AlpCloudAccountDialog.show(
      context: context,
      syncService: syncService,
      onSyncRequested: _handleSync,
      onStateChanged: () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final syncService = _getSyncService();
    final isAuth = syncService.isAuthenticated;
    final currentIdent = syncService.userIdentifier;

    if (widget.compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: _showAccountDialog,
            icon: Icon(
              isAuth ? Icons.account_circle : Icons.account_circle_outlined,
              color: isAuth ? Colors.green.shade700 : AlpBrandColors.primary,
            ),
            tooltip: 'Cloud Account ($currentIdent)',
          ),
          ElevatedButton.icon(
            onPressed: _isSyncing ? null : _handleSync,
            icon: _isSyncing 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.cloud_upload_outlined, size: 20),
            label: Text(_isSyncing ? 'Syncing...' : 'Cloud Backup'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AlpBrandColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAuth ? const Color(0xFFBBF7D0) : const Color(0xFFE5E7EB),
        ),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isAuth
                      ? const Color(0xFFDCFCE7)
                      : AlpBrandColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isAuth ? Icons.cloud_done_rounded : Icons.cloud_upload_outlined,
                  color: isAuth ? const Color(0xFF16A34A) : AlpBrandColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Sync to Cloud',
                          style: context.alpFont(const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          )),
                        ),
                        if (isAuth) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Linked',
                              style: TextStyle(fontSize: 10, color: Color(0xFF15803D), fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (_lastSyncStatus != null)
                      Text(
                        _lastSyncStatus!,
                        style: context.alpFont(const TextStyle(
                          fontSize: 13,
                          color: Colors.green,
                          fontWeight: FontWeight.w500,
                        )),
                      )
                    else
                      Text(
                        isAuth ? currentIdent : 'Backup your clients and horoscopes safely',
                        style: context.alpFont(TextStyle(
                          fontSize: 13,
                          color: isAuth ? const Color(0xFF334155) : const Color(0xFF64748B),
                          fontWeight: isAuth ? FontWeight.w500 : FontWeight.normal,
                        )),
                      ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _showAccountDialog,
                icon: Icon(
                  isAuth ? Icons.verified_user_rounded : Icons.login_rounded,
                  color: isAuth ? const Color(0xFF16A34A) : const Color(0xFF64748B),
                ),
                tooltip: isAuth ? 'Account: $currentIdent' : 'Sign in to link devices',
              ),
              ElevatedButton(
                onPressed: _isSyncing ? null : _handleSync,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AlpBrandColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                child: _isSyncing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Backup'),
              ),
            ],
          ),
          if (!isAuth) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: _showAccountDialog,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Row(
                  children: [
                    const Icon(Icons.sync_alt_rounded, size: 14, color: AlpBrandColors.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ஒரே கணக்கில் பல சாதனங்களை (Phone, Laptop) இணைக்க உள்நுழைக →',
                        style: context.alpFont(const TextStyle(
                          fontSize: 12,
                          color: AlpBrandColors.primary,
                          fontWeight: FontWeight.w600,
                        )),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
