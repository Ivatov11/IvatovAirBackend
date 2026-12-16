import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../store.dart';
import '../widgets.dart';
import 'search_page.dart';
import 'tickets_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;

  Widget _item(int i, IconData icon, IconData active, String label) {
    final on = tab == i;
    Widget image = Icon(on ? active : icon, color: on ? Colors.white : Theme.of(context).hintColor);
    if (i == 1 && app.tickets.isNotEmpty) image = Badge(label: Text('${app.tickets.length}'), child: image);
    return Semantics(
      button: true,
      selected: on,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => tab = i);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: on ? 20 : 16, vertical: 14),
          decoration: BoxDecoration(gradient: on ? brand : null, borderRadius: BorderRadius.circular(24)),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              image,
              if (on) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 96),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => Scaffold(
          body: IndexedStack(index: tab, children: [SearchPage(), TicketsPage(), ProfilePage()]),
          bottomNavigationBar: SafeArea(
            child: Container(
              margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(32),
                boxShadow: const [BoxShadow(color: Color(0x332563EB), blurRadius: 24, offset: Offset(0, 8))],
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                _item(0, Icons.travel_explore_outlined, Icons.travel_explore, app.t('Qidirish', 'Поиск', 'Search')),
                _item(1, Icons.airplane_ticket_outlined, Icons.airplane_ticket, app.t('Chiptalarim', 'Билеты', 'Tickets')),
                _item(2, Icons.person_outline, Icons.person, app.t('Profil', 'Профиль', 'Profile')),
              ]),
            ),
          ),
        ),
      );
}
