import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'strings_common.dart';
import 'strings_eya.dart';
import 'strings_wiem.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const supportedLocales = [Locale('fr'), Locale('en'), Locale('ar')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static final Map<String, List<String>> _table = {
    ...kStringsCommon,
    ...kStringsEya,
    ...kStringsWiem,
  };

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('fr'));
  }

  String tr(String text, [Map<String, String>? args]) {
    var result = text;
    final index = switch (locale.languageCode) {
      'en' => 0,
      'ar' => 1,
      _ => -1,
    };
    if (index >= 0) {
      final entry = _table[text];
      if (entry != null && entry.length > index && entry[index].isNotEmpty) {
        result = entry[index];
      }
    }
    args?.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['fr', 'en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension TrContext on BuildContext {
  String tr(String text, [Map<String, String>? args]) =>
      AppLocalizations.of(this).tr(text, args);
}
