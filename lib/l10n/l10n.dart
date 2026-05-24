import 'package:flutter/material.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

extension LocalizationsExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

class L10n {
  L10n._();

  static const List<Locale> supported = <Locale>[
    Locale('en'),
    Locale('ar'),
  ];
}
