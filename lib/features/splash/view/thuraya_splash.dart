import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../core/sky_strings.dart';

/// The brand film, played exactly as it was delivered.
///
/// Nothing here rebuilds the animation: the splash is `assets/video/splash.mp4`
/// at its own length, its own timing and its own colours. The only thing this
/// file decides is where the film sits and when the app takes over.
abstract final class SplashTimeline {
  /// The film, bundled untouched.
  static const String asset = 'assets/video/splash.mp4';

  /// Its length, frame for frame: 90 frames at 30 fps.
  static const Duration duration = Duration(seconds: 3);

  /// The colour the film is matted on. It is also the colour of the first app
  /// screen, so the cut from the last frame to the app cannot flash.
  static const Color backdrop = Color(0xFF17161B);
}

/// Plays the brand film full bleed, silent, with no controls.
class ThurayaSplash extends StatefulWidget {
  const ThurayaSplash({super.key, this.onFinished});

  /// Called once the film has played through.
  final VoidCallback? onFinished;

  @override
  State<ThurayaSplash> createState() => _ThurayaSplashState();
}

class _ThurayaSplashState extends State<ThurayaSplash> {
  VideoPlayerController? _player;
  Timer? _watchdog;
  bool _motionChecked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final VideoPlayerController player = VideoPlayerController.asset(
      SplashTimeline.asset,
    );
    _player = player;
    try {
      await player.initialize();
      await player.setVolume(0);
      await player.setLooping(false);
      player.addListener(_onTick);
      if (!mounted) {
        return;
      }
      setState(() {});
      // Autoplay can be refused (a browser without a user gesture, say); the
      // film then never ends, so the splash is not allowed to outstay it.
      _watchdog = Timer(
        SplashTimeline.duration + const Duration(milliseconds: 800),
        _finish,
      );
      await player.play();
    } on Object {
      // No player on this platform: hand over instead of holding the app.
      _finish();
    }
  }

  void _onTick() {
    final VideoPlayerController? player = _player;
    if (player == null || !player.value.isInitialized) {
      return;
    }
    if (player.value.isCompleted) {
      _finish();
    }
  }

  void _finish() {
    if (_finished) {
      return;
    }
    _finished = true;
    _watchdog?.cancel();
    widget.onFinished?.call();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_motionChecked) {
      return;
    }
    _motionChecked = true;
    // With "remove animations" turned on, go straight to the app.
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    }
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _player?.removeListener(_onTick);
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VideoPlayerController? player = _player;
    final bool ready = player != null && player.value.isInitialized;
    return Semantics(
      label: SkyStrings.brandName,
      child: ColoredBox(
        color: SplashTimeline.backdrop,
        child: SizedBox.expand(
          child: ready
              ? FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: player.value.size.width,
                    height: player.value.size.height,
                    child: VideoPlayer(player),
                  ),
                )
              : const SizedBox.expand(),
        ),
      ),
    );
  }
}
