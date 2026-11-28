import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/trip.dart';

class LocalStorageService {
  static const fileName = 'trips_data.json';

  Future<File> get _file async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}${Platform.pathSeparator}$fileName');
  }

  Future<Map<String, dynamic>> load() async {
    final file = await _file;
    if (!await file.exists()) {
      final initial = initialData();
      await file.writeAsString(jsonEncode(initial));
      return initial;
    }

    try {
      final decoded = jsonDecode(await file.readAsString());
      return Map<String, dynamic>.from(decoded as Map);
    } on FileSystemException {
      return initialData();
    } on FormatException {
      return initialData();
    }
  }

  Future<List<Trip>> loadTrips() async {
    final data = await load();
    final trips = data['trips'] as List<dynamic>? ?? [];
    return trips
        .map((item) => Trip.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, double>> loadCachedRates() async {
    final data = await load();
    final cached = data['cached_rates'] as Map<String, dynamic>? ?? {};
    return cached.map((key, value) => MapEntry(key, (value as num).toDouble()));
  }

  Future<void> saveTrips(
    List<Trip> trips, {
    Map<String, double>? cachedRates,
  }) async {
    final previous = await load();
    final cached =
        cachedRates?.map((key, value) => MapEntry(key, value)) ??
        Map<String, double>.from(previous['cached_rates'] as Map? ?? {});

    final data = {
      'version': '1.0',
      'last_updated': DateTime.now().toUtc().toIso8601String(),
      'cached_rates': cached,
      'trips': trips.map((trip) => trip.toJson()).toList(),
    };

    final file = await _file;
    final tempFile = File('${file.path}.tmp');
    await tempFile.writeAsString(jsonEncode(data));
    if (await file.exists()) {
      await file.delete();
    }
    await tempFile.rename(file.path);
  }

  Map<String, dynamic> initialData() {
    return {
      'version': '1.0',
      'last_updated': DateTime.now().toUtc().toIso8601String(),
      'cached_rates': <String, double>{},
      'trips': <Map<String, dynamic>>[],
    };
  }
}
