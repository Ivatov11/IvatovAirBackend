import 'package:flutter/material.dart';
import '../models.dart';
import '../photos.dart';
import '../store.dart';
import '../widgets.dart';

Future<String?> pickCity(BuildContext context, String title, String current) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(heightFactor: .85, child: _CityList(title, current)),
    );

class _CityList extends StatefulWidget {
  final String title, current;
  const _CityList(this.title, this.current);
  @override
  State<_CityList> createState() => _CityListState();
}

class _CityListState extends State<_CityList> {
  String query = '';

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: app.t('Shahar yoki kod', 'Город или код', 'City or code')),
              onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
            ),
          ]),
        ),
        Expanded(
          child: ListView(padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 20), children: [
            for (final a in airports.where((a) => '${a.city} ${a.code}'.toLowerCase().contains(query)))
              Panel(
                padding: const EdgeInsets.all(10),
                onTap: () => Navigator.pop(context, a.code),
                child: Row(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(16), child: SizedBox(width: 64, height: 64, child: CityPhoto(a.code))),
                  const SizedBox(width: 14),
                  Expanded(child: Text(a.city, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                  if (a.code == widget.current) const Icon(Icons.check_circle, color: gold),
                  const SizedBox(width: 8),
                  Chip(label: Text(a.code)),
                ]),
              ),
          ]),
        ),
      ]);
}
