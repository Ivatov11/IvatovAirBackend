import 'package:flutter/material.dart';
import '../store.dart';
import '../widgets.dart';

const _colors = [
  [Color(0xFF2563EB), Color(0xFF38BDF8)],
  [Color(0xFF7C3AED), Color(0xFFC084FC)],
  [Color(0xFF0F766E), Color(0xFF2DD4BF)],
  [Color(0xFFEA580C), Color(0xFFFBBF24)],
];

class PeoplePage extends StatelessWidget {
  const PeoplePage({super.key});

  Future<void> _edit(BuildContext context, [Map<String, dynamic>? person]) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(context: context, isScrollControlled: true, showDragHandle: true, builder: (_) => _PersonForm(person));
    if (result == null) return;
    app.update(() {
      if (person == null) {
        app.people.add(result);
      } else {
        person.addAll(result);
      }
    });
  }

  Widget _card(BuildContext context, int i) {
    final p = app.people[i];
    final name = p['name'] as String;
    return Panel(
      padding: const EdgeInsets.all(16),
      onTap: () => _edit(context, p),
      child: Row(children: [
        Container(
          width: 56,
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(gradient: LinearGradient(colors: _colors[i % _colors.length]), borderRadius: BorderRadius.circular(20)),
          child: Text(name.characters.first.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.badge_outlined, size: 16, color: Theme.of(context).hintColor),
              const SizedBox(width: 6),
              Expanded(child: Text(p['passport'] as String, style: TextStyle(color: Theme.of(context).hintColor))),
            ]),
          ]),
        ),
        IconButton.filledTonal(
          icon: const Icon(Icons.delete_outline),
          onPressed: () async {
            if (await confirm(context, app.t('Hamroh o‘chirilsinmi?', 'Удалить попутчика?', 'Delete companion?'))) {
              app.update(() => app.people.remove(p));
            }
          },
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: Text(app.t('Hamrohlar', 'Попутчики', 'Companions'))),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.person_add),
            label: Text(app.t('Hamroh qo‘shish', 'Добавить попутчика', 'Add companion')),
            onPressed: () => _edit(context),
          ),
          body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 100), children: [
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(gradient: brand, borderRadius: BorderRadius.circular(28)),
              child: Row(children: [
                const Icon(Icons.groups_rounded, color: gold, size: 52),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${app.people.length} ${app.t('ta hamroh', 'попутчиков', 'companions')}', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                    Text(app.t('Bron qilishda bir bosishda tanlang', 'Выбирайте в одно касание при бронировании', 'Pick them in one tap when booking'), style: const TextStyle(color: Colors.white70)),
                  ]),
                ),
              ]),
            ),
            if (app.people.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(children: [
                  Icon(Icons.person_add_alt_1_outlined, size: 80, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 12),
                  Text(app.t('Birinchi hamrohingizni qo‘shing', 'Добавьте первого попутчика', 'Add your first companion')),
                ]),
              ),
            for (var i = 0; i < app.people.length; i++) _card(context, i),
          ]),
        ),
      );
}

class _PersonForm extends StatefulWidget {
  final Map<String, dynamic>? person;
  const _PersonForm(this.person);
  @override
  State<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<_PersonForm> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.person?['name']);
  late final passport = TextEditingController(text: widget.person?['passport']);

  @override
  void dispose() {
    name.dispose();
    passport.dispose();
    super.dispose();
  }

  String? _check(String? v) => v!.trim().length < 3 ? app.t('To‘ldiring', 'Заполните', 'Required') : null;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: Form(
          key: form,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(widget.person == null ? app.t('Yangi hamroh', 'Новый попутчик', 'New companion') : app.t('Tahrirlash', 'Редактировать', 'Edit'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 16),
            field(name, app.t('Ism familiya', 'Имя и фамилия', 'Full name'), icon: Icons.person_outline, check: _check),
            const SizedBox(height: 12),
            field(passport, app.t('Pasport raqami', 'Номер паспорта', 'Passport number'), icon: Icons.badge_outlined, check: _check),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                Navigator.pop(context, <String, dynamic>{'name': name.text.trim(), 'passport': passport.text.trim()});
              },
              child: Text(app.t('Saqlash', 'Сохранить', 'Save')),
            ),
          ]),
        ),
      );
}
