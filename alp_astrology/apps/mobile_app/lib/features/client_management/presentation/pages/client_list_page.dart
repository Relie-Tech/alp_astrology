import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../../shared/widgets/alp_premium_form_scope.dart';
import '../../../../shared/widgets/alp_responsive_screen.dart';
import '../../../../shared/widgets/alp_screen_watermark.dart';
import '../../../../shared/widgets/app_language_builder.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../backup_restore/presentation/widgets/client_drive_backup_bar.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../domain/entities/client.dart';
import '../providers/clients_provider.dart';
import '../widgets/client_detail_expansion_card.dart';
import '../../../horoscope/domain/mappers/client_birth_details_mapper.dart';
import '../../../horoscope/presentation/pages/birth_details_page.dart';
import '../../../horoscope/presentation/pages/horoscope_result_page.dart';

/// Premium client list with search and expandable client detail panel.
class ClientListPage extends ConsumerStatefulWidget {
  const ClientListPage({super.key});

  @override
  ConsumerState<ClientListPage> createState() => _ClientListPageState();
}

class _ClientListPageState extends ConsumerState<ClientListPage> {
  late final TextEditingController _searchController;
  String? _expandedClientId;
  final Map<String, bool> _deleteFromCloud = <String, bool>{};

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(clientsProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleExpanded(Client client) {
    setState(() {
      _expandedClientId =
          _expandedClientId == client.id ? null : client.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final clients = ref.watch(filteredClientsProvider);

    return AppLanguageBuilder(
      builder: (context, isEnglish) {
        return Scaffold(
          backgroundColor: AlpBrandColors.homeCream,
          appBar: AlpGradientAppBar(
            title: isEnglish ? 'Clients' : 'வாடிக்கையாளர்கள்',
          ),
          body: AlpPremiumFormScope(
            child: AlpResponsiveScreen(
              top: false,
              child: Stack(
                children: [
                  const AlpScreenWatermark(),
                  Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          AlpResponsive.pageHorizontalPadding(context),
                          AlpFormLayout.sectionGap,
                          AlpResponsive.pageHorizontalPadding(context),
                          8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ClientDriveBackupBar(isEnglish: isEnglish),
                            const SizedBox(height: 14),
                            AlpFormTextField(
                              label: isEnglish ? 'Search' : 'தேடு',
                              hint: isEnglish
                                  ? 'Enter user name for searching'
                                  : 'பெயர் தேட இங்கே டைப் செய்யவும்',
                              prefixIcon: Icons.search,
                              controller: _searchController,
                              onChanged: ref
                                  .read(clientsProvider.notifier)
                                  .setSearchQuery,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: clients.isEmpty
                            ? _EmptyClientsState(isEnglish: isEnglish)
                            : ListView.separated(
                                padding: EdgeInsets.fromLTRB(
                                  AlpResponsive.pageHorizontalPadding(context),
                                  8,
                                  AlpResponsive.pageHorizontalPadding(context),
                                  AlpFormLayout.sectionGap,
                                ),
                                itemCount: clients.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final client = clients[index];
                                  final isExpanded =
                                      _expandedClientId == client.id;
                                  return _ClientListEntry(
                                    listNumber: index + 1,
                                    client: client,
                                    isEnglish: isEnglish,
                                    isExpanded: isExpanded,
                                    onHeaderTap: () => _toggleExpanded(client),
                                    expansion: isExpanded
                                        ? ClientDetailExpansionCard(
                                            client: client,
                                            isEnglish: isEnglish,
                                            deleteFromCloud:
                                                _deleteFromCloud[client.id] ??
                                                    false,
                                            onDeleteFromCloudChanged: (value) {
                                              setState(() {
                                                _deleteFromCloud[client.id] =
                                                    value ?? false;
                                              });
                                            },
                                            onSendEmail: () =>
                                                _sendClientEmail(context, client),
                                            onLoadHoroscope: () =>
                                                _loadHoroscope(context, client),
                                            onModifyData: () =>
                                                _openEdit(context, client),
                                            onDelete: () =>
                                                _confirmDelete(context, client),
                                          )
                                        : null,
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _loadHoroscope(BuildContext context, Client client) async {
    final details = birthDetailsFromClient(client);
    if (details == null) {
      final isEnglish = appLanguageNotifier.value == 'en';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish
                ? 'Complete birth details first — use Modify Data'
                : 'பிறப்பு விவரங்கள் முழுமையாக்கவும் — திருத்து பயன்படுத்தவும்',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      await _openEdit(context, client);
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HoroscopeResultPage(birthDetails: details),
      ),
    );
  }

  Future<void> _openEdit(BuildContext context, Client client) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BirthDetailsPage(client: client),
      ),
    );
  }

  Future<void> _sendClientEmail(BuildContext context, Client client) async {
    final isEnglish = appLanguageNotifier.value == 'en';
    final dob = client.dateOfBirth;
    final tob = client.timeOfBirth;
    final bodyLines = <String>[
      if (dob != null)
        '${isEnglish ? 'Date of Birth' : 'பிறந்த தேதி'}: ${DateFormat('d-M-yyyy').format(dob)}',
      if (tob != null)
        '${isEnglish ? 'Time of Birth' : 'பிறந்த நேரம்'}: ${DateFormat('H:m:s').format(tob)}',
      if (client.city.trim().isNotEmpty)
        '${isEnglish ? 'Place of Birth' : 'பிறந்த ஊர்'}: ${client.city.trim().toUpperCase()}',
    ];
    final uri = Uri(
      scheme: 'mailto',
      queryParameters: <String, String>{
        'subject': 'ALP — ${client.name}',
        if (bodyLines.isNotEmpty) 'body': bodyLines.join('\n'),
      },
    );

    final launched = await launchUrl(uri);
    if (!context.mounted) {
      return;
    }
    if (!launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEnglish
                ? 'No email app found on this device'
                : 'மின்னஞ்சல் செயலி கிடைக்கவில்லை',
          ),
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Client client) async {
    final isEnglish = appLanguageNotifier.value == 'en';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          isEnglish ? 'Delete Client' : 'வாடிக்கையாளரை நீக்கு',
          style: AlpTypography.english(
            const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        content: Text(
          isEnglish
              ? 'Delete "${client.name}"? This cannot be undone.'
              : '"${client.name}" நீக்கவா? இதை மீளமுடியாது.',
          style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
            fontSize: 14,
            color: AlpBrandColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(isEnglish ? 'Cancel' : 'ரத்து'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              isEnglish ? 'Delete' : 'நீக்கு',
              style: TextStyle(color: Colors.red.shade700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    await ref.read(clientsProvider.notifier).deleteClient(client.id);

    if (!context.mounted) {
      return;
    }

    setState(() {
      if (_expandedClientId == client.id) {
        _expandedClientId = null;
      }
      _deleteFromCloud.remove(client.id);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isEnglish ? 'Client deleted' : 'வாடிக்கையாளர் நீக்கப்பட்டது',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}

class _ClientListEntry extends StatelessWidget {
  const _ClientListEntry({
    required this.listNumber,
    required this.client,
    required this.isEnglish,
    required this.isExpanded,
    required this.onHeaderTap,
    required this.expansion,
  });

  final int listNumber;
  final Client client;
  final bool isEnglish;
  final bool isExpanded;
  final VoidCallback onHeaderTap;
  final Widget? expansion;

  @override
  Widget build(BuildContext context) {
    final titleFont = AlpTypography.forLanguage(isEnglish: isEnglish);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isExpanded
                ? AlpBrandColors.homeGold.withValues(alpha: 0.65)
                : AlpBrandColors.homeGoldBorder.withValues(alpha: 0.85),
            width: isExpanded ? 1.5 : 1,
          ),
          boxShadow: isExpanded
              ? [
                  BoxShadow(
                    color: AlpBrandColors.homeGold.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : AlpBrandColors.homeCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onHeaderTap,
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(16),
                  bottom: Radius.circular(isExpanded ? 0 : 16),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$listNumber. ${client.name}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: titleFont.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isExpanded
                                ? AlpBrandColors.homeGold
                                : AlpBrandColors.textPrimary,
                          ),
                        ),
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AlpBrandColors.homeGold,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (expansion != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: expansion!,
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyClientsState extends StatelessWidget {
  const _EmptyClientsState({required this.isEnglish});

  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 72,
              color: AlpBrandColors.homeGold.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 16),
            Text(
              isEnglish ? 'No Clients Yet' : 'வாடிக்கையாளர்கள் இல்லை',
              textAlign: TextAlign.center,
              style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AlpBrandColors.homeGold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isEnglish
                  ? 'Add clients from the Horoscope form'
                  : 'ஜாதகம் படிவத்திலிருந்து வாடிக்கையாளரைச் சேர்க்கவும்',
              textAlign: TextAlign.center,
              style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                fontSize: 14,
                color: AlpBrandColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
