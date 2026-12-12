import 'package:endurain/core/utils/gpx_formatting.dart';

/// A single neutral GPS sample to serialize into a GPX `<trkpt>`.
///
/// Every GPX source (GPS recordings, health-platform workouts) maps its own
/// point type into this shape so [buildGpxDocument] emits an identical document
/// structure regardless of origin.
class GpxTrackPoint {
  const GpxTrackPoint({
    required this.latitude,
    required this.longitude,
    required this.time,
    this.elevationMeters,
    this.heartRate,
    this.cadence,
    this.powerWatts,
  });

  final double latitude;
  final double longitude;
  final DateTime time;
  final double? elevationMeters;
  final int? heartRate;

  /// Cadence as the file holds it: for a run, the rate of one leg.
  final int? cadence;
  final int? powerWatts;
}

/// Geographic bounding box for a GPX `<bounds>` element.
class GpxBounds {
  const GpxBounds({
    required this.minLatitude,
    required this.minLongitude,
    required this.maxLatitude,
    required this.maxLongitude,
  });

  /// Computes the bounding box enclosing [points], or `null` when [points] is
  /// empty.
  static GpxBounds? fromPoints(Iterable<GpxTrackPoint> points) {
    final iterator = points.iterator;
    if (!iterator.moveNext()) {
      return null;
    }
    var minLatitude = iterator.current.latitude;
    var minLongitude = iterator.current.longitude;
    var maxLatitude = minLatitude;
    var maxLongitude = minLongitude;
    while (iterator.moveNext()) {
      final point = iterator.current;
      if (point.latitude < minLatitude) minLatitude = point.latitude;
      if (point.longitude < minLongitude) minLongitude = point.longitude;
      if (point.latitude > maxLatitude) maxLatitude = point.latitude;
      if (point.longitude > maxLongitude) maxLongitude = point.longitude;
    }
    return GpxBounds(
      minLatitude: minLatitude,
      minLongitude: minLongitude,
      maxLatitude: maxLatitude,
      maxLongitude: maxLongitude,
    );
  }

  final double minLatitude;
  final double minLongitude;
  final double maxLatitude;
  final double maxLongitude;
}

const String _gpxtpxNamespace =
    'xmlns:gpxtpx="http://www.garmin.com/xmlschemas/'
    'TrackPointExtension/v1"';

/// Namespace for the cycling-power extension. Endurain's GPX parser matches the
/// `power` element by local name regardless of namespace URI, so any well-formed
/// binding works; this uses the recognized Garmin power-extension namespace.
const String _powerNamespace =
    'xmlns:ns3="http://www.garmin.com/xmlschemas/PowerExtension/v1"';

/// Serializes a GPX 1.1 document shared by every track source, guaranteeing an
/// identical structure and byte-for-byte formatting regardless of origin.
///
/// [name] fills the `<metadata><name>` and `<trk><name>` elements; [type] fills
/// `<trk><type>`. [metadataTime] and [bounds] are written only when non-null.
/// Each entry in [segments] becomes a `<trkseg>` (an empty list still emits an
/// empty `<trkseg>`). Per-point `<gpxtpx:hr>` / `<gpxtpx:cad>` and a nested
/// `<ns3:wrapper><ns3:power>` are emitted only when a point carries the
/// corresponding value, and their namespaces are declared only when needed.
String buildGpxDocument({
  required String name,
  required String type,
  DateTime? metadataTime,
  GpxBounds? bounds,
  required List<List<GpxTrackPoint>> segments,
}) {
  bool any(bool Function(GpxTrackPoint point) test) =>
      segments.any((segment) => segment.any(test));
  final buffer = StringBuffer();
  final writer = GpxDocumentWriter(buffer)
    ..writeHeader(
      name: name,
      type: type,
      metadataTime: metadataTime,
      bounds: bounds,
      hasHeartRate: any((point) => point.heartRate != null),
      hasCadence: any((point) => point.cadence != null),
      hasPower: any((point) => point.powerWatts != null),
    );
  for (final segment in segments) {
    writer.beginSegment();
    segment.forEach(writer.writePoint);
    writer.endSegment();
  }
  writer.writeFooter();
  return buffer.toString();
}

