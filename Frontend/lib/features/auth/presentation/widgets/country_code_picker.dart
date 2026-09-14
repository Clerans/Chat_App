import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class Country {
  final String name;
  final String dialCode;
  final String flag;
  final String code;

  const Country({
    required this.name,
    required this.dialCode,
    required this.flag,
    required this.code,
  });
}

const List<Country> kSupportedCountries = [
  Country(name: 'United States', dialCode: '+1', flag: '🇺🇸', code: 'US'),
  Country(name: 'Sri Lanka', dialCode: '+94', flag: '🇱🇰', code: 'LK'),
  Country(name: 'India', dialCode: '+91', flag: '🇮🇳', code: 'IN'),
  Country(name: 'United Kingdom', dialCode: '+44', flag: '🇬🇧', code: 'GB'),
  Country(name: 'Canada', dialCode: '+1', flag: '🇨🇦', code: 'CA'),
  Country(name: 'Australia', dialCode: '+61', flag: '🇦🇺', code: 'AU'),
  Country(name: 'United Arab Emirates', dialCode: '+971', flag: '🇦🇪', code: 'AE'),
  Country(name: 'Singapore', dialCode: '+65', flag: '🇸🇬', code: 'SG'),
  Country(name: 'Germany', dialCode: '+49', flag: '🇩🇪', code: 'DE'),
  Country(name: 'France', dialCode: '+33', flag: '🇫🇷', code: 'FR'),
  Country(name: 'Japan', dialCode: '+81', flag: '🇯🇵', code: 'JP'),
  Country(name: 'Saudi Arabia', dialCode: '+966', flag: '🇸🇦', code: 'SA'),
  Country(name: 'Pakistan', dialCode: '+92', flag: '🇵🇰', code: 'PK'),
  Country(name: 'Bangladesh', dialCode: '+880', flag: '🇧🇩', code: 'BD'),
  Country(name: 'Qatar', dialCode: '+974', flag: '🇶🇦', code: 'QA'),
  Country(name: 'Malaysia', dialCode: '+60', flag: '🇲🇾', code: 'MY'),
];

class CountryCodePickerButton extends StatelessWidget {
  final Country selectedCountry;
  final ValueChanged<Country> onCountrySelected;

  const CountryCodePickerButton({
    super.key,
    required this.selectedCountry,
    required this.onCountrySelected,
  });

  void _showCountryDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.darkBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.65,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l, vertical: AppSpacing.m),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.darkBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  const Text(
                    'Select Country / Region',
                    style: TextStyle(
                      color: AppColors.darkText,
                      fontSize: AppTypography.sizeL,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  Expanded(
                    child: ListView.separated(
                      itemCount: kSupportedCountries.length,
                      separatorBuilder: (_, __) => const Divider(color: AppColors.darkBorder, height: 1),
                      itemBuilder: (context, index) {
                        final country = kSupportedCountries[index];
                        final isSelected = country.code == selectedCountry.code;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: 2),
                          leading: Text(country.flag, style: const TextStyle(fontSize: 24)),
                          title: Text(
                            country.name,
                            style: TextStyle(
                              color: isSelected ? AppColors.darkPrimary : AppColors.darkText,
                              fontWeight: isSelected ? AppTypography.bold : AppTypography.medium,
                            ),
                          ),
                          trailing: Text(
                            country.dialCode,
                            style: TextStyle(
                              color: isSelected ? AppColors.darkPrimary : AppColors.darkTextSecondary,
                              fontWeight: AppTypography.bold,
                            ),
                          ),
                          onTap: () {
                            onCountrySelected(country);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showCountryDialog(context),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
        decoration: BoxDecoration(
          color: AppColors.darkInputBackground,
          borderRadius: BorderRadius.circular(AppSpacing.radiusM),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selectedCountry.flag, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: AppSpacing.xs),
            Text(
              selectedCountry.dialCode,
              style: const TextStyle(
                color: AppColors.darkText,
                fontSize: AppTypography.sizeM,
                fontWeight: AppTypography.semiBold,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            const Icon(
              Icons.arrow_drop_down,
              color: AppColors.darkTextSecondary,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
