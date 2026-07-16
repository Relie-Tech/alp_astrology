import 'package:flutter/material.dart';

import '../../../../shared/widgets/alp_form_widgets.dart';

/// Pulsing placeholder block for Panchangam loading states.
class PanchangamSkeletonBox extends StatefulWidget {
  const PanchangamSkeletonBox({
    required this.height,
    this.width,
    this.borderRadius = 8,
    super.key,
  });

  final double height;
  final double? width;
  final double borderRadius;

  @override
  State<PanchangamSkeletonBox> createState() => _PanchangamSkeletonBoxState();
}

class _PanchangamSkeletonBoxState extends State<PanchangamSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            color: Color.lerp(
              const Color(0xFFE8EAEF),
              const Color(0xFFF3F4F7),
              _controller.value,
            ),
          ),
        );
      },
    );
  }
}

/// Hero card skeleton shown while day data loads.
class PanchangamHeroSkeleton extends StatelessWidget {
  const PanchangamHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PanchangamSkeletonBox(height: 22, width: 180),
          SizedBox(height: 10),
          PanchangamSkeletonBox(height: 14, width: 240),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: PanchangamSkeletonBox(height: 44)),
              SizedBox(width: 10),
              Expanded(child: PanchangamSkeletonBox(height: 44)),
            ],
          ),
          SizedBox(height: 12),
          PanchangamSkeletonBox(height: 56),
        ],
      ),
    );
  }
}

/// Month calendar tab loading placeholder (column only — parent provides scroll).
class PanchangamMonthSkeleton extends StatelessWidget {
  const PanchangamMonthSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
            border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  for (var i = 0; i < 7; i++)
                    const Expanded(
                      child: Center(
                        child: PanchangamSkeletonBox(height: 10, width: 18),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 35,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 0.82,
                ),
                itemBuilder: (_, __) => const PanchangamSkeletonBox(
                  height: 36,
                  borderRadius: 8,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _CardSkeleton(rowCount: 4),
        const SizedBox(height: 12),
        const _CardSkeleton(rowCount: 3),
      ],
    );
  }
}

/// Main Panchangam tab list skeleton.
class PanchangamGridSkeleton extends StatelessWidget {
  const PanchangamGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        4,
        AlpFormLayout.pageH,
        AlpFormLayout.sectionGap,
      ),
      children: const [
        PanchangamHeroSkeleton(),
        SizedBox(height: 8),
        _CardSkeleton(rowCount: 5),
        SizedBox(height: 12),
        _CardSkeleton(rowCount: 3),
        SizedBox(height: 12),
        _CardSkeleton(rowCount: 4),
      ],
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton({required this.rowCount});

  final int rowCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AlpFormLayout.cardRadius),
        border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PanchangamSkeletonBox(height: 12, width: 120),
          const SizedBox(height: 14),
          for (var index = 0; index < rowCount; index++) ...[
            const PanchangamSkeletonBox(height: 14, width: 90),
            const SizedBox(height: 6),
            const PanchangamSkeletonBox(height: 18),
            if (index < rowCount - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

/// Hora tab skeleton with sun strip + slot rows.
class PanchangamHoraSkeleton extends StatelessWidget {
  const PanchangamHoraSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AlpFormLayout.pageH,
        8,
        AlpFormLayout.pageH,
        AlpFormLayout.sectionGap,
      ),
      children: const [
        Row(
          children: [
            Expanded(child: PanchangamSkeletonBox(height: 52, borderRadius: 12)),
            SizedBox(width: 10),
            Expanded(child: PanchangamSkeletonBox(height: 52, borderRadius: 12)),
          ],
        ),
        SizedBox(height: 16),
        PanchangamSkeletonBox(height: 12, width: 80),
        SizedBox(height: 12),
        PanchangamSkeletonBox(height: 64, borderRadius: 12),
        SizedBox(height: 8),
        PanchangamSkeletonBox(height: 64, borderRadius: 12),
        SizedBox(height: 8),
        PanchangamSkeletonBox(height: 64, borderRadius: 12),
      ],
    );
  }
}

/// Small inline skeleton for date navigator Tamil line.
class PanchangamDateLineSkeleton extends StatelessWidget {
  const PanchangamDateLineSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 6),
      child: PanchangamSkeletonBox(height: 13, width: 140),
    );
  }
}
