import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/isar_providers.dart';
import '../../../../core/sync/cloud_sync_service.dart';
import '../../../../shared/assets/alp_assets.dart';
import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/utils/pwa_install_helper.dart';
import 'alp_cloud_account_dialog.dart';
import 'alp_home_layout.dart';


/// Orange gradient header with centred logo — curved into cream content below.
class AlpHomeHeader extends StatelessWidget {
  const AlpHomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = AlpResponsive.viewPaddingOf(context).top;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final headerHeight = screenHeight * AlpHomeLayout.headerHeightFraction;

    return SizedBox(
      height: headerHeight,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFBBF24), // Surya Golden Glow
              Color(0xFFD97706), // Royal Amber
              Color(0xFFB45309), // Deep Saffron
            ],
          ),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(AlpHomeLayout.headerBottomRadius),
            bottomRight: Radius.circular(AlpHomeLayout.headerBottomRadius),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD97706).withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(top: topInset),
          child: Stack(
            children: [
              // Subtle golden micro-line at bottom
              Positioned(
                bottom: 0,
                left: 32,
                right: 32,
                child: Container(
                  height: 1.5,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0xFFFEF3C7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final byWidth =
                      constraints.maxWidth * AlpHomeLayout.logoWidthFraction;
                  final byHeight =
                      constraints.maxHeight * AlpHomeLayout.logoHeightFraction;
                  final logoSize = ((byWidth < byHeight ? byWidth : byHeight) * 1.15).clamp(
                    AlpHomeLayout.logoMinSize,
                    AlpHomeLayout.logoMaxSize + 18,
                  );

                  return Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Radial ambient glow
                        Container(
                          width: logoSize * 1.7,
                          height: logoSize * 1.7,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.28),
                                const Color(0xFFFDE68A).withValues(alpha: 0.12),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        // Embossed logo disc with golden rim
                        SizedBox(
                          width: logoSize,
                          height: logoSize,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFEF3C7),
                                width: 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFB45309).withValues(alpha: 0.35),
                                  blurRadius: 16,
                                  spreadRadius: 1,
                                ),
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(logoSize * 0.02),
                              child: ClipOval(
                                child: Transform.scale(
                                  scale: 1.42,
                                  child: AlpLogoImage(
                                    width: logoSize,
                                    height: logoSize,
                                    errorIconSize: logoSize * 0.48,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              if (kIsWeb && !isPwaInstalled())
                Positioned(
                  top: 8,
                  right: 14,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: triggerPwaInstall,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.download_for_offline_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              Localizations.localeOf(context).languageCode == 'ta'
                                  ? 'நிறுவுக'
                                  : 'Install App',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else if (!kIsWeb)
                const Positioned(
                  top: 8,
                  right: 14,
                  child: AlpCloudSyncHeaderAction(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact header button for cloud backup & account dialog on mobile devices.
class AlpCloudSyncHeaderAction extends ConsumerWidget {
  const AlpCloudSyncHeaderAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clientDataSource = ref.watch(clientLocalDataSourceProvider);
    final isarDb = kIsWeb ? null : ref.watch(isarDatabaseProvider);
    final syncService = CloudSyncService(isarDb, clientDataSource: clientDataSource);
    final isAuth = syncService.isAuthenticated;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          AlpCloudAccountDialog.show(
            context: context,
            syncService: syncService,
            onSyncRequested: () async {
              await syncService.syncBidirectional();
            },
            onStateChanged: () {},
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isAuth ? const Color(0xFF86EFAC) : Colors.white.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isAuth ? Icons.account_circle : Icons.cloud_outlined,
                color: isAuth ? const Color(0xFF86EFAC) : Colors.white,
                size: 16,
              ),
              const SizedBox(width: 5),
              Text(
                isAuth ? 'Cloud' : 'Backup',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
