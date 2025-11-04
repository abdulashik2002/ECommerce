import 'package:hive_flutter/hive_flutter.dart';

class CacheService {
  static const String _boxName = 'api_cache_box';
  static const String _tsSuffix = ':ts';

  final Duration ttl;
  Box<dynamic>? _box;

  CacheService({this.ttl = const Duration(minutes: 60)});

  Future<void> init() async {
    _box ??= await Hive.openBox<dynamic>(_boxName);
  }

  Future<List<dynamic>?> getList(String key) async {
    await init();
    final int? ts = _box!.get(key + _tsSuffix) as int?;
    if (ts != null) {
      final DateTime stored = DateTime.fromMillisecondsSinceEpoch(ts);
      if (DateTime.now().difference(stored) > ttl) {
        // Expired
        return null;
      }
    }
    final dynamic data = _box!.get(key);
    if (data is List<dynamic>) return data;
    return null;
  }

  Future<void> setList(String key, List<dynamic> data) async {
    await init();
    await _box!.put(key, data);
    await _box!.put(key + _tsSuffix, DateTime.now().millisecondsSinceEpoch);
  }
}


