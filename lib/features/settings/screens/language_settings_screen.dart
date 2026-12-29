import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/localization/app_locales.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/settings/controllers/locale_controller.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:material_ui/material_ui.dart';

/// Native names (autonyms) for the supported languages, shown in each
/// language's own script as is conventional for a language picker. Keyed by
/// the locale's canonical BCP 47 tag ([Locale.toLanguageTag]) so script/region
/// variants (e.g. `zh-Hans` vs `zh-Hant`, `pt-PT`) are distinguished.
const Map<String, String> _languageAutonyms = {
  'en': 'English',
  'pt-PT': 'Português',
  'bg': 'Български',
  'ca': 'Català',
  'cs': 'Čeština',
  'da': 'Dansk',
  'de': 'Deutsch',
  'el': 'Ελληνικά',
  'es': 'Español',
  'et': 'Eesti',
  'fi': 'Suomi',
  'fr': 'Français',
  'gl': 'Galego',
  'hr': 'Hrvatski',
  'hu': 'Magyar',
  'it': 'Italiano',
  'lt': 'Lietuvių',
  'lv': 'Latviešu',
  'nb': 'Norsk bokmål',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'ro': 'Română',
  'sk': 'Slovenčina',
  'sl': 'Slovenščina',
  'sr': 'Српски',
  'sv': 'Svenska',
  'tr': 'Türkçe',
  'uk': 'Українська',
  'zh-Hans': '简体中文',
  'zh-Hant': '繁體中文',
};

final List<Locale> languagePickerLocales = List<Locale>.unmodifiable(
  _sortedLanguagePickerLocales(),
);

/// The picker label for [locale]: its autonym when known, otherwise its BCP 47
/// tag as a safe fallback.
String languageDisplayName(Locale locale) =>
    _languageAutonyms[locale.toLanguageTag()] ?? locale.toLanguageTag();

List<Locale> _sortedLanguagePickerLocales() {
  final locales = List<Locale>.of(appSupportedLocales);
  locales.sort(_compareLanguagePickerLocales);
  return locales;
}

int _compareLanguagePickerLocales(Locale a, Locale b) {
  final labelComparison = _languageSortKey(a).compareTo(_languageSortKey(b));
  if (labelComparison != 0) {
    return labelComparison;
  }
  return a.toLanguageTag().compareTo(b.toLanguageTag());
}

String _languageSortKey(Locale locale) {
  var key = languageDisplayName(locale).toLowerCase();
  for (final replacement in _latinSortReplacements.entries) {
    key = key.replaceAll(replacement.key, replacement.value);
  }
  return key;
}

const Map<String, String> _latinSortReplacements = {
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ă': 'a',
  'ą': 'a',
  'ç': 'c',
  'č': 'c',
  'ď': 'd',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'ě': 'e',
  'ę': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'į': 'i',
  'ľ': 'l',
  'ĺ': 'l',
  'ñ': 'n',
  'ń': 'n',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ő': 'o',
  'ř': 'r',
  'š': 's',
  'ť': 't',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ů': 'u',
  'ű': 'u',
  'ų': 'u',
  'ý': 'y',
  'ž': 'z',
};

/// Lets the user override the app language, following the device locale by
/// default. Selections are persisted as BCP 47 tags via [LocaleController].
class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key, required this.localeController});

  /// The app-lifetime locale preference this screen edits.
  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = localeController;

    return AdaptiveScaffold(
      title: l10n.language,
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final selected = controller.locale;
          return ListView(
            padding: readableContentPadding(context),
            children: [
              AdaptiveListSection(
                children: [
                  AdaptiveSelectableListTile(
                    title: l10n.languageSystemDefault,
                    selected: selected == null,
                    onTap: () => _select(context, controller, null),
                  ),
                  for (final locale in languagePickerLocales)
                    AdaptiveSelectableListTile(
                      title: languageDisplayName(locale),
                      selected:
                          selected != null &&
                          selected.toLanguageTag() == locale.toLanguageTag(),
                      onTap: () => _select(context, controller, locale),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _select(
    BuildContext context,
    LocaleController controller,
    Locale? locale,
  ) {
    // The whole app follows the choice at once, so the picker closes without
    // waiting for the save; a failure shows on the page behind it.
    final navigator = Navigator.of(context);
    unawaited(
      DialogUtils.showErrorOnFailure(
        navigator.context,
        controller.setLocale(locale),
      ),
    );
    navigator.pop();
  }
}
