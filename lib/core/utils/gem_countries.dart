import 'country_data.dart';

/// The fixed nationality/phone lists of the GEM profile feature.
///
/// Both lists are independent by design: picking a nationality must not
/// change the phone dial code (a Saudi-national user may use a +1 number).
/// The entries reuse [CountryEntry] (ISO code, dial code, AR/EN names) from
/// the shared country data used by phone fields.

/// ISO codes available as nationality options, in the agreed order.
const List<String> gemNationalityIsoCodes = <String>[
  'EG', // مصر — Egypt
  'SA', // السعودية — Saudi Arabia
  'AE', // الإمارات — United Arab Emirates
  'KW', // الكويت — Kuwait
  'QA', // قطر — Qatar
  'JO', // الأردن — Jordan
  'SD', // السودان — Sudan
  'LY', // ليبيا — Libya
  'GB', // المملكة المتحدة — United Kingdom
  'US', // الولايات المتحدة — United States
];

/// Phone dial-code countries available in the profile phone editor, in the
/// same order as [gemNationalityIsoCodes].
final List<CountryEntry> gemPhoneCodeCountries = List<CountryEntry>.unmodifiable(
  gemNationalityIsoCodes
      .map(_findByIso)
      .whereType<CountryEntry>(),
);

/// Nationalities available in the profile, mapped from [CountryData.all].
final List<CountryEntry> gemNationalities =
    List<CountryEntry>.unmodifiable(
  gemNationalityIsoCodes.map(_findByIso).whereType<CountryEntry>(),
);

CountryEntry? _findByIso(String isoCode) {
  for (final country in CountryData.all) {
    if (country.isoCode == isoCode) return country;
  }
  return null;
}

/// Public lookup used when displaying/storing a selected nationality.
CountryEntry? countryFromIso(String isoCode) {
  return _findByIso(isoCode);
}
