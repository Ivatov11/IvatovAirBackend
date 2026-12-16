import 'package:flutter/material.dart';
import '../store.dart';
import '../widgets.dart';
import 'account_pages.dart';
import 'people_page.dart';
import 'settings_page.dart';

class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  Widget _stat(String label, String value) => Expanded(
        child: Panel(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            FittedBox(child: Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900))),
            FittedBox(child: Text(label, style: const TextStyle(fontSize: 12))),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    void open(Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    final spent = app.tickets.fold<int>(0, (s, t) => s + (t['price'] as num).round());
    final level = spent >= 3000 ? 'Platinum' : spent >= 1000 ? 'Gold' : 'Silver';
    final goal = spent >= 1000 ? 3000 : 1000;
    return ListView(padding: EdgeInsets.zero, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(24, 64, 24, 28),
        decoration: const BoxDecoration(gradient: brand, borderRadius: BorderRadius.vertical(bottom: Radius.circular(40))),
        child: Column(children: [
          CircleAvatar(radius: 44, backgroundColor: gold, child: const Icon(Icons.person, size: 42, color: Colors.white)),
          const SizedBox(height: 12),
          Text(app.email, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          Text(app.phone, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          Text('$level, $spent / $goal', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (spent / goal).clamp(0.0, 1.0), color: gold, backgroundColor: Colors.white24, minHeight: 8),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: [
            _stat(app.t('Chiptalar', 'Билеты', 'Tickets'), '${app.tickets.length}'),
            const SizedBox(width: 8),
            _stat(app.t('Sarflandi', 'Потрачено', 'Spent'), app.money(spent)),
            const SizedBox(width: 8),
            _stat(app.t('Ball', 'Баллы', 'Points'), '$spent'),
          ]),
          Panel(
            padding: EdgeInsets.zero,
            child: Column(children: [
              MenuTile(Icons.verified_user_outlined, Colors.blue, app.t('Hisob ma’lumotlari', 'Данные аккаунта', 'Account details'), subtitle: app.email),
              MenuTile(Icons.group, Colors.teal, app.t('Hamrohlar', 'Попутчики', 'Companions'), subtitle: '${app.people.length}', onTap: () => open(const PeoplePage())),
              MenuTile(Icons.settings, Colors.indigo, app.t('Sozlamalar', 'Настройки', 'Settings'), onTap: () => open(const SettingsPage())),
              MenuTile(Icons.help_outline, Colors.orange, app.t('Yordam', 'Помощь', 'Help'), onTap: () => open(const HelpPage())),
              MenuTile(Icons.logout, Colors.red, app.t('Chiqish', 'Выйти', 'Sign out'), onTap: app.signOut),
            ]),
          ),
        ]),
      ),
    ]);
  }
}
