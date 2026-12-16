import 'package:flutter/services.dart';
import 'store.dart';
import 'package:flutter/material.dart';

const gold = Color(0xFFFFB000);
const brand = LinearGradient(colors: [Color(0xFF0B1F4B), Color(0xFF2563EB), Color(0xFF38BDF8)], begin: Alignment.topLeft, end: Alignment.bottomRight);

class Panel extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  const Panel({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(20)});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, 8))]),
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
        ),
      );
}

/// Ikki nuqta orasidagi parvoz yoyi.
class RouteLine extends StatelessWidget {
  final String left, right, leftBig, rightBig, mid;
  final Color? color;
  const RouteLine(this.left, this.right, this.leftBig, this.rightBig, this.mid, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    Widget side(String big, String small, CrossAxisAlignment align) => Column(crossAxisAlignment: align, children: [
          Text(big, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: c)),
          Text(small, style: TextStyle(color: c)),
        ]);
    return Row(children: [
      side(leftBig, left, CrossAxisAlignment.start),
      Expanded(
        child: Column(children: [
          SizedBox(
            height: 36,
            width: double.infinity,
            child: CustomPaint(
              painter: _Arc(c),
              child: const Align(alignment: Alignment.topCenter, child: RotatedBox(quarterTurns: 1, child: Icon(Icons.flight, color: gold))),
            ),
          ),
          Text(mid, style: TextStyle(fontSize: 12, color: c)),
        ]),
      ),
      side(rightBig, right, CrossAxisAlignment.end),
    ]);
  }
}

class _Arc extends CustomPainter {
  final Color color;
  _Arc(this.color);

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(8, s.height - 4)
      ..quadraticBezierTo(s.width / 2, -8, s.width - 8, s.height - 4);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final m in path.computeMetrics()) {
      for (double d = 0; d < m.length; d += 9) {
        canvas.drawPath(m.extractPath(d, d + 4), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_Arc old) => old.color != color;
}

Widget field(TextEditingController c, String label, {IconData? icon, int? digits, String? prefix, bool hide = false, String? Function(String?)? check}) => TextFormField(
      controller: c,
      obscureText: hide,
      validator: check,
      keyboardType: digits == null ? null : TextInputType.number,
      inputFormatters: digits == null ? null : [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(digits)],
      decoration: InputDecoration(labelText: label, prefixText: prefix, floatingLabelBehavior: prefix == null ? null : FloatingLabelBehavior.always, prefixIcon: icon == null ? null : Icon(icon)),
    );

Future<List<String>?> askTwo(BuildContext context, String title, String a, String b, {bool pin = false}) {
  final x = TextEditingController(), y = TextEditingController();
  return showDialog<List<String>>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        field(x, a, digits: pin ? 4 : null, hide: pin),
        const SizedBox(height: 12),
        field(y, b, digits: pin ? 4 : null, hide: pin),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(app.t('Bekor', 'Отмена', 'Cancel'))),
        FilledButton(onPressed: () => Navigator.pop(c, [x.text.trim(), y.text.trim()]), child: const Text('OK')),
      ],
    ),
  );
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  const MenuTile(this.icon, this.color, this.title, {super.key, this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
        leading: CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white, size: 20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );
}
