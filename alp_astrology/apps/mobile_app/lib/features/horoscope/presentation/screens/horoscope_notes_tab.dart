import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/layout/alp_responsive.dart';
import '../../../../shared/widgets/alp_form_widgets.dart';
import '../../../../theme/alp_brand_colors.dart';
import '../../../../theme/alp_typography.dart';
import '../../domain/entities/birth_details.dart';
import '../providers/horoscope_notes_provider.dart';

/// Paid horoscope notes editor — persisted per client.
class HoroscopeNotesTab extends ConsumerStatefulWidget {
  const HoroscopeNotesTab({
    required this.birthDetails,
    required this.isEnglish,
    super.key,
  });

  final BirthDetails birthDetails;
  final bool isEnglish;

  @override
  ConsumerState<HoroscopeNotesTab> createState() => _HoroscopeNotesTabState();
}

class _HoroscopeNotesTabState extends ConsumerState<HoroscopeNotesTab> {
  final TextEditingController _controller = TextEditingController();
  bool _isSaving = false;
  bool _isDirty = false;
  String? _loadedClientId;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncLoadedNotes(String? notes) {
    if (_loadedClientId == widget.birthDetails.clientId && _isDirty) {
      return;
    }
    _loadedClientId = widget.birthDetails.clientId;
    _controller.text = notes ?? '';
    _isDirty = false;
  }

  Future<void> _saveNotes() async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref.read(horoscopeNotesRepositoryProvider).saveNotes(
            clientId: widget.birthDetails.clientId,
            notes: _controller.text,
          );
      if (!mounted) {
        return;
      }
      setState(() {
        _isDirty = false;
        _isSaving = false;
      });
      ref.invalidate(horoscopeNotesProvider(widget.birthDetails.clientId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEnglish ? 'Notes saved.' : 'குறிப்பு சேமிக்கப்பட்டது.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEnglish
                ? 'Unable to save notes.'
                : 'குறிப்பை சேமிக்க முடியவில்லை.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(horoscopeNotesProvider(widget.birthDetails.clientId));
    final bodyFont = AlpTypography.forLanguage(isEnglish: widget.isEnglish);

    return notesAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AlpBrandColors.homeGold),
      ),
      error: (_, __) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            widget.isEnglish
                ? 'Unable to load notes.'
                : 'குறிப்பை ஏற்ற முடியவில்லை.',
            textAlign: TextAlign.center,
            style: bodyFont.copyWith(color: AlpBrandColors.textSecondary),
          ),
        ),
      ),
      data: (notes) {
        _syncLoadedNotes(notes);

        return ListView(
          padding: EdgeInsets.fromLTRB(
            AlpResponsive.pageHorizontalPadding(context),
            12,
            AlpResponsive.pageHorizontalPadding(context),
            AlpFormLayout.sectionGap,
          ),
          children: [
            Center(
              child: SizedBox(
                width: 220,
                height: 44,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _isSaving
                        ? null
                        : AlpBrandColors.homeGoldGradient,
                    color: _isSaving
                        ? AlpBrandColors.homeGoldBorder.withValues(alpha: 0.65)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: _isSaving
                        ? null
                        : [
                            BoxShadow(
                              color: AlpBrandColors.homeGold.withValues(
                                alpha: 0.28,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveNotes,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      disabledForegroundColor:
                          Colors.white.withValues(alpha: 0.75),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            widget.isEnglish ? 'Save Events' : 'நிகழ்வு சேமி',
                            style: bodyFont.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.isEnglish ? 'Notes:' : 'குறிப்பு:',
              style: bodyFont.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontStyle: FontStyle.italic,
                color: AlpBrandColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AlpBrandColors.homeGoldBorder.withValues(alpha: 0.95),
                  width: 1.5,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: TextField(
                controller: _controller,
                minLines: 14,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                style: bodyFont.copyWith(
                  fontSize: 14,
                  height: 1.45,
                  color: AlpBrandColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: widget.isEnglish
                      ? 'Type horoscope-related notes here…'
                      : 'ஜாதகம் தொடர்பான குறிப்புகளை இங்கே எழுதுங்கள்…',
                  hintStyle: bodyFont.copyWith(
                    fontSize: 14,
                    color: AlpBrandColors.textSecondary,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (_) {
                  if (!_isDirty) {
                    setState(() => _isDirty = true);
                  }
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
