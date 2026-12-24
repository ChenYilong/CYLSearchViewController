// The example's look (docs/instructions/example-demos.md, "Liquid Glass first", iOS CYLDemoAppearance): Liquid Glass
// for the tab bar and every tag list unless the style button chose the flat style, and the backdrop behind every page:
// two colors from the top left to the bottom right with two waves.

import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The key the choice is kept under, as on iOS.
const String cylDemoFlatStyleKey = 'CYLDemoFlatStyle';

/// The example's own channel to the host's preferences (Android `MainActivity`, iOS `AppDelegate`); without a host the choice lives as long
/// as the app.
const MethodChannel cylDemoAppearanceChannel = MethodChannel('cyl_demo/appearance');

/// Whether the flat style is chosen; the one switch of the example's look.
final ValueNotifier<bool> cylDemoFlatStyle = ValueNotifier<bool>(false);

/// The `backgroundStyle` of the example's tag lists.
String get cylDemoTagListStyle => cylDemoFlatStyle.value ? 'flat' : 'liquidGlass';

/// The `CYLTabBarControllerStyleType` of the tab bar.
String get cylDemoTabBarStyle => cylDemoFlatStyle.value ? 'flatDesign' : 'liquidGlass';

/// Reads the kept choice.
Future<void> cylLoadDemoLook({Duration limit = const Duration(seconds: 2)}) async {
  try {
    // With a time limit: `main` waits for this before the first frame, and a host that never answers must not stop it.
    // An answer that comes later is still applied, unless a style was chosen in the meantime.
    final choices = _cylDemoStyleChoices;
    final answer = cylDemoAppearanceChannel.invokeMethod<bool>('get', cylDemoFlatStyleKey);
    var late = false;
    final flat = await answer.timeout(limit, onTimeout: () {
      late = true;
      debugPrint('CYLDemoAppearance: no answer within $limit; going on with Liquid Glass');
      return false;
    });
    cylDemoFlatStyle.value = flat ?? false;
    if (late) {
      unawaited(answer.then((value) {
        if (choices == _cylDemoStyleChoices) cylDemoFlatStyle.value = value ?? false;
      }, onError: (Object error) => debugPrint('CYLDemoAppearance: $error')));
    }
  } on MissingPluginException {
    // No host channel (a test, or a platform without it): Liquid Glass.
  }
}

/// How often a style was chosen, so that a late answer of the host does not undo a choice.
int _cylDemoStyleChoices = 0;

/// Applies and keeps the choice.
Future<void> cylSetDemoFlatStyle(bool flat) async {
  _cylDemoStyleChoices++;
  cylDemoFlatStyle.value = flat;
  try {
    await cylDemoAppearanceChannel.invokeMethod<void>('set', <String, Object>{'key': cylDemoFlatStyleKey, 'value': flat});
  } on MissingPluginException {
    // No host channel: not kept.
  }
}

/// The backdrop's colors, top left then bottom right.
List<Color> cylDemoGradientColors(Brightness brightness) => brightness == Brightness.dark
    ? const <Color>[Color(0xFF00033F), Color(0xFF005B6B)]
    : const <Color>[Color(0xFFA6FFE8), Color(0xFFB8B8C9)];

/// One wave: a sine one view width long.
class CYLDemoWave {
  /// Creates a wave.
  const CYLDemoWave(this.baseline, this.amplitude, this.period, this.movesLeft, this.lightFill, this.darkFill);

  /// The center line, as a share of the height.
  final double baseline;

  /// In logical pixels.
  final double amplitude;

  /// The time to move by one length.
  final Duration period;

  /// The direction.
  final bool movesLeft;

  /// The fill in light mode.
  final Color lightFill;

  /// The fill in dark mode.
  final Color darkFill;

  /// The wave's height at `x`, in a view of `size`.
  double y(double x, Size size) => size.height * baseline + amplitude * math.sin(x / size.width * 2 * math.pi);

  /// How far the wave is moved at `progress` (0 to 1) of its period: from 0 to one length, left or right.
  double shift(double progress, double width) => movesLeft ? -width * progress : width * (progress - 1);
}

/// The two waves; they move in opposite directions.
const List<CYLDemoWave> cylDemoWaves = <CYLDemoWave>[
  CYLDemoWave(0.60, 22, Duration(seconds: 9), true, Color(0x59FFFFFF), Color(0x1A00FFBC)),
  CYLDemoWave(0.72, 28, Duration(seconds: 14), false, Color(0x2900FFBC), Color(0x1200FFBC)),
];

/// Endless motion would never let a widget test settle.
final bool _cylRunsInTest = Platform.environment.containsKey('FLUTTER_TEST');

/// The gradient and the waves behind `child`. The waves stand still with the system's reduce motion setting and in tests.
class CYLDemoBackdrop extends StatefulWidget {
  /// Creates the backdrop.
  const CYLDemoBackdrop({super.key, required this.child, this.moves});

  /// The page.
  final Widget child;

  /// Overrides whether the waves may move (tests); null follows the setting.
  final bool? moves;

  @override
  State<CYLDemoBackdrop> createState() => CYLDemoBackdropState();
}

/// The backdrop's animations.
class CYLDemoBackdropState extends State<CYLDemoBackdrop> with TickerProviderStateMixin {
  late final List<AnimationController> _controllers = <AnimationController>[
    for (final wave in cylDemoWaves) AnimationController(vsync: this, duration: wave.period),
  ];

  /// Whether the waves are moving.
  bool get isMoving => _controllers.every((controller) => controller.isAnimating);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(CYLDemoBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  void _update() {
    final moves = widget.moves ?? (!_cylRunsInTest && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false));
    for (final controller in _controllers) {
      if (!moves) {
        controller.stop();
        controller.value = 0;
      } else if (!controller.isAnimating) {
        controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: cylDemoGradientColors(brightness)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          for (var i = 0; i < cylDemoWaves.length; i++)
            IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(painter: _CYLDemoWavePainter(cylDemoWaves[i], _controllers[i], brightness)),
              ),
            ),
          widget.child,
        ],
      ),
    );
  }
}

class _CYLDemoWavePainter extends CustomPainter {
  _CYLDemoWavePainter(this.wave, this.progress, this.brightness) : super(repaint: progress);

  final CYLDemoWave wave;
  final Animation<double> progress;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final shift = wave.shift(progress.value, size.width);
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x < size.width; x += 4) {
      path.lineTo(x, wave.y(x - shift, size));
    }
    path
      ..lineTo(size.width, wave.y(size.width - shift, size))
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = brightness == Brightness.dark ? wave.darkFill : wave.lightFill);
  }

  @override
  bool shouldRepaint(_CYLDemoWavePainter oldDelegate) => oldDelegate.brightness != brightness || oldDelegate.wave != wave;
}
