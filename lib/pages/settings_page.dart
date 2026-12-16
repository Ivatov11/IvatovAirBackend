import 'package:flutter/material.dart';
import '../store.dart';
import '../widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget _head(String s) => Padding(padding: const EdgeInsets.fromLTRB(8, 8, 8, 10), child: Text(s, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)));

  Widget _theme(BuildContext context, ThemeMode m, IconData icon, String label) {
    final on = app.mode == m;
    final c = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: () => app.update(() => app.mode = m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(gradient: on ? brand : null, color: on ? null : c.surface, borderRadius: BorderRadius.circular(22)),
          child: Column(children: [
            Icon(icon, color: on ? Colors.white : c.primary),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: on ? Colors.white : c.onSurface)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (context, _) {
          final langs = {'uz': 'O‘zbek', 'ru': 'Русский', 'en': 'English'};
          return Scaffold(
            appBar: AppBar(title: Text(app.t('Sozlamalar', 'Настройки', 'Settings'))),
            body: ListView(padding: const EdgeInsets.all(20), children: [
              _head(app.t('Ko‘rinish', 'Оформление', 'Appearance')),
              Row(children: [
                _theme(context, ThemeMode.system, Icons.brightness_auto, app.t('Avto', 'Авто', 'Auto')),
                _theme(context, ThemeMode.light, Icons.light_mode, app.t('Yorug‘', 'Светлая', 'Light')),
                _theme(context, ThemeMode.dark, Icons.dark_mode, app.t('Tungi', 'Тёмная', 'Dark')),
              ]),
              const SizedBox(height: 16),
              _head(app.t('Umumiy', 'Общие', 'General')),
              Panel(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  MenuTile(Icons.language, Colors.blue, app.t('Til', 'Язык', 'Language'), subtitle: langs[app.lang], onTap: () => showModalBottomSheet(
                        context: context,
                        builder: (c) => SafeArea(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            for (final e in langs.entries)
                              ListTile(title: Text(e.value), onTap: () {
                                app.update(() => app.lang = e.key);
                                Navigator.pop(c);
                              }),
                          ]),
                        ),
                      )),
                  MenuTile(Icons.payments, Colors.green, app.t('Valyuta', 'Валюта', 'Currency'), subtitle: app.currency, onTap: () => app.update(() => app.currency = app.currency == 'UZS' ? 'USD' : 'UZS')),
                ]),
              ),
              _head(app.t('Hisob xavfsizligi', 'Безопасность аккаунта', 'Account security')),
              Panel(
                child: Text(app.t(
                  'Hisobingiz telefon raqami va email orqali aniqlanadi. Parol serverda himoyalangan xesh ko‘rinishida saqlanadi.',
                  'Аккаунт использует номер телефона и email. Пароль хранится на сервере в виде защищённого хеша.',
                  'Your account uses your phone number and email. Your password is stored on the server as a secure hash.'
                )),
              ),
              AboutListTile(icon: const Icon(Icons.info_outline), applicationName: 'IvatovAir', applicationVersion: '1.2.0', child: Text(app.t('Ilova haqida', 'О приложении', 'About'))),
            ]),
          );
        },
      );
}
