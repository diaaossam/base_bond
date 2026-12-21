import 'package:bond/core/extensions/app_localizations_extension.dart';
import 'package:bond/core/extensions/color_extensions.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../controller/floating_assistant_interaction.dart';
import '../controller/floating_assistant_motion.dart';

/// A support shortcut positioned within the main navigation body.
class FloatingAssistantWidget extends StatefulWidget {
  const FloatingAssistantWidget({
    super.key,
    required this.onTap,
    required this.keyboardVisible,
  });

  final VoidCallback onTap;
  final bool keyboardVisible;

  @override
  State<FloatingAssistantWidget> createState() =>
      _FloatingAssistantWidgetState();
}

class _FloatingAssistantWidgetState extends State<FloatingAssistantWidget>
    with TickerProviderStateMixin {
  static const _buttonSize = 48.0;
  static const _initialPosition = Offset(1, .73);

  late final _motion = FloatingAssistantMotion(
    vsync: this,
    position: _initialPosition,
  );
  late final _interaction = FloatingAssistantInteraction(
    motion: _motion,
    position: _initialPosition,
  );

  bool _routeActive = false;
  bool _reduceMotion = false;

  bool get _visible => _routeActive && !widget.keyboardVisible;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _routeActive =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncInteraction();
  }

  @override
  void didUpdateWidget(covariant FloatingAssistantWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncInteraction();
  }

  void _syncInteraction() {
    _interaction.configure(active: _visible, reduceMotion: _reduceMotion);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();

    return SafeArea(
      minimum: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(builder: _buildOverlay),
    );
  }

  Widget _buildOverlay(BuildContext context, BoxConstraints constraints) {
    if (constraints.biggest.shortestSide < _buttonSize) {
      return const SizedBox.shrink();
    }

    final travel = Size(
      constraints.maxWidth - _buttonSize,
      constraints.maxHeight - _buttonSize,
    );
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final scheme = context.colorScheme;

    return AnimatedBuilder(
      animation: _motion.changes,
      child: Icon(Icons.support_agent_rounded, color: scheme.onPrimary),
      builder: (context, icon) {
        final position = _motion.position;
        final x = isRtl ? 1 - position.dx : position.dx;
        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(_buttonSize * x.clamp(0.0, .5)),
            right: Radius.circular(_buttonSize * (1 - x).clamp(0.0, .5)),
          ),
        );

        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: x * travel.width,
              top: position.dy * travel.height,
              width: _buttonSize,
              height: _buttonSize,
              child: Semantics(
                label: context.localizations.customerSupport,
                button: true,
                child: GestureDetector(
                  dragStartBehavior: DragStartBehavior.down,
                  onPanStart: (_) => _interaction.dragStart(),
                  onPanUpdate: (details) => _interaction.dragUpdate(
                    Offset(
                      isRtl ? -details.delta.dx : details.delta.dx,
                      details.delta.dy,
                    ),
                    travel,
                  ),
                  onPanEnd: (_) => _interaction.dragEnd(),
                  onPanCancel: _interaction.dragEnd,
                  child: Transform.scale(
                    scale: _motion.scale,
                    alignment: Alignment(2 * x - 1, 0),
                    child: Material(
                      color: scheme.primary,
                      shadowColor: scheme.shadow.withValues(alpha: .35),
                      elevation: 4,
                      shape: shape,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _interaction.tap(widget.onTap),
                        child: Center(child: icon),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
