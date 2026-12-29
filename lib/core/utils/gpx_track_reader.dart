import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/utils/gpx_document_builder.dart';

/// A track point of a GPX document and the index, from 0, of the `<trkseg>`
/// it is in.
typedef GpxSegmentPoint = ({int segment, GpxTrackPoint point});

/// Reads the track points of the GPX file at [path] a piece at a time (see
/// [readGpxTrackPoints]).
Stream<GpxSegmentPoint> readGpxFile(String path) => readGpxTrackPoints(
  File(path).openRead().transform(utf8.decoder).transform(const LineSplitter()),
);

/// Reads the track points of a GPX document written by [GpxDocumentWriter],
/// given as its [lines], in order and without holding the document in memory.
///
/// The app reads only GPX it wrote, so this follows that writer's layout of
/// one element per line rather than parsing XML in general. Throws
/// [FormatException] for a track point without a valid position or time.
Stream<GpxSegmentPoint> readGpxTrackPoints(Stream<String> lines) async* {
  var segment = -1;
  _PointFields? point;
  await for (final raw in lines) {
    final line = raw.trim();
    if (line.startsWith('<trkseg')) {
      segment++;
    } else if (line.startsWith('<trkpt')) {
      point = _PointFields(
        latitude: _attribute(line, 'lat'),
        longitude: _attribute(line, 'lon'),
      );
    } else if (point == null) {
      continue;
    } else if (line == '</trkpt>') {
      yield (segment: segment < 0 ? 0 : segment, point: point.build());
      point = null;
    } else if (_text(line, 'ele') case final value?) {
      point.elevation = _double(value);
    } else if (_text(line, 'time') case final value?) {
      point.time = DateTime.parse(value);
    } else if (_text(line, 'gpxtpx:hr') case final value?) {
      point.heartRate = int.parse(value);
    } else if (_text(line, 'gpxtpx:cad') case final value?) {
      point.cadence = int.parse(value);
    } else if (_text(line, 'ns3:power') case final value?) {
      point.power = int.parse(value);
    }
  }
}

double _attribute(String line, String name) {
  final match = RegExp('\\b$name="([^"]*)"').firstMatch(line);
  if (match == null) {
    throw FormatException('Track point without $name', line);
  }
  return _double(match.group(1)!);
}

double _double(String value) {
  final parsed = double.parse(value);
  if (!parsed.isFinite) {
    throw FormatException('Not a finite number', value);
  }
  return parsed;
}

/// The text of a `<tag>text</tag>` line, or `null` for any other line.
String? _text(String line, String tag) {
  final open = '<$tag>';
  final close = '</$tag>';
  return line.startsWith(open) && line.endsWith(close)
      ? line.substring(open.length, line.length - close.length)
      : null;
}

class _PointFields {
  _PointFields({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
  double? elevation;
  DateTime? time;
  int? heartRate;
  int? cadence;
  int? power;

  GpxTrackPoint build() {
    final time = this.time;
    if (time == null) {
      throw const FormatException('Track point without a time');
    }
    return GpxTrackPoint(
      latitude: latitude,
      longitude: longitude,
      time: time,
      elevationMeters: elevation,
      heartRate: heartRate,
      cadence: cadence,
      powerWatts: power,
    );
  }
}
