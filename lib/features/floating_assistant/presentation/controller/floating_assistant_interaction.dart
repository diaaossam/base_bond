import 'dart:async';

import 'package:flutter/services.dart';

import 'floating_assistant_motion.dart';

class FloatingAssistantInteraction {
  FloatingAssistantInteraction({required this.motion, required Offset position})
    : _position = position;

  final FloatingAssistantMotion motion;
  Offset _position;
  bool _active = false;
  bool _reduceMotion = false;
  bool _dragging = false;

  bool get _animate => _active && !_reduceMotion;

  void configure({required bool active, required bool reduceMotion}) {
    if (_active == active && _reduceMotion == reduceMotion) return;

    _active = active;
    _reduceMotion = reduceMotion;
    if (!_active) {
      _dragging = false;
      motion.moveTo(_position, animate: false);
    }
    if (!_animate) motion.finish();
  }

  void tap(VoidCallback onTap) {
    if (!_active || _dragging) return;

    unawaited(HapticFeedback.selectionClick());
    onTap();
  }

  void dragStart() {
    if (!_active) return;

    _dragging = true;
    motion.moveTo(motion.position, animate: false);
    if (_animate) motion.press(true);
    unawaited(HapticFeedback.lightImpact());
  }

  void dragUpdate(Offset delta, Size travel) {
    if (!_dragging) return;

    final position = motion.position;
    final x = travel.width == 0
        ? position.dx
        : (position.dx + delta.dx / travel.width).clamp(0.0, 1.0);
    final y = travel.height == 0
        ? position.dy
        : (position.dy + delta.dy / travel.height).clamp(0.0, 1.0);
    motion.moveTo(Offset(x, y), animate: false);
  }

  void dragEnd() {
    if (!_dragging) return;

    _dragging = false;
    final position = motion.position;
    _position = Offset(position.dx < .5 ? 0 : 1, position.dy);
    if (_animate) motion.press(false);
    motion.moveTo(_position, animate: _animate);
  }
}
