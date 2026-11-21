import 'package:flutter/material.dart';

import '../../../app/tokens.dart';

/// Big picture cards with a word under each (weather, feelings). There is no
/// wrong answer: the child picks what is true for them.
class PickGrid<T extends Enum> extends StatelessWidget {
  const PickGrid({
    super.key,
    required this.items,
    required this.word,
    required this.picture,
    required this.selected,
    required this.onPick,
    this.compact = false,
  });

  /// Smaller cards, so every card fits on a short screen without scrolling.
  final bool compact;

  final List<T> items;
  final String Function(T) word;
  final Widget Function(T, double size) picture;
  final T? selected;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: compact ? 10 : 14,
      runSpacing: compact ? 10 : 14,
      children: [
        for (final item in items)
          Semantics(
            button: true,
            selected: item == selected,
            label: word(item),
            child: Material(
              color: item == selected ? RiseColors.sunSoft : RiseColors.paper,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                key: ValueKey('pick-${item.name}'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => onPick(item),
                child: Container(
                  width: compact ? 150 : null,
                  constraints: BoxConstraints(minWidth: 150, minHeight: compact ? 92 : 128),
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: compact ? 4 : 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(width: 3, color: item == selected ? RiseColors.sun : RiseColors.line),
                  ),
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        picture(item, compact ? 44 : 60),
                        SizedBox(height: compact ? 2 : 6),
                        FittedBox(
                          // Long words ("partly cloudy") shrink a little instead of wrapping.
                          fit: compact ? BoxFit.scaleDown : BoxFit.none,
                          child: Text(
                            word(item),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: compact ? 19 : 22,
                              fontWeight: FontWeight.w700,
                              color: RiseColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
