import 'package:intl/intl.dart';
import 'package:lichess_mobile/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

DateFormat get _dateFormatterWithYear => DateFormat.yMMMMd();
DateFormat get _dateFormatterWithYearShort => DateFormat.yMMMd();

/// Formats the time of day of [date] in the locale's format (e.g. '3:05 PM' or '15:05'), or always
/// in 24-hour format if the user set their device to it.
String formatTimeOfDay(BuildContext context, DateTime date) => MaterialLocalizations.of(context)
    .formatTimeOfDay(
      TimeOfDay.fromDateTime(date),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

/// Formats the calendar day of [date] as the header of a list grouped by day: 'Today', 'Yesterday',
/// 'N days ago' within a week, then the date, with its year only if it's not the current one.
///
/// Unlike [relativeDate], each day gets its own label.
String formatDayHeader(AppLocalizations l10n, DateTime date) {
  final now = DateTime.now();
  final local = date.toLocal();
  // Count calendar days in UTC so that a daylight saving time change between the two dates
  // doesn't shorten a day to 23 hours.
  final days = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  return switch (days) {
    0 => l10n.today,
    1 => l10n.yesterday,
    <= 7 => l10n.mobileTimeagoNbDaysAgo(days),
    _ => (local.year == now.year ? DateFormat.MMMMd() : DateFormat.yMMMMd()).format(local),
  };
}

/// Formats a date as a relative date string from now.
String relativeDate(AppLocalizations l10n, DateTime date, {bool shortDate = true}) {
  final now = DateTime.now();
  final diff = date.difference(now);

  final yearFormatter = shortDate ? _dateFormatterWithYearShort : _dateFormatterWithYear;

  if (diff.isNegative) {
    if (diff.inDays == 0) {
      return diff.inHours == 0
          ? diff.inMinutes == 0
                ? l10n.mobileTimeagoRightNow
                : l10n.mobileTimeagoNbMinutesAgo(diff.inMinutes.abs())
          : l10n.mobileTimeagoNbHoursAgo(diff.inHours.abs());
    }
    // Past a day, count calendar days rather than 24 hour periods, so that a date matches the day
    // it falls on (e.g. 2 days ago at 22:00 is "2 days ago" at 08:00, not "Yesterday").
    final local = date.toLocal();
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
    return days == 1
        ? l10n.yesterday
        : days <= 7
        ? l10n.mobileTimeagoNbDaysAgo(days)
        : days <= 30
        ? l10n.mobileTimeagoNbWeeksAgo((days / 7).round())
        : days <= 365
        ? l10n.mobileTimeagoNbMonthsAgo((days / 30).round())
        : yearFormatter.format(date);
  }
  return diff.inDays == 0
      ? diff.inHours == 0
            ? diff.inMinutes == 0
                  ? l10n.mobileTimeagoInNbSeconds(diff.inSeconds)
                  : l10n.mobileTimeagoInNbMinutes(diff.inMinutes)
            : l10n.mobileTimeagoInNbHours(diff.inHours)
      : diff.inDays.abs() <= 7
      ? l10n.mobileTimeagoInNbDays(diff.inDays)
      : diff.inDays.abs() <= 30
      ? l10n.mobileTimeagoInNbWeeks((diff.inDays.abs() / 7).round())
      : diff.inDays.abs() <= 365
      ? l10n.mobileTimeagoInNbMonths((diff.inDays.abs() / 30).round())
      : yearFormatter.format(date);
}

/// Returns the name of a language of the app, written in that language.
String localeToLocalizedName(Locale locale) => switch (locale) {
  Locale(languageCode: 'af') => 'Afrikaans',
  Locale(languageCode: 'ar') => 'العربية',
  Locale(languageCode: 'be') => 'Беларуская',
  Locale(languageCode: 'ca') => 'Català, valencià',
  Locale(languageCode: 'cs') => 'Čeština',
  Locale(languageCode: 'da') => 'Dansk',
  Locale(languageCode: 'de') => 'Deutsch',
  Locale(languageCode: 'el') => 'Ελληνικά',
  Locale(languageCode: 'en', countryCode: 'US') => 'English (US)',
  Locale(languageCode: 'en') => 'English',
  Locale(languageCode: 'es') => 'Español',
  Locale(languageCode: 'fa') => 'فارسی',
  Locale(languageCode: 'fi') => 'Suomen kieli',
  Locale(languageCode: 'fr') => 'Français',
  Locale(languageCode: 'gl') => 'Galego',
  Locale(languageCode: 'he') => 'עִבְרִית',
  Locale(languageCode: 'hi') => 'हिन्दी, हिंदी',
  Locale(languageCode: 'hu') => 'Magyar',
  Locale(languageCode: 'id') => 'Bahasa Indonesia',
  Locale(languageCode: 'it') => 'Italiano',
  Locale(languageCode: 'ja') => '日本語',
  Locale(languageCode: 'ko') => '한국어',
  Locale(languageCode: 'lt') => 'Lietuvių kalba',
  Locale(languageCode: 'nb') => 'Norsk bokmål',
  Locale(languageCode: 'nl') => 'Nederlands',
  Locale(languageCode: 'pl') => 'Polski',
  Locale(languageCode: 'pt', countryCode: 'BR') => 'Português (BR)',
  Locale(languageCode: 'pt') => 'Português',
  Locale(languageCode: 'ro') => 'Română',
  Locale(languageCode: 'ru') => 'русский язык',
  Locale(languageCode: 'sr') => 'Српски језик',
  Locale(languageCode: 'sv') => 'Svenska',
  Locale(languageCode: 'th') => 'ไทย',
  Locale(languageCode: 'tl') => 'Tagalog',
  Locale(languageCode: 'tr') => 'Türkçe',
  Locale(languageCode: 'uk') => 'українська',
  Locale(languageCode: 'vi') => 'Tiếng Việt',
  Locale(languageCode: 'zh', countryCode: 'TW') => '繁體中文',
  Locale(languageCode: 'zh') => '简体中文',
  _ => locale.toString(),
};

/// Returns the given [locales] sorted alphabetically by their localized
/// (native) name, following Unicode ordering.
///
/// This groups locales written in the same script together, instead of the
/// default ordering by language code.
List<Locale> localesSortedByLocalizedName(Iterable<Locale> locales) =>
    [...locales]..sort((a, b) => localeToLocalizedName(a).compareTo(localeToLocalizedName(b)));
