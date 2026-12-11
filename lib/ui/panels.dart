import 'package:dwaneeq_core/dwaneeq_core.dart';
import 'package:flutter/material.dart';

import 'format.dart';
import 'look.dart';

/// One screen: a centred title with panels under it.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
    children: [
      PageTitle(title),
      for (final child in children) Centred(child: child),
    ],
  );
}

/// Keeps content readable on a wide window.
class Centred extends StatelessWidget {
  const Centred({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: child,
    ),
  );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Semantics(
      header: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel({super.key, this.title, required this.children});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Material(
      color: context.look.panel,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// A label over an amount. The amount shrinks before it breaks.
class AmountTile extends StatelessWidget {
  const AmountTile(
    this.label,
    this.amount, {
    super.key,
    this.isColoured = false,
    this.onTap,
  });

  final String label;
  final Money amount;

  /// Green above zero and red below it.
  final bool isColoured;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Material(
      color: look.tile,
      borderRadius: BorderRadius.circular(Look.corner),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatMoney(context, amount),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: isColoured ? FontWeight.w700 : FontWeight.w500,
                    color: !isColoured || amount.isZero
                        ? null
                        : (amount.isPositive ? look.good : look.bad),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tiles side by side, [perRow] in each row and equally high.
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.tiles, this.perRow = 2});

  final List<Widget> tiles;
  final int perRow;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 10,
    children: [
      for (var start = 0; start < tiles.length; start += perRow)
        IntrinsicHeight(
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final tile in tiles.skip(start).take(perRow))
                Expanded(child: tile),
            ],
          ),
        ),
    ],
  );
}

/// A name with an amount at the end of the line.
class AmountLine extends StatelessWidget {
  const AmountLine(
    this.label,
    this.amount, {
    super.key,
    this.isStrong = false,
    this.colour,
    this.sign = '',
  });

  final String label;
  final Money amount;
  final bool isStrong;
  final Color? colour;
  final String sign;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isStrong ? 17 : 15,
      fontWeight: isStrong ? FontWeight.w700 : null,
      color: colour,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          const SizedBox(width: 12),
          Text(formatMoney(context, amount, sign: sign), style: style),
        ],
      ),
    );
  }
}

/// A button that stays filled while it is chosen.
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    super.key,
    required this.label,
    required this.isChosen,
    required this.onTap,
    this.onLongPress,
    this.fill,
    this.icon,
  });

  final String label;
  final bool isChosen;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Replaces the theme's colour when chosen.
  final Color? fill;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final chosen = fill ?? look.chosen;
    final colour = isChosen
        ? (fill == null ? look.onChosen : Colors.white)
        : look.text;
    return Semantics(
      button: true,
      selected: isChosen,
      child: Material(
        color: isChosen ? chosen : look.button,
        borderRadius: BorderRadius.circular(Look.corner),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          // The same as a long press, for a mouse.
          onSecondaryTap: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42, minWidth: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: colour),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colour,
                        fontSize: 15,
                        fontWeight: isChosen ? FontWeight.w700 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A drop-down list with its arrow in a separate box, as in the first Dwaneeq.
class OptionMenu<T> extends StatelessWidget {
  const OptionMenu({
    super.key,
    required this.items,
    required this.labelOf,
    required this.value,
    required this.onChanged,
    this.label,
  });

  final List<T> items;
  final String Function(T item) labelOf;
  final T value;

  /// Null shows the value without letting it change.
  final ValueChanged<T>? onChanged;

  /// Shown before the value.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final shown = labelOf(value);
    return PopupMenuButton<int>(
      enabled: onChanged != null,
      tooltip: label ?? shown,
      constraints: const BoxConstraints(maxHeight: 420, minWidth: 140),
      initialValue: items.indexOf(value),
      onSelected: (index) => onChanged!(items[index]),
      itemBuilder: (_) => [
        for (final (index, item) in items.indexed)
          PopupMenuItem(value: index, child: Text(labelOf(item))),
      ],
      child: Container(
        height: 44,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: look.button,
          borderRadius: BorderRadius.circular(Look.corner),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  label == null ? shown : '$label: $shown',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
            if (onChanged != null)
              Container(
                width: 34,
                height: 44,
                color: look.line,
                child: Icon(Icons.keyboard_arrow_down, color: look.text),
              ),
          ],
        ),
      ),
    );
  }
}
