/// The release of the Endurain server, as `GET /about` reports it.
///
/// Only `major.minor.patch` is kept: a pre-release (`v0.22.0-beta1`) counts as
/// its release, since the beta serves the release's API.
class ServerVersion {
  const ServerVersion(this.major, this.minor, this.patch);

  final int major;
  final int minor;
  final int patch;

  /// The oldest server this app works with. v0.22 changed the upload
  /// contract and computes the activity metrics the app shows.
  static const ServerVersion minimumSupported = ServerVersion(0, 22, 0);

  static final RegExp _pattern = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)');

  /// Reads [value] (`v0.21.0`, `0.22.0-beta1`), or returns `null` when it is
  /// not a version.
  static ServerVersion? tryParse(Object? value) {
    if (value is! String) return null;
    final match = _pattern.firstMatch(value.trim());
    if (match == null) return null;
    return ServerVersion(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  /// Whether this app works with a server of this version.
  bool get isSupported => _compareTo(minimumSupported) >= 0;

  int _compareTo(ServerVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    return patch.compareTo(other.patch);
  }

  @override
  bool operator ==(Object other) =>
      other is ServerVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
