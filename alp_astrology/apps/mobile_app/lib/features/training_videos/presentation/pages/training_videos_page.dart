import 'package:flutter/material.dart';
import '../../../../shared/layout/alp_breakpoints.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../../../shared/widgets/alp_gradient_app_bar.dart';
import '../../../settings/presentation/controllers/app_language_controller.dart';
import '../../data/training_lessons_repository.dart';
import '../../models/training_lesson.dart';
import '../../services/training_license_service.dart';
import '../widgets/secure_video_player.dart';
import '../widgets/training_activation_dialog.dart';
import '../widgets/training_expired_view.dart';

class TrainingVideosPage extends StatefulWidget {
  const TrainingVideosPage({super.key});

  @override
  State<TrainingVideosPage> createState() => _TrainingVideosPageState();
}

class _TrainingVideosPageState extends State<TrainingVideosPage> {
  final _repository = TrainingLessonsRepository();
  TrainingLicenseService? _licenseService;
  TrainingLicenseState _licenseState = const UnlicensedTrainingState();
  bool _isLoading = true;

  List<TrainingLesson> _lessons = [];
  TrainingLesson? _selectedLesson;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final service = await TrainingLicenseService.create();
    final state = await service.getCurrentState();
    final lessons = await _repository.loadLessons();

    if (!mounted) return;
    setState(() {
      _licenseService = service;
      _licenseState = state;
      _lessons = lessons;
      if (lessons.isNotEmpty) {
        _selectedLesson = lessons.first;
      }
      _isLoading = false;
    });
  }

  void _onActivated(ActiveTrainingState state) {
    setState(() {
      _licenseState = state;
    });
  }

  void _onReactivate() {
    setState(() {
      _licenseState = const UnlicensedTrainingState();
    });
  }

  Future<void> _logoutLicense() async {
    final isEn = appLanguageNotifier.value == 'en';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEn ? 'Logout Training Session?' : 'பயிற்சி அமர்வை வெளியேறவா?'),
        content: Text(
          isEn
              ? 'This will clear the current saved key on this device.'
              : 'இந்த சாதனத்தில் சேமிக்கப்பட்டுள்ள சாவியை நீக்கி வெளியேற விரும்புகிறீர்களா?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(isEn ? 'Cancel' : 'ரத்து'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFDC2626)),
            child: Text(isEn ? 'Logout' : 'வெளியேறு'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _licenseService?.clearLicense();
      if (!mounted) return;
      setState(() {
        _licenseState = const UnlicensedTrainingState();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, languageCode, _) {
        final isEnglish = languageCode == 'en';

        return Scaffold(
          backgroundColor: AlpBrandColors.homeCream,
          appBar: AlpGradientAppBar(
            title: isEnglish ? 'ALP Training Lessons' : 'பயிற்சி பாடங்கள் (ALP)',
            actions: [
              if (_licenseState is ActiveTrainingState) ...[
                _buildDaysRemainingBadge(
                  (_licenseState as ActiveTrainingState).daysRemaining,
                  isEnglish,
                ),
                IconButton(
                  tooltip: isEnglish ? 'Clear Key / Logout' : 'வெளியேறு',
                  icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 20),
                  onPressed: _logoutLicense,
                ),
              ],
            ],
          ),
          body: _buildBody(context, isEnglish, languageCode),
        );
      },
    );
  }

  Widget _buildDaysRemainingBadge(int days, bool isEnglish) {
    final isWarning = days <= 10;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isWarning
            ? const Color(0xFFDC2626).withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, color: Colors.white, size: 14),
          const SizedBox(width: 5),
          Text(
            isEnglish ? '$days days left' : 'இன்னும் $days நாள்',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool isEnglish, String languageCode) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF7C3AED),
        ),
      );
    }

    final state = _licenseState;
    if (state is UnlicensedTrainingState) {
      return Center(
        child: SingleChildScrollView(
          child: TrainingActivationDialog(
            service: _licenseService!,
            isEnglish: isEnglish,
            onSuccess: _onActivated,
          ),
        ),
      );
    }

    if (state is ExpiredTrainingState) {
      return Center(
        child: SingleChildScrollView(
          child: TrainingExpiredView(
            expiredAt: state.expiredAt,
            isEnglish: isEnglish,
            onReactivate: _onReactivate,
          ),
        ),
      );
    }

    if (_lessons.isEmpty) {
      return Center(
        child: Text(
          isEnglish ? 'No lessons available.' : 'பாடங்கள் எதுவும் கிடைக்கவில்லை.',
          style: AlpTypography.forLanguage(isEnglish: isEnglish),
        ),
      );
    }

    final activeState = state as ActiveTrainingState;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AlpBreakpoints.largeTablet;

    final filteredLessons = _lessons.where((lesson) {
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return lesson.lessonNumber.toString().contains(q) ||
          lesson.titleTamil.toLowerCase().contains(q) ||
          lesson.titleEnglish.toLowerCase().contains(q);
    }).toList();

    if (isWide) {
      return _buildWideLayout(context, activeState, filteredLessons, isEnglish, languageCode);
    }
    return _buildMobileLayout(context, activeState, filteredLessons, isEnglish, languageCode);
  }

  Widget _buildWideLayout(
    BuildContext context,
    ActiveTrainingState activeState,
    List<TrainingLesson> filteredLessons,
    bool isEnglish,
    String languageCode,
  ) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side: Video Player + Lesson info
          Expanded(
            flex: 6,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_selectedLesson != null) ...[
                    SecureVideoPlayer(
                      key: ValueKey(_selectedLesson!.videoId),
                      videoId: _selectedLesson!.videoId,
                      lessonTitle: _selectedLesson!.titleFor(languageCode),
                    ),
                    const SizedBox(height: 16),
                    _buildLessonDetailsCard(_selectedLesson!, activeState, isEnglish, languageCode),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          // Right side: 64 Lessons Playlist
          Expanded(
            flex: 4,
            child: _buildPlaylistContainer(filteredLessons, isEnglish, languageCode),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    ActiveTrainingState activeState,
    List<TrainingLesson> filteredLessons,
    bool isEnglish,
    String languageCode,
  ) {
    return Column(
      children: [
        if (_selectedLesson != null)
          SecureVideoPlayer(
            key: ValueKey(_selectedLesson!.videoId),
            videoId: _selectedLesson!.videoId,
            lessonTitle: _selectedLesson!.titleFor(languageCode),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _selectedLesson?.titleFor(languageCode) ?? '',
                  style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3E8FF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${_lessons.length} ${isEnglish ? 'Lessons' : 'பாடங்கள்'}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7C3AED),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _buildPlaylistContainer(filteredLessons, isEnglish, languageCode),
        ),
      ],
    );
  }

  Widget _buildLessonDetailsCard(
    TrainingLesson lesson,
    ActiveTrainingState activeState,
    bool isEnglish,
    String languageCode,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'பாடம் ${lesson.lessonNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  lesson.titleFor(languageCode),
                  style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AlpBrandColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isEnglish
                ? 'Akshaya Lagna Paddhati (ALP) Basic Curriculum. Video stream is secured and encrypted for student study.'
                : 'அட்சய லக்ன பத்ததி (ALP) அடிப்படை பயிற்சி வகுப்பு. மாணவர்களின் தனிப்பட்ட கற்றலுக்கான பிரத்யேக பாடத் தொகுப்பு.',
            style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
              fontSize: 13,
              color: AlpBrandColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistContainer(
    List<TrainingLesson> filteredLessons,
    bool isEnglish,
    String languageCode,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search & Filter header
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: isEnglish
                    ? 'Search lesson number (e.g. 12)...'
                    : 'பாட எண் அல்லது தலைப்பு தேடுக...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          // List of Lessons
          Expanded(
            child: ListView.separated(
              itemCount: filteredLessons.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = filteredLessons[index];
                final isSelected = item.id == _selectedLesson?.id;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedLesson = item;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    color: isSelected
                        ? const Color(0xFFF5F3FF)
                        : Colors.transparent,
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF7C3AED)
                                : const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: isSelected
                              ? const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22)
                              : Text(
                                  item.lessonNumber.toString().padLeft(2, '0'),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.titleFor(languageCode),
                                style: AlpTypography.forLanguage(isEnglish: isEnglish).copyWith(
                                  fontSize: 14,
                                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected
                                      ? const Color(0xFF7C3AED)
                                      : AlpBrandColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isEnglish ? 'Lesson Video' : 'பயிற்சி பாடம்',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isSelected
                                      ? const Color(0xFF6D28D9)
                                      : AlpBrandColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.equalizer_rounded,
                            color: Color(0xFF7C3AED),
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
