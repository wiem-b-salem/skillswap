import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Date courte dans la langue de l'application, par exemple « mer. 16 déc. ».
String formatDay(BuildContext context, DateTime date) {
  final language = Localizations.localeOf(context).languageCode;
  return DateFormat('EEE d MMM', language).format(date);
}
