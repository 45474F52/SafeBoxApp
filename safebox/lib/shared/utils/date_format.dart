import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

String localeTag(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

String shortDate(BuildContext context, DateTime d) =>
    DateFormat.yMd(localeTag(context)).format(d.toLocal());

String mediumDate(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(localeTag(context)).format(d.toLocal());

String shortDateTime(BuildContext context, DateTime d) =>
    DateFormat.yMd(localeTag(context)).add_Hm().format(d.toLocal());

String timeOnly(BuildContext context, DateTime d) =>
    DateFormat.Hm(localeTag(context)).format(d.toLocal());
