import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';

class FloatingAssistantMotion {
  FloatingAssistantMotion({
    required TickerProvider vsync,
    required Offset position,
  }) : _spring = AnimationController(vsync: vsync, value: 1),
       _press = AnimationController(
         vsync: vsync,
         duration: const Duration(milliseconds: 130),
       ),
       _from = position,
       _target = position;

  static const _springDescription = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 40,
  );

  final AnimationController _spring;
  final AnimationController _press;

  late final Listenable changes = Listenable.merge([_spring, _press]);

  Offset _from;
  Offset _target;

  Offset get position => Offset.lerp(_from, _target, _spring.value)!;
  double get scale => 1 - .06 * _press.value;

  void moveTo(Offset position, {required bool animate}) {
    if (animate && position == _target) return;

    _from = this.position;
    _target = position;
    if (animate && _from != _target) {
      _spring.animateWith(
        SpringSimulation(_springDescription, 0, 1, 0, snapToEnd: true),
      );
    } else {
      _spring.value = 1;
    }
  }

  void finish() {
    _spring.value = 1;
    _press.value = 0;
  }

  void press(bool pressed) {
    _press.animateTo(pressed ? 1 : 0, curve: Curves.easeOut);
  }

  void dispose() {
    _spring.dispose();
    _press.dispose();
  }
}
