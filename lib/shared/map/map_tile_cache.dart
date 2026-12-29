import 'package:flutter_map/flutter_map.dart';

/// Deletes the map tiles flutter_map cached on this device, which show the
/// areas the user looked at. The next tile drawn starts a new cache.
Future<void> deleteMapTileCache() =>
    BuiltInMapCachingProvider.getOrCreateInstance().destroy(deleteCache: true);
