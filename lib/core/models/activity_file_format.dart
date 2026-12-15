/// The file formats an activity is stored and uploaded in.
///
/// An activity with a GPS route is a GPX file; one without a route is a TCX
/// file.
enum ActivityFileFormat {
  /// A GPX track, for activities with a GPS route.
  gpx('.gpx', 'application/gpx+xml'),

  /// A TCX activity, for activities without a GPS route.
  tcx('.tcx', 'application/vnd.garmin.tcx+xml');

  const ActivityFileFormat(this.extension, this.mimeType);

  /// The file extension including the leading dot.
  final String extension;

  /// The MIME type the file is shared with.
  final String mimeType;

  /// The format whose [extension] ends [fileName], or null when none does.
  static ActivityFileFormat? ofFileName(String fileName) {
    for (final format in values) {
      if (fileName.endsWith(format.extension)) {
        return format;
      }
    }
    return null;
  }
}
