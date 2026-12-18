import 'package:material_ui/material_ui.dart';

import 'thuraya_splash.dart';

/// Shows the animated splash over the app, then fades it away.
///
/// The app itself is built and laid out underneath from the first frame, so the
/// content is ready and the simulator is already ticking by the time the splash
/// lifts. That is what keeps the hand-off to the app seamless.
class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.child,
    this.enabled = true,
    this.fadeDuration = const Duration(milliseconds: 300),
  });

  final Widget child;

  /// When false the splash is skipped entirely, which is what the widget and
  /// golden tests use.
  final bool enabled;

  /// How long the film takes to cross-fade into the app once it ends. The app
  /// is already underneath, so nothing but the film's last frame moves.
  final Duration fadeDuration;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: widget.fadeDuration,
    value: widget.enabled ? 1 : 0,
  )..addStatusListener(_onFadeStatus);

  bool _dismissed = false;

  void _onFadeStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && mounted) {
      setState(() => _dismissed = true);
    }
  }

  void _onSplashFinished() {
    if (_dismissed) {
      return;
    }
    // The app is already underneath: the film's last frame cross-fades away
    // over [fadeDuration] and leaves the app showing. Nothing fades in.
    if (widget.fadeDuration == Duration.zero) {
      setState(() => _dismissed = true);
      return;
    }
    _fade.reverse();
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _dismissed) {
      return widget.child;
    }
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        widget.child,
        if (widget.fadeDuration == Duration.zero)
          ThurayaSplash(onFinished: _onSplashFinished)
        else
          FadeTransition(
            opacity: _fade,
            child: ThurayaSplash(onFinished: _onSplashFinished),
          ),
      ],
    );
  }
}
