import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alp_mobile_app/theme/alp_typography.dart';
import '../../../../app/providers/isar_providers.dart';
import '../../../../core/sync/cloud_sync_service.dart';
import '../../../../theme/alp_brand_colors.dart';

class AlpCloudSyncCard extends ConsumerStatefulWidget {
  const AlpCloudSyncCard({super.key, this.compact = false});
  
  final bool compact;
  
  @override
  ConsumerState<AlpCloudSyncCard> createState() => _AlpCloudSyncCardState();
}

class _AlpCloudSyncCardState extends ConsumerState<AlpCloudSyncCard> {
  bool _isSyncing = false;
  String? _lastSyncStatus;

  Future<void> _handleSync() async {
    setState(() {
      _isSyncing = true;
      _lastSyncStatus = null;
    });

    try {
      final isarDb = ref.read(isarDatabaseProvider);
      final syncService = CloudSyncService(isarDb);
      await syncService.syncLocalToCloud();
      
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _lastSyncStatus = 'Synced successfully just now';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup successful!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _lastSyncStatus = 'Sync failed';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.compact) {
      return ElevatedButton.icon(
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
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: AlpBrandColors.homeCardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AlpBrandColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.cloud_upload_outlined,
              color: AlpBrandColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sync to Cloud',
                  style: context.alpFont(const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  )),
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
                    'Backup your clients and horoscopes safely',
                    style: context.alpFont(const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    )),
                  ),
              ],
            ),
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
    );
  }
}
