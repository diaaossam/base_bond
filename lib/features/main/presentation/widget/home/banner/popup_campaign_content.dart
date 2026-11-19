import 'package:flutter/material.dart';

/// Emphasizes backend copy verbatim. There is no structured banner discount
/// field, so extracting a number and adding “OFF” could change the offer terms.
class PopupCampaignOffer extends StatelessWidget {
  const PopupCampaignOffer({super.key, required this.description});
  final String description;

  static final _percentage = RegExp(
    r'[0-9٠-٩۰-۹]+(?:[.,٫][0-9٠-٩۰-۹]+)?\s*[%٪]',
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final matches = _percentage.allMatches(description).toList();
    final isCompactOffer = description.length <= 64 && matches.length == 1;
    final style = TextStyle(
      fontSize: isCompactOffer ? 22 : 16,
      height: 1.5,
      color: matches.isEmpty
          ? Colors.white.withValues(alpha: 0.85)
          : scheme.onSecondary,
      fontWeight: FontWeight.w500,
    );
    final spans = <InlineSpan>[];
    var offset = 0;
    for (final match in matches) {
      spans.add(TextSpan(text: description.substring(offset, match.start)));
      spans.add(
        TextSpan(
          text: match.group(0),
          style: TextStyle(
            fontSize: isCompactOffer ? 44 : 22,
            height: 1.2,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
      offset = match.end;
    }
    spans.add(TextSpan(text: description.substring(offset)));

    return Container(
      padding: matches.isEmpty
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: matches.isEmpty
          ? null
          : BoxDecoration(
              color: scheme.secondary,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
      child: Text.rich(
        TextSpan(style: style, children: spans),
        semanticsLabel: description,
      ),
    );
  }
}

/// Uses the dialog route's animation so entrance, reverse, and disposal share
/// one lifecycle. Direct widget usage and reduced-motion mode remain static.
class PopupCampaignEntrance extends StatelessWidget {
  const PopupCampaignEntrance({
    super.key,
    required this.start,
    required this.child,
  });
  final double start;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final value = Interval(
          start,
          1,
          curve: Curves.easeOutCubic,
        ).transform(animation.value);
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}

class PopupCampaignAction extends StatefulWidget {
  const PopupCampaignAction({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;

  @override
  State<PopupCampaignAction> createState() => _PopupCampaignActionState();
}

class _PopupCampaignActionState extends State<PopupCampaignAction> {
  bool _pressed = false;
  bool _opening = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 100),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: [
              scheme.primary,
              Color.lerp(scheme.primary, Colors.black, 0.2)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onHighlightChanged: (value) => setState(() => _pressed = value),
            onTap: () {
              if (_opening) return;
              _opening = true;
              widget.onPressed();
            },
            child: Semantics(
              button: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.label,
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: scheme.onPrimary,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
