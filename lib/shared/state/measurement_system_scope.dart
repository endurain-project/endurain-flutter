import 'package:endurain/core/models/measurement_system.dart';
import 'package:flutter/widgets.dart';

/// The unit preference [MeasurementSystemScope] provides: resolves the unit
/// system for a device locale and notifies when the preference changes.
abstract interface class MeasurementSystemSource implements Listenable {
  MeasurementSystem resolve(Locale? locale);
}

/// Provides the unit preference to the widget tree.
///
/// An [InheritedNotifier] so that a units change rebuilds only the widgets that
/// read [of], instead of the whole app and its router.
class MeasurementSystemScope
    extends InheritedNotifier<MeasurementSystemSource> {
  const MeasurementSystemScope({
    super.key,
    required MeasurementSystemSource source,
    required super.child,
  }) : super(notifier: source);

  /// The unit system to display for [context], registering [context] as a
  /// dependant so it rebuilds when the preference changes.
  ///
  /// Falls back to the device region's default when there is no scope, so a
  /// widget rendered in isolation (previews, widget tests) still formats
  /// correctly instead of throwing.
  ///
  /// The device locale is passed rather than read from [Localizations], which
  /// resolves to a language-only locale (see [MeasurementSystemContext.deviceLocale]).
  ///
  /// Pass `listen: false` from event handlers, which need the current value
  /// but must not register a rebuild dependency.
  static MeasurementSystem of(
    BuildContext context,
    Locale deviceLocale, {
    bool listen = true,
  }) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<MeasurementSystemScope>()
        : context.getInheritedWidgetOfExactType<MeasurementSystemScope>();
    return scope?.notifier?.resolve(deviceLocale) ??
        MeasurementSystem.forLocale(deviceLocale);
  }
}

/// Reads the unit system from a [BuildContext].
extension MeasurementSystemContext on BuildContext {
  /// The device's locale, including its region subtag.
  ///
  /// Deliberately NOT `Localizations.localeOf`: that returns the app's
  /// *resolved* locale, which is language-only (`en`, `pt`, ...) because the
  /// supported-locale list carries no regions. Resolving `en-US` against it
  /// yields plain `en`, so region-based defaults would never trigger. The
  /// platform locale keeps the region the OS reported.
  Locale get deviceLocale => View.of(this).platformDispatcher.locale;

  /// The unit system to display: the user's explicit choice when set,
  /// otherwise the operating-system setting with a device-region fallback.
  ///
  /// Falls back to the device-region default when there is no
  /// [MeasurementSystemScope] ancestor, so a widget rendered in isolation
  /// (previews, widget tests) still formats correctly instead of throwing.
  MeasurementSystem get measurementSystem =>
      MeasurementSystemScope.of(this, deviceLocale);

  /// [measurementSystem] without a rebuild dependency, for event handlers.
  MeasurementSystem get currentMeasurementSystem =>
      MeasurementSystemScope.of(this, deviceLocale, listen: false);
}
