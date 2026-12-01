import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

/// Nombre qui défile jusqu'à sa valeur : depuis [from] à l'apparition,
/// puis depuis l'ancienne valeur quand elle change.
class CountUp extends StatefulWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.from = 0,
    this.style,
    this.duration = const Duration(milliseconds: 1100),
  });

  final int value;
  final int from;
  final String Function(int) format;
  final TextStyle? style;
  final Duration duration;

  @override
  State<CountUp> createState() => _CountUpState();
}

class _CountUpState extends State<CountUp> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..forward();
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: Motion.easeOut,
  );
  late int _start = widget.from;

  @override
  void didUpdateWidget(CountUp old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _start = _current;
      _c.forward(from: 0);
    }
  }

  int get _current => (_start + (widget.value - _start) * _t.value).round();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(widget.format(widget.value), style: widget.style);
    }
    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) => Text(
        widget.format(_current),
        style: widget.style?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
