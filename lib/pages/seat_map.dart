import 'package:flutter/material.dart';
import '../store.dart';
import '../widgets.dart';

class SeatMap extends StatelessWidget {
  final Set<String> taken;
  final bool business;
  final String? selected;
  final ValueChanged<String> onPick;
  const SeatMap({super.key, required this.taken, required this.business, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;

    Widget seat(int row, String letter) {
      final id = '$row$letter';
      final busy = taken.contains(id), mine = selected == id, allowed = business == (row <= 2);
      return Expanded(
        flex: 2,
        child: Semantics(
          button: true,
          selected: mine,
          enabled: allowed && !busy,
          label: id,
          child: GestureDetector(
            onTap: allowed && !busy ? () => onPick(id) : null,
            child: Opacity(
              opacity: allowed ? 1 : .35,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 42,
                margin: const EdgeInsets.all(3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: mine ? gold : busy ? c.outlineVariant : c.primaryContainer,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16), bottom: Radius.circular(8)),
                ),
                child: busy ? const Icon(Icons.person, size: 18) : Text(letter, style: TextStyle(fontWeight: FontWeight.w800, color: mine ? Colors.black : c.onPrimaryContainer)),
              ),
            ),
          ),
        ),
      );
    }

    Widget legend(Color color, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(radius: 7, backgroundColor: color),
          const SizedBox(width: 6),
          Text(text),
        ]);

    final place = selected == null
        ? app.t('O‘rindiq tanlang', 'Выберите место', 'Choose a seat')
        : '$selected: ${'AF'.contains(selected![selected!.length - 1]) ? app.t('deraza yonida', 'у окна', 'window') : 'CD'.contains(selected![selected!.length - 1]) ? app.t('yo‘lak yonida', 'у прохода', 'aisle') : app.t('o‘rtada', 'посередине', 'middle')}';

    return Column(children: [
      Text(place, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
      const SizedBox(height: 10),
      Wrap(spacing: 18, children: [
        legend(c.primaryContainer, app.t('Bo‘sh', 'Свободно', 'Free')),
        legend(gold, app.t('Tanlangan', 'Выбрано', 'Selected')),
        legend(c.outlineVariant, app.t('Band', 'Занято', 'Taken')),
      ]),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.fromLTRB(18, 36, 18, 24),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.outlineVariant, width: 3),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(140), bottom: Radius.circular(36)),
        ),
        child: Column(children: [
          Icon(Icons.flight, size: 40, color: c.primary),
          for (var row = 1; row <= 10; row++) ...[
            if (row == 1 || row == 3) Padding(padding: const EdgeInsets.all(10), child: Text(row == 1 ? 'Business' : 'Economy', style: const TextStyle(fontWeight: FontWeight.w700))),
            Row(children: [
              for (final l in row <= 2 ? ['A', 'C'] : ['A', 'B', 'C']) seat(row, l),
              Expanded(child: Center(child: Text('$row'))),
              for (final l in row <= 2 ? ['D', 'F'] : ['D', 'E', 'F']) seat(row, l),
            ]),
          ],
        ]),
      ),
    ]);
  }
}
