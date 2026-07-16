import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

const _geonamesBase = 'https://download.geonames.org/export/dump';

Future<void> main() async {
  final output = File(
    '../apps/mobile_app/assets/locations/locations_seed.jsonl',
  );
  output.parent.createSync(recursive: true);

  stdout.writeln('Loading GeoNames reference data...');
  final countries = await _loadCountryNames();
  final admin1 = await _loadAdmin1Names();

  stdout.writeln('Downloading cities15000.zip...');
  final zipBytes = await _download('$_geonamesBase/cities15000.zip');
  final archive = ZipDecoder().decodeBytes(zipBytes);
  final entry = archive.files.firstWhere((file) => file.name.endsWith('.txt'));

  final rows = <Map<String, Object>>[];
  final seen = <String>{};
  final lines = utf8.decode(entry.content as List<int>).split('\n');

  for (final line in lines) {
    if (line.isEmpty) {
      continue;
    }
    final parts = line.split('\t');
    if (parts.length < 18) {
      continue;
    }

    final city = parts[1].trim();
    final countryCode = parts[8].trim();
    final admin1Code = parts[10].trim();
    final latitude = double.tryParse(parts[4]);
    final longitude = double.tryParse(parts[5]);
    final timezone = parts[17].trim();

    if (city.isEmpty ||
        countryCode.isEmpty ||
        timezone.isEmpty ||
        latitude == null ||
        longitude == null) {
      continue;
    }

    final country = countries[countryCode] ?? countryCode;
    final stateKey =
        admin1Code.isEmpty ? '' : '$countryCode.$admin1Code';
    final state = admin1[stateKey] ?? (admin1Code.isEmpty ? '—' : admin1Code);

    final locationId =
        '${country.toLowerCase()}|${state.toLowerCase()}|${city.toLowerCase()}';
    if (seen.contains(locationId)) {
      continue;
    }
    seen.add(locationId);

    rows.add({
      'locationId': locationId,
      'country': country,
      'state': state,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'timezone': timezone,
    });
  }

  rows.sort((a, b) {
    final country = a['country']!.toString().compareTo(b['country']!.toString());
    if (country != 0) {
      return country;
    }
    final state = a['state']!.toString().compareTo(b['state']!.toString());
    if (state != 0) {
      return state;
    }
    return a['city']!.toString().compareTo(b['city']!.toString());
  });

  final sink = output.openWrite(encoding: utf8);
  for (final row in rows) {
    sink.writeln(jsonEncode(row));
  }
  await sink.close();

  stdout.writeln('Wrote ${rows.length} locations to ${output.path}');
}

Future<Map<String, String>> _loadCountryNames() async {
  final raw = await _downloadText('$_geonamesBase/countryInfo.txt');
  final countries = <String, String>{};
  for (final line in raw.split('\n')) {
    if (line.isEmpty || line.startsWith('#')) {
      continue;
    }
    final parts = line.split('\t');
    if (parts.length < 5) {
      continue;
    }
    final code = parts[0].trim();
    final name = parts[4].trim();
    if (code.isNotEmpty && name.isNotEmpty) {
      countries[code] = name;
    }
  }
  return countries;
}

Future<Map<String, String>> _loadAdmin1Names() async {
  final raw = await _downloadText('$_geonamesBase/admin1CodesASCII.txt');
  final admin1 = <String, String>{};
  for (final line in raw.split('\n')) {
    if (line.isEmpty) {
      continue;
    }
    final parts = line.split('\t');
    if (parts.length < 2) {
      continue;
    }
    final code = parts[0].trim();
    final name = parts[1].trim();
    if (code.isNotEmpty && name.isNotEmpty) {
      admin1[code] = name;
    }
  }
  return admin1;
}

Future<String> _downloadText(String url) async {
  final bytes = await _download(url);
  return utf8.decode(bytes);
}

Future<List<int>> _download(String url) async {
  final client = HttpClient();
  try {
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode} for $url');
    }
    return await response.fold<List<int>>(
      <int>[],
      (previous, element) => previous..addAll(element),
    );
  } finally {
    client.close();
  }
}
