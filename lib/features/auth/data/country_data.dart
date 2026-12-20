/// A selectable country with its ISO code, English name and phone dial code.
class CountryInfo {
  const CountryInfo(this.code, this.name, this.dial);

  final String code;
  final String name;
  final String dial;

  /// Flag emoji built from the two regional-indicator letters of [code].
  String get flag => String.fromCharCodes(
        code.toUpperCase().codeUnits.map((c) => 0x1F1E6 + (c - 0x41)),
      );
}

abstract final class CountryCatalog {
  /// Countries with built-in local currency + payment rails (shown as "Recommended").
  static const List<String> recommendedCodes = [
    'BD', 'IN', 'SA', 'PH', 'SG', 'NG',
  ];

  static const List<CountryInfo> all = [
    CountryInfo('AF', 'Afghanistan', '+93'),
    CountryInfo('DZ', 'Algeria', '+213'),
    CountryInfo('AR', 'Argentina', '+54'),
    CountryInfo('AM', 'Armenia', '+374'),
    CountryInfo('AU', 'Australia', '+61'),
    CountryInfo('AZ', 'Azerbaijan', '+994'),
    CountryInfo('BH', 'Bahrain', '+973'),
    CountryInfo('BD', 'Bangladesh', '+880'),
    CountryInfo('BE', 'Belgium', '+32'),
    CountryInfo('BT', 'Bhutan', '+975'),
    CountryInfo('BR', 'Brazil', '+55'),
    CountryInfo('BN', 'Brunei', '+673'),
    CountryInfo('KH', 'Cambodia', '+855'),
    CountryInfo('CA', 'Canada', '+1'),
    CountryInfo('CN', 'China', '+86'),
    CountryInfo('EG', 'Egypt', '+20'),
    CountryInfo('ET', 'Ethiopia', '+251'),
    CountryInfo('FR', 'France', '+33'),
    CountryInfo('DE', 'Germany', '+49'),
    CountryInfo('GH', 'Ghana', '+233'),
    CountryInfo('HK', 'Hong Kong', '+852'),
    CountryInfo('IN', 'India', '+91'),
    CountryInfo('ID', 'Indonesia', '+62'),
    CountryInfo('IR', 'Iran', '+98'),
    CountryInfo('IQ', 'Iraq', '+964'),
    CountryInfo('IT', 'Italy', '+39'),
    CountryInfo('JP', 'Japan', '+81'),
    CountryInfo('JO', 'Jordan', '+962'),
    CountryInfo('KE', 'Kenya', '+254'),
    CountryInfo('KW', 'Kuwait', '+965'),
    CountryInfo('LB', 'Lebanon', '+961'),
    CountryInfo('MY', 'Malaysia', '+60'),
    CountryInfo('MV', 'Maldives', '+960'),
    CountryInfo('MX', 'Mexico', '+52'),
    CountryInfo('MA', 'Morocco', '+212'),
    CountryInfo('MM', 'Myanmar', '+95'),
    CountryInfo('NP', 'Nepal', '+977'),
    CountryInfo('NL', 'Netherlands', '+31'),
    CountryInfo('NZ', 'New Zealand', '+64'),
    CountryInfo('NG', 'Nigeria', '+234'),
    CountryInfo('OM', 'Oman', '+968'),
    CountryInfo('PK', 'Pakistan', '+92'),
    CountryInfo('PH', 'Philippines', '+63'),
    CountryInfo('QA', 'Qatar', '+974'),
    CountryInfo('RU', 'Russia', '+7'),
    CountryInfo('SA', 'Saudi Arabia', '+966'),
    CountryInfo('SG', 'Singapore', '+65'),
    CountryInfo('ZA', 'South Africa', '+27'),
    CountryInfo('KR', 'South Korea', '+82'),
    CountryInfo('ES', 'Spain', '+34'),
    CountryInfo('LK', 'Sri Lanka', '+94'),
    CountryInfo('SE', 'Sweden', '+46'),
    CountryInfo('TW', 'Taiwan', '+886'),
    CountryInfo('TZ', 'Tanzania', '+255'),
    CountryInfo('TH', 'Thailand', '+66'),
    CountryInfo('TR', 'Turkey', '+90'),
    CountryInfo('UG', 'Uganda', '+256'),
    CountryInfo('AE', 'United Arab Emirates', '+971'),
    CountryInfo('GB', 'United Kingdom', '+44'),
    CountryInfo('US', 'United States', '+1'),
    CountryInfo('VN', 'Vietnam', '+84'),
    CountryInfo('YE', 'Yemen', '+967'),
  ];

  static CountryInfo byCode(String code) =>
      all.firstWhere((c) => c.code == code, orElse: () => all.firstWhere((c) => c.code == 'BD'));
}
