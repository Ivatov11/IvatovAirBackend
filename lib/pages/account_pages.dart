import 'package:flutter/material.dart';
import '../store.dart';
import '../widgets.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(text: app.name);
  final phone = TextEditingController(text: app.phone);
  final email = TextEditingController(text: app.email);
  final passport = TextEditingController(text: app.passport);
  String birth = app.birth;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(app.t('Profilni tahrirlash', 'Редактировать профиль', 'Edit profile'))),
        body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            field(name, app.t('Ism familiya', 'Имя и фамилия', 'Full name'), icon: Icons.person_outline, check: (v) => v!.trim().length < 3 ? '!' : null),
            const SizedBox(height: 12),
            field(phone, app.t('Telefon', 'Телефон', 'Phone'), icon: Icons.phone, digits: 9, prefix: '+998 ', check: (v) => v!.length == 9 ? null : '9'),
            const SizedBox(height: 12),
            field(email, 'Email', icon: Icons.mail_outline, check: (v) => v!.isEmpty || v.contains('@') ? null : '@'),
            const SizedBox(height: 12),
            field(passport, app.t('Pasport', 'Паспорт', 'Passport'), icon: Icons.badge_outlined),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.cake_outlined),
              label: Text(birth.isEmpty ? app.t('Tug‘ilgan sana', 'Дата рождения', 'Date of birth') : birth),
              onPressed: () async {
                final d = await showDatePicker(context: context, initialDate: DateTime(2000), firstDate: DateTime(1920), lastDate: DateTime.now());
                if (d != null && mounted) setState(() => birth = date(d));
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                app.update(() {
                  app.name = name.text.trim();
                  app.phone = phone.text;
                  app.email = email.text.trim();
                  app.passport = passport.text.trim();
                  app.birth = birth;
                });
                Navigator.pop(context);
              },
              child: Text(app.t('Saqlash', 'Сохранить', 'Save')),
            ),
          ]),
        ),
      );
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  Widget _q(String q, String a) => Panel(padding: EdgeInsets.zero, child: ExpansionTile(shape: const Border(), title: Text(q), childrenPadding: const EdgeInsets.all(16), children: [Text(a)]));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(app.t('Yordam', 'Помощь', 'Help'))),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          _q(app.t('Chiptani qanday bekor qilaman?', 'Как отменить билет?', 'How do I cancel a ticket?'), app.t('Chiptalarim bo‘limida chiptani oching va bekor qiling.', 'Откройте билет в разделе «Билеты» и отмените.', 'Open it under Tickets and cancel.')),
          _q(app.t('Chiptalar haqiqiymi?', 'Билеты настоящие?', 'Are the tickets real?'), app.t('Yo‘q, bu demo ilova.', 'Нет, это демо-приложение.', 'No, this is a demo app.')),
          _q(app.t('Ma’lumotlar qayerda?', 'Где хранятся данные?', 'Where is my data?'), app.t('Hisob ma’lumotlari server bazasida saqlanadi. Chipta va ilova sozlamalari esa ushbu qurilmada saqlanadi.', 'Данные аккаунта хранятся в базе сервера. Билеты и настройки приложения хранятся на этом устройстве.', 'Account details are stored in the server database. Tickets and app settings are stored on this device.')),
        ]),
      );
}
