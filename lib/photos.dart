import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'widgets.dart';

const _agent = {'User-Agent': 'IvatovAir/1.0 (demo app)'};
const _titles = {
  'TAS': 'Tashkent Tower', 'SKD': 'Registan', 'BHK': 'Po-i-Kalyan', 'UGC': 'Itchan Kala', 'NMA': 'Namangan',
  'IST': 'Hagia Sophia', 'DXB': 'Burj Khalifa', 'SVO': "Saint Basil's Cathedral", 'ICN': 'Gyeongbokgung', 'DEL': 'India Gate',
};

final photos = ValueNotifier<Map<String, String>>({});

/// Rasm manzillarini Wikipedia’dan oladi va telefonda saqlaydi.
Future<void> loadPhotos() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('photos');
    if (saved != null) photos.value = Map<String, String>.from(jsonDecode(saved));
    final uri = Uri.https('en.wikipedia.org', '/w/api.php', {
      'action': 'query', 'format': 'json', 'redirects': '1', 'prop': 'pageimages',
      'piprop': 'thumbnail', 'pithumbsize': '960', 'pilimit': '20', 'titles': _titles.values.join('|'),
    });
    final res = await http.get(uri, headers: _agent).timeout(const Duration(seconds: 10));
    final q = jsonDecode(res.body)['query'];
    final alias = {for (final r in q['redirects'] ?? []) r['to']: r['from']};
    final found = {for (final p in q['pages'].values) alias[p['title']] ?? p['title']: p['thumbnail']?['source']};
    photos.value = {
      for (final e in _titles.entries)
        if (found[e.value] != null) e.key: found[e.value] as String,
    };
    await prefs.setString('photos', jsonEncode(photos.value));
  } catch (e) {
    debugPrint('Rasm yuklanmadi: $e');
  }
}

class CityPhoto extends StatelessWidget {
  final String code;
  const CityPhoto(this.code, {super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Map<String, String>>(
        valueListenable: photos,
        builder: (_, map, __) {
          const empty = DecoratedBox(decoration: BoxDecoration(gradient: brand), child: Center(child: Icon(Icons.landscape, color: Colors.white54)));
          final url = map[code];
          if (url == null) return empty;
          return CachedNetworkImage(imageUrl: url, httpHeaders: _agent, fit: BoxFit.cover, placeholder: (_, __) => empty, errorWidget: (_, __, ___) => empty);
        },
      );
}
