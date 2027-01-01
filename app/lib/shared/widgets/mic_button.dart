import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import 'app_icon.dart';

/// What the mic is doing. A chat controller owns it; the button only shows it.
enum MicState { idle, listening, thinking, speaking }

/// The mic: one authored motion per state (design decision 4A).
///
/// idle = still mic, listening = three rings spreading out, thinking = three dots fading
/// in turn, speaking = four equalizer bars. Under reduce-motion it shows a
/// static icon per state instead. It holds no state of its own beyond the
/// animation clock; [state] and [onPressed] come from the chat controller.
class MicButton extends StatefulWidget {
  const MicButton({
    super.key,
    required this.state,
    required this.onPressed,
    required this.label,
  });

  final MicState state;
  final VoidCallback onPressed;

  /// Screen-reader label; announces the current state.
  final String label;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  bool get _animated => widget.state != MicState.idle;

  void _syncClock(bool reduceMotion) {
    if (_animated && !reduceMotion) {
      if (!_clock.isAnimating) _clock.repeat();
    } else {
      _clock
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncClock(MediaQuery.disableAnimationsOf(context));
  }

  @override
  void didUpdateWidget(MicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncClock(MediaQuery.disableAnimationsOf(context));
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  Color get _fill =>
      widget.state == MicState.thinking ? AppColors.accent : AppColors.primary;

  Color get _mark =>
      widget.state == MicState.thinking ? AppColors.ink : AppColors.onPrimary;

  Widget _staticIcon(MicState state) => switch (state) {
    MicState.idle => AppIcon(AppIcons.voiceChat, color: _mark, size: 32),
    MicState.listening => Icon(Icons.graphic_eq, color: _mark, size: 32),
    MicState.thinking => Icon(Icons.more_horiz, color: _mark, size: 32),
    MicState.speaking => Icon(Icons.volume_up, color: _mark, size: 32),
  };

  Widget _face(bool reduceMotion) {
    if (reduceMotion || widget.state == MicState.idle) {
      return _staticIcon(widget.state);
    }
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) => switch (widget.state) {
        MicState.thinking => _Dots(t: _clock.value, color: _mark),
        MicState.speaking => _Bars(t: _clock.value, color: _mark),
        _ => _staticIcon(MicState.idle),
      },
    );
  }

  Widget _ring(double phase) {
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) {
        final t = Curves.easeOut.transform((_clock.value + phase) % 1);
        return Opacity(
          opacity: 1 - t,
          child: Container(
            width: AppSizes.micButton * (1 + 0.7 * t),
            height: AppSizes.micButton * (1 + 0.7 * t),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.secondary, width: 3),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // One node for screen readers: the state label plus the tap action. The
    // visual children (icons, dots, bars) are decoration and stay excluded.
    return Semantics(
      button: true,
      label: widget.label,
      onTap: widget.onPressed,
      excludeSemantics: true,
      child: SizedBox(
        width: AppSizes.micButton,
        height: AppSizes.micButton,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (widget.state == MicState.listening && !reduceMotion)
              for (final phase in const [0.0, 1 / 3, 2 / 3]) _ring(phase),
            Material(
              color: _fill,
              shape: const CircleBorder(),
              elevation: AppElevation.medium,
              shadowColor: AppColors.shadow,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onPressed,
                child: SizedBox.square(
                  dimension: AppSizes.micButton,
                  child: Center(child: _face(reduceMotion)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three dots fading in turn; no bounce.
class _Dots extends StatelessWidget {
  const _Dots({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
            child: Opacity(
              opacity: 0.25 + 0.75 * _wave((t + i / 3) % 1),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
      ],
    );
  }

  /// 0 -> 1 -> 0 over one cycle.
  static double _wave(double phase) =>
      phase < 0.5 ? phase * 2 : (1 - phase) * 2;
}

/// Four equalizer bars.
class _Bars extends StatelessWidget {
  const _Bars({required this.t, required this.color});

  final double t;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        for (var i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Container(
              width: 4,
              height:
                  8 + 20 * math.sin(math.pi * ((t * 2 + i * 0.25) % 1)).abs(),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppRadius.sm / 2),
              ),
            ),
          ),
      ],
    );
  }
}
