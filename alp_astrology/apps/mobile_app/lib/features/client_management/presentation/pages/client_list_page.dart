import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../shared/layout/alp_breakpoints.dart';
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
import '../../../backup_restore/presentation/pages/backup_restore_page.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../domain/entities/client.dart';
import '../providers/clients_provider.dart';
import '../widgets/client_detail_expansion_card.dart';
import '../../../horoscope/domain/mappers/client_birth_details_mapper.dart';
import '../../../horoscope/presentation/pages/birth_details_page.dart';
import '../../../horoscope/presentation/pages/horoscope_result_page.dart';

/// Premium client list with search and expandable client detail panel.
class ClientListPage extends ConsumerStatefulWidget {
  const ClientListPage({super.key, this.isSelectionMode = false});
  
  final bool isSelectionMode;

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
            actions: [
              IconButton(
                icon: const Icon(Icons.cloud_sync_outlined),
                tooltip: isEnglish ? 'Backup & Restore' : 'பேக்கப் & ரீஸ்டோர்',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const BackupRestorePage(),
                    ),
                  );
                },
              ),
            ],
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
                            : AlpBreakpoints.useTableLayout(AlpResponsive.widthOf(context))
                                ? _DesktopClientTable(
                                    clients: clients,
                                    isEnglish: isEnglish,
                                    isSelectionMode: widget.isSelectionMode,
                                    onSelect: (client) => Navigator.of(context).pop(client),
                                    onLoadHoroscope: (client) => _loadHoroscope(context, client),
                                    onEdit: (client) => _openEdit(context, client),
                                    onDelete: (client) => _confirmDelete(context, client),
                                  )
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
                                        onHeaderTap: () {
                                          if (widget.isSelectionMode) {
                                            Navigator.of(context).pop(client);
                                          } else {
                                            _loadHoroscope(context, client);
                                          }
                                        },
                                        onToggleExpand: () => _toggleExpanded(client),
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
                                                onLoadHoroscope: () {
                                                  if (widget.isSelectionMode) {
                                                    Navigator.of(context).pop(client);
                                                  } else {
                                                    _loadHoroscope(context, client);
                                                  }
                                                },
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
    this.onToggleExpand,
    required this.expansion,
  });

  final int listNumber;
  final Client client;
  final bool isEnglish;
  final bool isExpanded;
  final VoidCallback onHeaderTap;
  final VoidCallback? onToggleExpand;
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
                  padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AlpBrandColors.primary.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: AlpBrandColors.homeGold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$listNumber. ${client.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: titleFont.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isExpanded
                                    ? AlpBrandColors.homeGold
                                    : AlpBrandColors.textPrimary,
                              ),
                            ),
                            if (client.listSubtitle.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                client.listSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: titleFont.copyWith(
                                  fontSize: 12.5,
                                  color: AlpBrandColors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (onToggleExpand != null)
                        IconButton(
                          icon: Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.more_vert_rounded,
                            color: AlpBrandColors.homeGold,
                          ),
                          tooltip: isEnglish ? 'Details & Edit' : 'விவரங்கள் / திருத்து',
                          onPressed: onToggleExpand,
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

class _DesktopClientTable extends StatelessWidget {
  const _DesktopClientTable({
    required this.clients,
    required this.isEnglish,
    required this.isSelectionMode,
    required this.onSelect,
    required this.onLoadHoroscope,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Client> clients;
  final bool isEnglish;
  final bool isSelectionMode;
  final ValueChanged<Client> onSelect;
  final ValueChanged<Client> onLoadHoroscope;
  final ValueChanged<Client> onEdit;
  final ValueChanged<Client> onDelete;

  @override
  Widget build(BuildContext context) {
    final pageH = AlpResponsive.pageHorizontalPadding(context);
    
    return Padding(
      padding: EdgeInsets.fromLTRB(pageH, 8, pageH, AlpFormLayout.sectionGap),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Table Header
            Container(
              color: AlpBrandColors.homeCream,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _HeaderLabel(isEnglish ? 'Name' : 'பெயர்', isEnglish: isEnglish),
                  ),
                  Expanded(
                    flex: 2,
                    child: _HeaderLabel(isEnglish ? 'Date of Birth' : 'பிறந்த தேதி', isEnglish: isEnglish),
                  ),
                  Expanded(
                    flex: 2,
                    child: _HeaderLabel(isEnglish ? 'Time' : 'நேரம்', isEnglish: isEnglish),
                  ),
                  Expanded(
                    flex: 2,
                    child: _HeaderLabel(isEnglish ? 'Location' : 'ஊர்', isEnglish: isEnglish),
                  ),
                  if (!isSelectionMode)
                    const SizedBox(width: 140), // Actions column width
                ],
              ),
            ),
            const Divider(height: 1),
            // Table Rows
            Expanded(
              child: ListView.separated(
                itemCount: clients.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final client = clients[index];
                  return _TableRow(
                    client: client,
                    isEnglish: isEnglish,
                    isSelectionMode: isSelectionMode,
                    onSelect: () => onSelect(client),
                    onLoadHoroscope: () => onLoadHoroscope(client),
                    onEdit: () => onEdit(client),
                    onDelete: () => onDelete(client),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderLabel extends StatelessWidget {
  const _HeaderLabel(this.text, {required this.isEnglish});
  final String text;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: AlpBrandColors.textSecondary,
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.client,
    required this.isEnglish,
    required this.isSelectionMode,
    required this.onSelect,
    required this.onLoadHoroscope,
    required this.onEdit,
    required this.onDelete,
  });

  final Client client;
  final bool isEnglish;
  final bool isSelectionMode;
  final VoidCallback onSelect;
  final VoidCallback onLoadHoroscope;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final fontStyle = AlpTypography.forLanguage(isEnglish: isEnglish);
    final valStyle = fontStyle.copyWith(fontSize: 14, color: AlpBrandColors.textPrimary);
    
    final dobStr = client.dateOfBirth != null 
        ? DateFormat('dd MMM yyyy').format(client.dateOfBirth!)
        : '—';
    final tobStr = client.timeOfBirth != null
        ? DateFormat('hh:mm a').format(client.timeOfBirth!)
        : '—';

    Widget rowContent = Row(
      children: [
        Expanded(
          flex: 3,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_awesome,
                size: 16,
                color: AlpBrandColors.homeGold,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  client.name,
                  style: valStyle.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AlpBrandColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(dobStr, style: valStyle),
        ),
        Expanded(
          flex: 2,
          child: Text(tobStr, style: valStyle),
        ),
        Expanded(
          flex: 2,
          child: Text(
            client.city.isEmpty ? '—' : client.city,
            style: valStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!isSelectionMode)
          SizedBox(
            width: 140,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: isEnglish ? 'Load Horoscope' : 'ஜாதகம்',
                  icon: const Icon(Icons.auto_awesome, size: 20),
                  color: AlpBrandColors.primary,
                  onPressed: onLoadHoroscope,
                ),
                IconButton(
                  tooltip: isEnglish ? 'Edit' : 'திருத்து',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: AlpBrandColors.textSecondary,
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: isEnglish ? 'Delete' : 'நீக்கு',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: Colors.red.shade400,
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
      ],
    );

    return InkWell(
      onTap: isSelectionMode ? onSelect : onLoadHoroscope,
      hoverColor: AlpBrandColors.primary.withValues(alpha: 0.04),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: rowContent,
      ),
    );
  }
}
