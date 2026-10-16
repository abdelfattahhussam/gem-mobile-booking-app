/// Curated country entry for the phone country-code selector.
class CountryEntry {
  const CountryEntry({
    required this.isoCode,
    required this.dialCode,
    required this.nameEn,
    required this.nameAr,
  });

  /// ISO 3166-1 alpha-2 code, e.g. `EG`.
  final String isoCode;

  /// International dial code without the plus sign, e.g. `20`.
  final String dialCode;

  final String nameEn;
  final String nameAr;

  String nameFor(String localeCode) =>
      localeCode.toLowerCase().startsWith('ar') ? nameAr : nameEn;
}

/// Small curated country list used by [PhoneField].
///
/// Egypt is the default. The list covers the museum's primary audiences
/// without pulling in a heavy country-picker dependency.
abstract final class CountryData {
  static const CountryEntry egypt = CountryEntry(
    isoCode: 'EG',
    dialCode: '20',
    nameEn: 'Egypt',
    nameAr: 'مصر',
  );

  static const List<CountryEntry> all = [
    egypt,
    CountryEntry(
      isoCode: 'SA',
      dialCode: '966',
      nameEn: 'Saudi Arabia',
      nameAr: 'المملكة العربية السعودية',
    ),
    CountryEntry(
      isoCode: 'AE',
      dialCode: '971',
      nameEn: 'United Arab Emirates',
      nameAr: 'الإمارات العربية المتحدة',
    ),
    CountryEntry(
      isoCode: 'KW',
      dialCode: '965',
      nameEn: 'Kuwait',
      nameAr: 'الكويت',
    ),
    CountryEntry(
      isoCode: 'QA',
      dialCode: '974',
      nameEn: 'Qatar',
      nameAr: 'قطر',
    ),
    CountryEntry(
      isoCode: 'BH',
      dialCode: '973',
      nameEn: 'Bahrain',
      nameAr: 'البحرين',
    ),
    CountryEntry(
      isoCode: 'OM',
      dialCode: '968',
      nameEn: 'Oman',
      nameAr: 'عُمان',
    ),
    CountryEntry(
      isoCode: 'JO',
      dialCode: '962',
      nameEn: 'Jordan',
      nameAr: 'الأردن',
    ),
    CountryEntry(
      isoCode: 'LB',
      dialCode: '961',
      nameEn: 'Lebanon',
      nameAr: 'لبنان',
    ),
    CountryEntry(
      isoCode: 'IQ',
      dialCode: '964',
      nameEn: 'Iraq',
      nameAr: 'العراق',
    ),
    CountryEntry(
      isoCode: 'SY',
      dialCode: '963',
      nameEn: 'Syria',
      nameAr: 'سوريا',
    ),
    CountryEntry(
      isoCode: 'PS',
      dialCode: '970',
      nameEn: 'Palestine',
      nameAr: 'فلسطين',
    ),
    CountryEntry(
      isoCode: 'YE',
      dialCode: '967',
      nameEn: 'Yemen',
      nameAr: 'اليمن',
    ),
    CountryEntry(
      isoCode: 'MA',
      dialCode: '212',
      nameEn: 'Morocco',
      nameAr: 'المغرب',
    ),
    CountryEntry(
      isoCode: 'DZ',
      dialCode: '213',
      nameEn: 'Algeria',
      nameAr: 'الجزائر',
    ),
    CountryEntry(
      isoCode: 'TN',
      dialCode: '216',
      nameEn: 'Tunisia',
      nameAr: 'تونس',
    ),
    CountryEntry(
      isoCode: 'LY',
      dialCode: '218',
      nameEn: 'Libya',
      nameAr: 'ليبيا',
    ),
    CountryEntry(
      isoCode: 'SD',
      dialCode: '249',
      nameEn: 'Sudan',
      nameAr: 'السودان',
    ),
    CountryEntry(
      isoCode: 'TR',
      dialCode: '90',
      nameEn: 'Turkey',
      nameAr: 'تركيا',
    ),
    CountryEntry(
      isoCode: 'US',
      dialCode: '1',
      nameEn: 'United States',
      nameAr: 'الولايات المتحدة',
    ),
    CountryEntry(
      isoCode: 'GB',
      dialCode: '44',
      nameEn: 'United Kingdom',
      nameAr: 'المملكة المتحدة',
    ),
    CountryEntry(
      isoCode: 'FR',
      dialCode: '33',
      nameEn: 'France',
      nameAr: 'فرنسا',
    ),
    CountryEntry(
      isoCode: 'DE',
      dialCode: '49',
      nameEn: 'Germany',
      nameAr: 'ألمانيا',
    ),
    CountryEntry(
      isoCode: 'IT',
      dialCode: '39',
      nameEn: 'Italy',
      nameAr: 'إيطاليا',
    ),
    CountryEntry(
      isoCode: 'ES',
      dialCode: '34',
      nameEn: 'Spain',
      nameAr: 'إسبانيا',
    ),
    CountryEntry(
      isoCode: 'NL',
      dialCode: '31',
      nameEn: 'Netherlands',
      nameAr: 'هولندا',
    ),
    CountryEntry(
      isoCode: 'CA',
      dialCode: '1',
      nameEn: 'Canada',
      nameAr: 'كندا',
    ),
    CountryEntry(
      isoCode: 'AU',
      dialCode: '61',
      nameEn: 'Australia',
      nameAr: 'أستراليا',
    ),
    CountryEntry(
      isoCode: 'IN',
      dialCode: '91',
      nameEn: 'India',
      nameAr: 'الهند',
    ),
    CountryEntry(
      isoCode: 'PK',
      dialCode: '92',
      nameEn: 'Pakistan',
      nameAr: 'باكستان',
    ),
    CountryEntry(
      isoCode: 'MY',
      dialCode: '60',
      nameEn: 'Malaysia',
      nameAr: 'ماليزيا',
    ),
    CountryEntry(
      isoCode: 'ID',
      dialCode: '62',
      nameEn: 'Indonesia',
      nameAr: 'إندونيسيا',
    ),
  ];
}
