import 'dart:ui';

import 'package:endurain/features/settings/repositories/locale_settings_repository.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:endurain/shared/state/saved_setting.dart';

/// App-wide selected [Locale], persisted as a BCP 47 tag.
///
/// A `null` [locale] means "follow the system locale". Owned by the composition
/// root so the root `App` can listen and rebuild the localized widget tree when the
/// user changes languages in Settings.
class LocaleController extends SafeNotifier {
  LocaleController({required this._repository});

  final LocaleSettingsRepository _repository;

  late final SavedSetting<Locale?> _locale = SavedSetting(
    initial: null,
    read: _repository.getLocale,
    write: _repository.setLocale,
    onChanged: notify,
  );

  /// The selected locale, or `null` to follow the system locale.
  Locale? get locale => _locale.value;

  /// Loads the persisted locale once at startup. On any read error the app
  /// silently follows the system locale.
  Future<void> load() async {
    await _locale.load();
    notify();
  }

  /// Selects [locale] (or `null` for the system default) and stores it
  /// ([SavedSetting.save]).
  Future<void> setLocale(Locale? locale) => _locale.save(locale);
}
