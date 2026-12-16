import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final app = Store();

class Store extends ChangeNotifier {
  late SharedPreferences _prefs;
  String lang = 'uz', currency = 'UZS', name = '', passport = '';
  String phone = '', pin = '', email = '', birth = '', token = '';
  bool logged = false, askPin = false;
  List<Map<String, dynamic>> people = [];
  ThemeMode mode = ThemeMode.system;
  List<Map<String, dynamic>> tickets = [];

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs.getString('data');
    if (raw == null) return;
    final d = jsonDecode(raw) as Map<String, dynamic>;
    lang = d['lang'];
    currency = d['currency'];
    name = d['name'];
    passport = d['passport'];
    mode = ThemeMode.values[d['mode']];
    tickets = List<Map<String, dynamic>>.from(d['tickets']);
    phone = d['phone'] ?? '';
    pin = d['pin'] ?? '';
    email = d['email'] ?? '';
    birth = d['birth'] ?? '';
    askPin = d['askPin'] ?? false;
    token = d['token'] ?? '';
    logged = token.isNotEmpty;
    people = List<Map<String, dynamic>>.from(d['people'] ?? []);
  }

  void update(VoidCallback change) {
    change();
    _prefs.setString('data', jsonEncode({
      'lang': lang, 'currency': currency, 'name': name,
      'passport': passport, 'mode': mode.index, 'tickets': tickets,
      'phone': phone, 'pin': pin, 'email': email, 'birth': birth, 'token': token,
      'askPin': askPin, 'logged': logged, 'people': people,
    }));
    notifyListeners();
  }

  void wipe() => update(() {
        tickets.clear();
        people.clear();
        name = passport = phone = pin = email = birth = token = '';
        logged = askPin = false;
      });

  void signOut() => update(() { logged = false; token = ''; });

  String t(String uz, String ru, String en) => lang == 'ru' ? ru : lang == 'en' ? en : uz;

  // Demo kurs: 1 USD = 12 500 so‘m
  String money(num usd) {
    if (currency == 'USD') return '\$${usd.round()}';
    final s = (usd.round() * 12500).toString();
    return '${s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ')} so‘m';
  }
}

String _two(int n) => n.toString().padLeft(2, '0');
String date(DateTime d) => '${_two(d.day)}.${_two(d.month)}.${d.year}';
String time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

Future<bool> confirm(BuildContext context, String title) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(title: Text(title), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(app.t('Yo‘q', 'Нет', 'No'))),
        FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(app.t('Ha', 'Да', 'Yes'))),
      ]),
    ) ?? false;
