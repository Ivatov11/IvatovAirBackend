
import 'package:flutter/material.dart';
import '../api.dart';
import '../store.dart';
import '../widgets.dart';
import 'home_page.dart';

class Root extends StatelessWidget {
  const Root({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: app,
      builder: (_, __) => app.logged ? const HomePage() : const AuthPage());
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final phone = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool register = true;
  bool busy = false;
  bool hidePassword = true;

  @override
  void dispose() {
    phone.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final result = register
          ? await AuthApi.register(
              phone: '+998${phone.text.trim()}',
              email: email.text.trim().toLowerCase(),
              password: password.text,
            )
          : await AuthApi.login(
              identifier: email.text.trim().contains('@')
                  ? email.text.trim().toLowerCase()
                  : (email.text.trim().startsWith('+')
                      ? email.text.trim()
                      : '+998${email.text.trim()}'),
              password: password.text,
            );
      app.update(() {
        app.token = result['token'] as String;
        app.phone = result['user']['phone'] as String;
        app.email = result['user']['email'] as String;
        app.logged = true;
      });
    } catch (e) {
      if (mounted) {
        final message = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: brand),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(children: [
                  const Icon(Icons.flight_takeoff, color: gold, size: 64),
                  const Text('IvatovAir',
                      style: TextStyle(color: Colors.white, fontSize: 34,
                          fontWeight: FontWeight.w900)),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (final l in ['uz', 'ru', 'en'])
                      TextButton(
                        onPressed: () => app.update(() => app.lang = l),
                        child: Text(l.toUpperCase(),
                            style: TextStyle(
                                color: app.lang == l ? gold : Colors.white)),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  Panel(
                    child: Form(
                      key: form,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                        SegmentedButton<bool>(
                          segments: [
                            ButtonSegment(value: false,
                                label: Text(app.t('Kirish', 'Вход', 'Sign in'))),
                            ButtonSegment(value: true,
                                label: Text(app.t('Ro‘yxat', 'Регистрация', 'Sign up'))),
                          ],
                          selected: {register},
                          onSelectionChanged: (v) =>
                              setState(() => register = v.first),
                        ),
                        const SizedBox(height: 16),
                        if (register) ...[
                          field(phone,
                              app.t('Telefon raqam', 'Номер телефона', 'Phone number'),
                              icon: Icons.phone, digits: 9, prefix: '+998 ',
                              check: (v) => v!.length == 9
                                  ? null
                                  : app.t('9 ta raqam kiriting', 'Введите 9 цифр', 'Enter 9 digits')),
                          const SizedBox(height: 12),
                          field(email, 'Email',
                              icon: Icons.mail_outline,
                              check: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                      .hasMatch(v!.trim())
                                  ? null
                                  : app.t('Email manzilni to‘g‘ri kiriting',
                                      'Введите корректный email', 'Enter a valid email')),
                        ] else ...[
                          field(email,
                              app.t('Email yoki telefon raqam', 'Email или телефон', 'Email or phone'),
                              icon: Icons.person_outline,
                              check: (v) => v!.trim().isEmpty
                                  ? app.t('Email yoki telefonni kiriting',
                                      'Введите email или телефон', 'Enter email or phone')
                                  : null),
                          const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: password,
                          obscureText: hidePassword,
                          decoration: InputDecoration(
                            labelText: app.t('Parol', 'Пароль', 'Password'),
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => setState(() => hidePassword = !hidePassword),
                              icon: Icon(hidePassword ? Icons.visibility : Icons.visibility_off),
                            ),
                          ),
                          validator: (v) => (v ?? '').length >= 8
                              ? null
                              : app.t('Parol kamida 8 belgidan iborat bo‘lsin',
                                  'Пароль должен содержать минимум 8 символов',
                                  'Password must be at least 8 characters'),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: busy ? null : _submit,
                          child: busy
                              ? const SizedBox(height: 22, width: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2))
                              : Text(register
                                  ? app.t('Ro‘yxatdan o‘tish', 'Зарегистрироваться', 'Create account')
                                  : app.t('Kirish', 'Войти', 'Sign in')),
                        ),
                        if (!register)
                          TextButton(
                            onPressed: () => setState(() => register = true),
                            child: Text(app.t('Hisob yaratish', 'Создать аккаунт', 'Create an account')),
                          ),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
