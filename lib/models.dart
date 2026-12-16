import 'dart:math';

class Airport {
  final String code, city;
  final double lat, lon, utc;
  const Airport(this.code, this.city, this.lat, this.lon, this.utc);
}

const airports = [
  Airport('TAS', 'Toshkent', 41.3, 69.3, 5),
  Airport('SKD', 'Samarqand', 39.7, 67.0, 5),
  Airport('BHK', 'Buxoro', 39.8, 64.5, 5),
  Airport('UGC', 'Urganch', 41.6, 60.6, 5),
  Airport('NMA', 'Namangan', 41.0, 71.6, 5),
  Airport('IST', 'Istanbul', 41.3, 28.7, 3),
  Airport('DXB', 'Dubay', 25.3, 55.4, 4),
  Airport('SVO', 'Moskva', 56.0, 37.4, 3),
  Airport('ICN', 'Seul', 37.5, 126.5, 9),
  Airport('DEL', 'Dehli', 28.6, 77.1, 5.5),
];

Airport airport(String code) => airports.firstWhere((a) => a.code == code);

class Flight {
  final String no, from, to;
  final DateTime dep, arr;
  final int minutes;
  final double price;
  Flight(this.no, this.from, this.to, this.dep, this.arr, this.minutes, this.price);
}

const discounts = {'DXB': 20, 'DEL': 25, 'BHK': 10, 'UGC': 15};

int seedOf(String s) => s.codeUnits.fold<int>(0, (h, c) => (h * 31 + c) & 0x3fffffff);

/// Namunaviy reyslar: bir xil yo‘nalish va sana uchun doim bir xil natija.
List<Flight> findFlights(String from, String to, DateTime day) {
  final a = airport(from), b = airport(to);
  final x = a.lat - b.lat, y = (a.lon - b.lon) * .75;
  final km = sqrt(x * x + y * y) * 111;
  final r = Random(seedOf('$from$to${day.day}.${day.month}'));
  final list = List.generate(4, (i) {
    final dep = DateTime(day.year, day.month, day.day, 6 + i * 4 + r.nextInt(3), r.nextInt(12) * 5);
    final min = 30 + km ~/ 12;
    final arr = dep.add(Duration(minutes: min + ((b.utc - a.utc) * 60).round()));
    return Flight('IA ${100 + r.nextInt(900)}', from, to, dep, arr, min,
        (25 + km * .07) * (.85 + r.nextDouble() * .4) * (1 - (discounts[to] ?? 0) / 100));
  });
  return list.where((f) => f.dep.isAfter(DateTime.now())).toList();
}
