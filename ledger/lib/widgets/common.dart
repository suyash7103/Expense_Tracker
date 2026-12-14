import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Ledger',
      style: GoogleFonts.fraunces(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.4,
        height: 1,
        foreground: Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF4E6),
              LedgerColors.brass,
              Color(0xFF8FD4C0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size * 4.2, size)),
      ),
    );
  }
}

/// Soft charcoal atmosphere with warm brass + cool teal haze.
class Atmosphere extends StatelessWidget {
  const Atmosphere({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                LedgerColors.voidBlack,
                LedgerColors.bg,
                Color(0xFF0D1116),
              ],
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -40,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    LedgerColors.brass.withValues(alpha: 0.14),
                    LedgerColors.brass.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 80,
          left: -60,
          child: IgnorePointer(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF1E3A4C).withValues(alpha: 0.35),
                    const Color(0xFF1E3A4C).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding,
    this.glow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: glow
              ? LedgerColors.brass.withValues(alpha: 0.28)
              : LedgerColors.line,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            LedgerColors.elevated.withValues(alpha: 0.95),
            LedgerColors.surface.withValues(alpha: 0.88),
            if (glow) LedgerColors.brass.withValues(alpha: 0.06),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class ProgressTrack extends StatelessWidget {
  const ProgressTrack({
    super.key,
    required this.value,
    this.over = false,
  });

  final double value;
  final bool over;

  @override
  Widget build(BuildContext context) {
    final t = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: t),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        return Container(
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: Colors.white.withValues(alpha: 0.06),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: v == 0 ? 0.02 : v,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: LinearGradient(
                    colors: over
                        ? [
                            LedgerColors.danger.withValues(alpha: 0.7),
                            LedgerColors.danger,
                          ]
                        : [
                            LedgerColors.brass.withValues(alpha: 0.55),
                            LedgerColors.amber,
                            LedgerColors.mint.withValues(alpha: 0.85),
                          ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 16,
  });

  final Widget child;
  final Duration delay;
  final double offset;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 520 + delay.inMilliseconds.clamp(0, 400)),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        final delayed = delay == Duration.zero
            ? t
            : ((t - delay.inMilliseconds / 900).clamp(0.0, 1.0));
        final eased = Curves.easeOutCubic.transform(delayed);
        return Opacity(
          opacity: eased,
          child: Transform.translate(
            offset: Offset(0, offset * (1 - eased)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.subtitle});

  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: GoogleFonts.fraunces(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
            color: LedgerColors.ink,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: GoogleFonts.manrope(
              color: LedgerColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
