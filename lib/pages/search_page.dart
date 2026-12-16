import 'package:flutter/material.dart';
import '../models.dart';
import '../photos.dart';
import '../store.dart';
import '../widgets.dart';
import 'results_page.dart';
import 'city_picker.dart';

class SearchPage extends StatefulWidget {
  SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String from = 'TAS', to = 'IST';
  DateTime day = DateTime.now().add(const Duration(days: 1));

  double turns = 0;

  Future<void> _pick(bool isFrom) async {
    final code = await pickCity(context, isFrom ? app.t('Qayerdan', 'Откуда', 'From') : app.t('Qayerga', 'Куда', 'To'), isFrom ? from : to);
    if (code == null || !mounted) return;
    if (code == (isFrom ? to : from)) return _swap();
    setState(() => isFrom ? from = code : to = code);
  }

  void _swap() => setState(() {
        final x = from;
        from = to;
        to = x;
        turns += .5;
      });

  Widget _end(String label, String code, bool isFrom) {
    final c = Theme.of(context).colorScheme;
    return Expanded(
      child: Material(
        color: c.primaryContainer,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _pick(isFrom),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            child: Column(children: [
              Text(label, style: TextStyle(fontSize: 12, color: c.onPrimaryContainer)),
              Text(code, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: c.onPrimaryContainer)),
              Text(airport(code).city, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.onPrimaryContainer)),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: day.isBefore(now) ? now : day, firstDate: now, lastDate: now.add(const Duration(days: 330)));
    if (d != null && mounted) setState(() => day = d);
  }

  Widget _place(IconData icon, String label, String value, VoidCallback onTap) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label, style: const TextStyle(fontSize: 12)),
        subtitle: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        onTap: onTap,
      );

  Widget _destination(String code) {
    final off = discounts[code] ?? 0;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final price = findFlights(from, code, tomorrow).map((f) => f.price).reduce((a, b) => a < b ? a : b);
    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 14),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(fit: StackFit.expand, children: [
          CityPhoto(code),
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black87]))),
          if (off > 0) Positioned(top: 12, left: 12, child: Chip(backgroundColor: gold, label: Text('-$off%', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900)))),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(airport(code).city, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              if (off > 0) Text(app.money(price / (1 - off / 100)), style: const TextStyle(color: Colors.white70, decoration: TextDecoration.lineThrough, decorationColor: Colors.white70)),
              Text(app.money(price), style: const TextStyle(color: gold, fontWeight: FontWeight.w800)),
            ]),
          ),
          Material(color: Colors.transparent, child: InkWell(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResultsPage(from, code, day))))),
        ]),
      ),
    );
  }

  List<Widget> _section(String title, List<String> codes) => [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        SizedBox(height: 230, child: ListView(scrollDirection: Axis.horizontal, children: [for (final code in codes) if (code != from) _destination(code)])),
        const SizedBox(height: 22),
      ];

  @override
  Widget build(BuildContext context) => ListView(padding: EdgeInsets.zero, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 64, 24, 72),
          decoration: const BoxDecoration(gradient: brand, borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.flight_takeoff, color: gold),
              SizedBox(width: 8),
              Text('IvatovAir', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 28),
            if (app.name.isNotEmpty) Text('${app.t('Salom', 'Привет', 'Hello')}, ${app.name}', style: const TextStyle(color: Colors.white70)),
            Text(app.t('Qayerga uchamiz?', 'Куда летим?', 'Where to?'), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
          ]),
        ),
        Transform.translate(
          offset: const Offset(0, -44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Panel(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    _end(app.t('Qayerdan', 'Откуда', 'From'), from, true),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: AnimatedRotation(turns: turns, duration: const Duration(milliseconds: 300), child: IconButton.filled(icon: const Icon(Icons.swap_horiz), onPressed: _swap)),
                    ),
                    _end(app.t('Qayerga', 'Куда', 'To'), to, false),
                  ]),
                  const Divider(),
                  _place(Icons.calendar_month, app.t('Sana', 'Дата', 'Date'), date(day), _pickDate),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    icon: const Icon(Icons.search),
                    label: Text(app.t('Reyslarni qidirish', 'Найти рейсы', 'Search flights')),
                    onPressed: from == to ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => ResultsPage(from, to, day))),
                  ),
                ]),
              ),
              ..._section(app.t('Mashhur yo‘nalishlar', 'Популярные направления', 'Popular destinations'), ['IST', 'SVO', 'ICN', 'SKD']),
              ..._section(app.t('Chegirmadagi yo‘nalishlar', 'Направления со скидкой', 'Deals'), ['DXB', 'DEL', 'BHK', 'UGC']),
              const Text('Photos: Wikipedia / Wikimedia Commons', textAlign: TextAlign.center, style: TextStyle(fontSize: 11)),
            ]),
          ),
        ),
      ]);
}