/// Writes the document [buildGpxDocument] builds piece by piece to a
/// [StringSink], so a long track can be streamed to a file instead of being
/// held in memory as one string.
///
/// Call [writeHeader], then [beginSegment], [writePoint] and [endSegment] for
/// each segment, then [writeFooter]. The header declares the extension
/// namespaces, so whether any point carries a heart rate, cadence or power
/// must be known before the first point is written.
class GpxDocumentWriter {
  GpxDocumentWriter(this._sink);

  final StringSink _sink;

  void writeHeader({
    required String name,
    required String type,
    DateTime? metadataTime,
    GpxBounds? bounds,
    required bool hasHeartRate,
    required bool hasCadence,
    required bool hasPower,
  }) {
    final escapedName = gpxEscapeXml(name);
    _sink
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..write('<gpx version="1.1" creator="Endurain mobile app" ')
      ..write('xmlns="http://www.topografix.com/GPX/1/1"');
    if (hasHeartRate || hasCadence) {
      _sink.write(' $_gpxtpxNamespace');
    }
    if (hasPower) {
      _sink.write(' $_powerNamespace');
    }

    _sink
      ..writeln('>')
      ..writeln('  <metadata>')
      ..writeln('    <name>$escapedName</name>')
      ..writeln('    <link href="$gpxProjectUrl">')
      ..writeln('      <text>Endurain Project</text>')
      ..writeln('    </link>');

    if (metadataTime != null) {
      _sink.writeln('    <time>${gpxFormatTimestamp(metadataTime)}</time>');
    }

    if (bounds != null) {
      _sink.writeln(
        '    <bounds minlat="${gpxFormatCoordinate(bounds.minLatitude)}" '
        'minlon="${gpxFormatCoordinate(bounds.minLongitude)}" '
        'maxlat="${gpxFormatCoordinate(bounds.maxLatitude)}" '
        'maxlon="${gpxFormatCoordinate(bounds.maxLongitude)}" />',
      );
    }

    _sink
      ..writeln('  </metadata>')
      ..writeln('  <trk>')
      ..writeln('    <name>$escapedName</name>')
      ..writeln('    <type>${gpxEscapeXml(type)}</type>');
  }

  void beginSegment() => _sink.writeln('    <trkseg>');

  void endSegment() => _sink.writeln('    </trkseg>');

  void writeFooter() {
    _sink
      ..writeln('  </trk>')
      ..writeln('</gpx>');
  }

  void writePoint(GpxTrackPoint point) {
    _sink.writeln(
      '      <trkpt lat="${gpxFormatCoordinate(point.latitude)}" '
      'lon="${gpxFormatCoordinate(point.longitude)}">',
    );

    final elevation = point.elevationMeters;
    if (elevation != null) {
      _sink.writeln('        <ele>${gpxFormatElevation(elevation)}</ele>');
    }

    _sink.writeln('        <time>${gpxFormatTimestamp(point.time)}</time>');

    final heartRate = point.heartRate;
    final cadence = point.cadence;
    final power = point.powerWatts;
    if (heartRate != null || cadence != null || power != null) {
      _sink
        ..writeln('        <extensions>')
        ..writeln('          <gpxtpx:TrackPointExtension>');
      if (heartRate != null) {
        _sink.writeln('            <gpxtpx:hr>$heartRate</gpxtpx:hr>');
      }
      if (cadence != null) {
        _sink.writeln('            <gpxtpx:cad>$cadence</gpxtpx:cad>');
      }
      if (power != null) {
        _sink
          ..writeln('            <ns3:wrapper>')
          ..writeln('              <ns3:power>$power</ns3:power>')
          ..writeln('            </ns3:wrapper>');
      }
      _sink
        ..writeln('          </gpxtpx:TrackPointExtension>')
        ..writeln('        </extensions>');
    }

    _sink.writeln('      </trkpt>');
  }
}
