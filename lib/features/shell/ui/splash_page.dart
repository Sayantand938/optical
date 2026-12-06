import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/core.dart';
import '../../../core/ui/ui.dart';

/// What shows while the app opens: the brand mark and name on the hero
/// gradient. It tells the router when it has been up long enough
/// ([Timings.splash]) and the router then moves on to sign-in or the app.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: Timings.splashIntro);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer != null) return;
    final reduced = reduceMotion(context);
    if (reduced) {
      _intro.value = 1;
    } else {
      unawaited(_intro.forward());
    }
    _timer = Timer(reduced ? Timings.splashReduced : Timings.splash, () {
      if (mounted) ref.read(splashDoneProvider.notifier).finish();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _intro.dispose();
    super.dispose();
  }

  /// [_intro] runs 0 to 1; this is one piece of it, eased.
  Animation<double> _part(double from, double to) => CurvedAnimation(
    parent: _intro,
    curve: Interval(from, to, curve: Curves.easeOutCubic),
  );

  @override
  Widget build(BuildContext context) {
    final oc = context.oc;
    final theme = Theme.of(context);
    final mark = _part(0, 0.6);
    final name = _part(0.3, 0.8);
    final tagline = _part(0.5, 1);

    Widget rise(Animation<double> a, double dy, Widget child) =>
        AnimatedBuilder(
          animation: a,
          child: child,
          builder: (_, child) => Opacity(
            opacity: a.value,
            child: Transform.translate(
              offset: Offset(0, (1 - a.value) * dy),
              child: child,
            ),
          ),
        );

    return Scaffold(
      body: HeroPanel(
        radius: 0,
        ringsAt: Alignment.center,
        child: SizedBox.expand(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: [
                AnimatedBuilder(
                  animation: mark,
                  child: LensMark(width: 132, color: oc.onHero),
                  builder: (_, child) => Opacity(
                    opacity: mark.value,
                    child: Transform.scale(
                      scale: 0.88 + 0.12 * mark.value,
                      child: child,
                    ),
                  ),
                ),
                rise(
                  name,
                  12,
                  Text(
                    AppConfig.name,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: oc.onHero,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.5,
                    ),
                  ),
                ),
                rise(
                  tagline,
                  8,
                  Text(
                    'Orders, payments and customers',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: oc.onHero.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
