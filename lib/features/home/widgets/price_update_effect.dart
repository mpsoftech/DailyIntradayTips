import 'package:flutter/material.dart';

class PriceUpdateEffect extends StatefulWidget {
  final double value;
  final Widget child;

  const PriceUpdateEffect({
    super.key,
    required this.value,
    required this.child,
  });

  @override
  State<PriceUpdateEffect> createState() => _PriceUpdateEffectState();
}

class _PriceUpdateEffectState extends State<PriceUpdateEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  Color _flashColor = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.reverse();
      }
    });
  }

  @override
  void didUpdateWidget(PriceUpdateEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && oldWidget.value != 0.0) {
      if (widget.value > oldWidget.value) {
        _flashColor = Colors.green.withValues(alpha: 0.3);
      } else {
        _flashColor = Colors.red.withValues(alpha: 0.3);
      }
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          children: [
            child!,
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(20), // Matches IndexCard
                    border: Border.all(
                      color:
                          _flashColor.withValues(alpha: _animation.value * 0.8),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _flashColor.withValues(
                            alpha: _animation.value * 0.5),
                        blurRadius: 10 * _animation.value,
                        spreadRadius: 2 * _animation.value,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}
