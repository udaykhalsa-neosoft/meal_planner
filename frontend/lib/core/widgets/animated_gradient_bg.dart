import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';

/// Next-gen mesh-style animated background
class AnimatedGradientBg extends StatelessWidget {
  final Widget child;

  const AnimatedGradientBg({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      child: Stack(
        children: [
          // ── Massive Liquid Blobs ────────────────────────────────────────
          Positioned(
            top: -150,
            right: -100,
            child: RepaintBoundary(
              child:
                  const _VibeBlob(
                        color: AppTheme.highlight,
                        size: 500,
                        opacity: 0.15,
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .move(
                        begin: const Offset(0, 0),
                        end: const Offset(-50, 40),
                        duration: 8.seconds,
                        curve: Curves.easeInOutSine,
                      )
                      .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.1, 0.9),
                        duration: 7.seconds,
                      )
                      .rotate(begin: 0, end: 1, duration: 20.seconds),
            ),
          ),

          Positioned(
            bottom: -200,
            left: -150,
            child: RepaintBoundary(
              child:
                  const _VibeBlob(
                        color: AppTheme.accent,
                        size: 600,
                        opacity: 0.12,
                      )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .move(
                        begin: const Offset(0, 0),
                        end: const Offset(60, -80),
                        duration: 10.seconds,
                        curve: Curves.easeInOutSine,
                      )
                      .scale(
                        begin: const Offset(0.9, 1.1),
                        end: const Offset(1.1, 1.0),
                        duration: 9.seconds,
                      )
                      .rotate(begin: 0, end: -1, duration: 25.seconds),
            ),
          ),

          Positioned(
            top: MediaQuery.sizeOf(context).height * 0.3,
            left: MediaQuery.sizeOf(context).width * 0.4,
            child:
                const _VibeBlob(
                      color: AppTheme.highlightAlt,
                      size: 400,
                      opacity: 0.15,
                    )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .move(
                      begin: const Offset(0, 0),
                      end: const Offset(100, 100),
                      duration: 12.seconds,
                      curve: Curves.easeInOutSine,
                    ),
          ),

          // ── Glass noise overlay (Optional, but adds massive texture) ──
          Positioned.fill(
            child: Opacity(
              opacity: 0.03, // Barely visible but creates texture
              child: Image.network(
                'https://upload.wikimedia.org/wikipedia/commons/7/76/1k_Dissolve_Noise_Texture.png',
                repeat: ImageRepeat.repeat,
                fit: BoxFit.none,
                errorBuilder: (c, e, s) => const SizedBox(),
              ),
            ),
          ),

          // ── Main Content ──────────────────────────────────────────────
          child,
        ],
      ),
    );
  }
}

class _VibeBlob extends StatelessWidget {
  final Color color;
  final double size;
  final double opacity;

  const _VibeBlob({
    required this.color,
    required this.size,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            Colors.transparent,
          ],
          stops: const [0.2, 1.0],
        ),
      ),
    );
  }
}

/// Upgraded floating particles for the auth screen
class FloatingFoodParticles extends StatelessWidget {
  const FloatingFoodParticles({super.key});

  static const _particles = [
    ('🥑', 0.1, 0.15),
    ('🌶️', 0.8, 0.1),
    ('🍜', 0.15, 0.7),
    ('🍱', 0.85, 0.6),
    ('🥗', 0.45, 0.05),
    ('🥙', 0.9, 0.3),
    ('🌮', 0.05, 0.45),
    ('🍣', 0.6, 0.85),
    ('🥩', 0.3, 0.9),
    ('🍔', 0.75, 0.75),
    ('🍕', 0.2, 0.3),
    ('🍟', 0.7, 0.4),
    ('🍩', 0.4, 0.8),
    ('🍦', 0.5, 0.2),
    ('🍿', 0.25, 0.5),
    ('🍇', 0.9, 0.95),
    ('🍓', 0.55, 0.55),
    ('🥑', 0.35, 0.25),
    ('🍍', 0.1, 0.9),
    ('🍉', 0.95, 0.1),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mousePos = ValueNotifier<Offset?>(null);

    return MouseRegion(
      onHover: (event) => mousePos.value = event.localPosition,
      onExit: (_) => mousePos.value = null,
      child: RepaintBoundary(
        child: SizedBox.expand(
          child: Stack(
            children: _particles.asMap().entries.map((e) {
              final idx = e.key;
              final (emoji, x, y) = e.value;
              final pos = Offset(x * size.width, y * size.height);
              return Positioned(
                left: pos.dx,
                top: pos.dy,
                child: _InteractiveParticle(
                  initialEmoji: emoji,
                  index: idx,
                  basePosition: pos,
                  mousePosition: mousePos,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _InteractiveParticle extends StatefulWidget {
  final String initialEmoji;
  final int index;
  final Offset basePosition;
  final ValueNotifier<Offset?> mousePosition;

  const _InteractiveParticle({
    required this.initialEmoji,
    required this.index,
    required this.basePosition,
    required this.mousePosition,
  });

  @override
  State<_InteractiveParticle> createState() => _InteractiveParticleState();
}

class _InteractiveParticleState extends State<_InteractiveParticle> {
  late String _currentEmoji;
  static const _foodEmojis = [
    '🥑',
    '🌶️',
    '🍜',
    '🍱',
    '🥗',
    '🥙',
    '🌮',
    '🍣',
    '🥩',
    '🍔',
    '🍕',
    '🍟',
    '🍩',
    '🍦',
    '🍿',
    '🥐',
    '🍇',
    '🍉',
    '🍓',
    '🍒',
  ];
  bool _hasShuffled = false;

  @override
  void initState() {
    super.initState();
    _currentEmoji = widget.initialEmoji;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Offset?>(
          valueListenable: widget.mousePosition,
          builder: (context, mousePos, child) {
            double distance = 1000;
            if (mousePos != null) {
              distance = (mousePos - widget.basePosition).distance;
            }

            // Proximity effect: scale up when closer than 150px
            final proximity = (1.0 - (distance / 150).clamp(0.0, 1.0));
            final scale = 1.0 + (proximity * 0.8);
            final rotation = proximity * 0.2;

            // Shuffle emoji once when mouse gets very close
            if (proximity > 0.8 && !_hasShuffled) {
              _hasShuffled = true;
              _currentEmoji = (List.of(_foodEmojis)..shuffle()).first;
              HapticFeedback.selectionClick();
            } else if (proximity < 0.2) {
              _hasShuffled = false;
            }

            return AnimatedScale(
              scale: scale,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              child: AnimatedRotation(
                turns: rotation,
                duration: const Duration(milliseconds: 150),
                child: Text(
                  _currentEmoji,
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            );
          },
        )
        .animate(
          onPlay: (c) => c.repeat(reverse: true),
          delay: Duration(milliseconds: widget.index * 250),
        )
        .fadeIn(duration: 800.ms)
        .moveY(
          begin: 0,
          end: -30,
          duration: 4.seconds,
          curve: Curves.easeInOutSine,
        );
  }
}
