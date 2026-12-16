import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';
import '../widgets.dart';

Widget _banner(Map<String, dynamic> t) => Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(gradient: brand),
      child: RouteLine(airport(t['from']).city, airport(t['to']).city, t['from'], t['to'], t['no'], color: Colors.white),
    );

class TicketsPage extends StatelessWidget {
  TicketsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(app.t('Chiptalarim', 'Мои билеты', 'My tickets'))),
        body: app.tickets.isEmpty
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.airplane_ticket_outlined, size: 96, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 12),
                  Text(app.t('Chipta yo‘q. Reys qidiring.', 'Билетов нет. Найдите рейс.', 'No tickets. Search a flight.')),
                ]),
              )
            : ListView(padding: const EdgeInsets.all(20), children: [
                for (final t in app.tickets)
                  Panel(
                    padding: EdgeInsets.zero,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketPage(t))),
                    child: Column(children: [
                      _banner(t),
                      ListTile(
                        leading: const Icon(Icons.event),
                        title: Text('${date(DateTime.parse(t['dep']))}, ${time(DateTime.parse(t['dep']))}'),
                        trailing: Chip(label: Text(t['seat'])),
                      ),
                    ]),
                  ),
              ]),
      );
}

class TicketPage extends StatelessWidget {
  final Map<String, dynamic> t;
  const TicketPage(this.t, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dep = DateTime.parse(t['dep']), arr = DateTime.parse(t['arr']);
    final info = <String, String>{
      app.t('Yo‘lovchi', 'Пассажир', 'Passenger'): t['name'],
      app.t('Pasport', 'Паспорт', 'Passport'): t['passport'],
      app.t('Uchish', 'Вылет', 'Departure'): '${date(dep)} ${time(dep)}',
      app.t('Qo‘nish', 'Прилёт', 'Arrival'): '${date(arr)} ${time(arr)}',
      app.t('O‘rindiq', 'Место', 'Seat'): t['seat'],
      app.t('Klass', 'Класс', 'Class'): t['business'] ? 'Business' : 'Economy',
      app.t('Bagaj', 'Багаж', 'Baggage'): t['bag'] ? '20 kg' : '—',
      app.t('Narx', 'Цена', 'Price'): app.money(t['price']),
    };
    final notch = CircleAvatar(radius: 14, backgroundColor: theme.scaffoldBackgroundColor);
    return Scaffold(
      appBar: AppBar(title: Text(app.t('Bortga chiqish taloni (demo)', 'Посадочный талон (демо)', 'Boarding pass (demo)'))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Panel(
          padding: EdgeInsets.zero,
          child: Column(children: [
            _banner(t),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(spacing: 16, runSpacing: 18, children: [
                for (final e in info.entries)
                  SizedBox(
                    width: 130,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.key, style: TextStyle(fontSize: 12, color: theme.hintColor)),
                      Text(e.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ]),
                  ),
              ]),
            ),
            Row(children: [
              Transform.translate(offset: const Offset(-14, 0), child: notch),
              Expanded(child: Text('- ' * 80, maxLines: 1, softWrap: false, overflow: TextOverflow.clip)),
              Transform.translate(offset: const Offset(14, 0), child: notch),
            ]),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: 56,
                child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < 48; i++)
                    Container(width: 1.0 + (i * 7 + i ~/ 3) % 3, margin: const EdgeInsets.only(right: 2), color: theme.colorScheme.onSurface),
                ]),
              ),
            ),
          ]),
        ),
        TextButton.icon(
          icon: const Icon(Icons.delete_outline),
          label: Text(app.t('Chiptani bekor qilish', 'Отменить билет', 'Cancel ticket')),
          onPressed: () async {
            if (!await confirm(context, app.t('Bekor qilinsinmi?', 'Отменить?', 'Cancel it?'))) return;
            app.update(() => app.tickets.removeWhere((x) => x['id'] == t['id']));
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ]),
    );
  }
}
