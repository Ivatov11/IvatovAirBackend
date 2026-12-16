import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../widgets.dart';
import 'booking_page.dart';

class ResultsPage extends StatefulWidget {
  final String from, to;
  final DateTime day;
  const ResultsPage(this.from, this.to, this.day, {super.key});
  @override
  State<ResultsPage> createState() => _ResultsPageState();
}

class _ResultsPageState extends State<ResultsPage> {
  bool cheapest = false;

  @override
  Widget build(BuildContext context) {
    final list = findFlights(widget.from, widget.to, widget.day);
    if (cheapest) list.sort((a, b) => a.price.compareTo(b.price));
    return Scaffold(
      appBar: AppBar(title: Text('${widget.from} → ${widget.to}, ${date(widget.day)}')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FilterChip(label: Text(app.t('Arzonlari oldin', 'Сначала дешёвые', 'Cheapest first')), selected: cheapest, onSelected: (v) => setState(() => cheapest = v)),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty) Center(child: Text(app.t('Reys yo‘q. Boshqa sanani tanlang.', 'Нет рейсов. Выберите другую дату.', 'No flights. Pick another date.'))),
        for (final f in list)
          Panel(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingPage(f))),
            child: Column(children: [
              RouteLine(f.from, f.to, time(f.dep), time(f.arr), '${f.minutes ~/ 60}h ${f.minutes % 60}m'),
              const Divider(height: 28),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Chip(avatar: const Icon(Icons.airlines, size: 18), label: Text(f.no)),
                Text(app.money(f.price), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Theme.of(context).colorScheme.primary)),
              ]),
            ]),
          ),
      ]),
    );
  }
}
