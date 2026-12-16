import 'dart:math';
import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../widgets.dart';
import 'seat_map.dart';

class BookingPage extends StatefulWidget {
  final Flight flight;
  const BookingPage(this.flight, {super.key});
  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(text: app.name);
  final passport = TextEditingController(text: app.passport);
  bool business = false, bag = false;
  String? seat;
  late final Set<String> taken;

  Flight get f => widget.flight;
  double get total => f.price * (business ? 2.5 : 1) + (bag ? 30 : 0);

  @override
  void initState() {
    super.initState();
    final r = Random(seedOf('${f.no}${f.dep}'));
    taken = {
      for (var i = 0; i < 18; i++) '${r.nextInt(10) + 1}${'ABCDEF'[r.nextInt(6)]}',
      for (final t in app.tickets)
        if (t['no'] == f.no && t['dep'] == f.dep.toIso8601String()) t['seat'] as String,
    };
  }

  @override
  void dispose() {
    name.dispose();
    passport.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          decoration: InputDecoration(labelText: label),
          validator: (v) => (v ?? '').trim().length < 3 ? app.t('To‘ldiring', 'Заполните', 'Required') : null,
        ),
      );

  Future<void> _pay() async {
    if (!form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    if (seat == null) {
      messenger.showSnackBar(SnackBar(content: Text(app.t('O‘rindiq tanlang', 'Выберите место', 'Choose a seat'))));
      return;
    }
    final ok = await confirm(context, app.t('Demo to‘lov', 'Демо-оплата', 'Demo payment') + ': ${app.money(total)}?');
    if (!ok || !mounted) return;
    app.update(() => app.tickets.insert(0, {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'no': f.no, 'from': f.from, 'to': f.to,
          'dep': f.dep.toIso8601String(), 'arr': f.arr.toIso8601String(),
          'name': name.text.trim(), 'passport': passport.text.trim(),
          'seat': seat, 'business': business, 'bag': bag, 'price': total,
        }));
    Navigator.popUntil(context, (r) => r.isFirst);
    messenger.showSnackBar(SnackBar(content: Text(app.t('Chipta saqlandi', 'Билет сохранён', 'Ticket saved'))));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('${f.no}: ${f.from} → ${f.to}')),
        body: Form(
          key: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Panel(child: RouteLine(f.from, f.to, time(f.dep), time(f.arr), date(f.dep))),
              Wrap(spacing: 8, children: [
                for (final p in [{'name': app.name, 'passport': app.passport}, ...app.people])
                  ActionChip(
                    avatar: const Icon(Icons.person, size: 18),
                    label: Text(p['name'] as String),
                    onPressed: () {
                      name.text = p['name'] as String;
                      passport.text = p['passport'] as String;
                    },
                  ),
              ]),
              const SizedBox(height: 12),
              _field(name, app.t('Ism familiya', 'Имя и фамилия', 'Full name')),
              _field(passport, app.t('Pasport raqami', 'Номер паспорта', 'Passport number')),
              SegmentedButton<bool>(
                segments: const [ButtonSegment(value: false, label: Text('Economy')), ButtonSegment(value: true, label: Text('Business'))],
                selected: {business},
                onSelectionChanged: (v) => setState(() {
                  business = v.first;
                  seat = null;
                }),
              ),
              SwitchListTile(
                title: Text('${app.t('Bagaj', 'Багаж', 'Baggage')} 20 kg (+${app.money(30)})'),
                value: bag,
                onChanged: (v) => setState(() => bag = v),
              ),
              SeatMap(taken: taken, business: business, selected: seat, onPick: (v) => setState(() => seat = v)),
              const SizedBox(height: 20),
              FilledButton(onPressed: _pay, child: Text('${app.t('To‘lash', 'Оплатить', 'Pay')} ${app.money(total)}')),
            ]),
          ),
        ),
      );
}
