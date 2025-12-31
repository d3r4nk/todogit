import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:to_do_app/screens/credits_screen.dart';
import '../constants/colors.dart';
import '../services/theme_provider.dart';
import '../services/display_settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final darkMode = themeProvider.isDarkMode;
    final displayProvider = Provider.of<DisplaySettingsProvider>(context);
    Locale currentLocale = context.locale;

    return Scaffold(
      appBar: AppBar(
        title: Text('settings'.tr()),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text('display'.tr(),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SwitchListTile(
            title: Text('week_start'.tr()),
            value: displayProvider.weekStartMonday,
            onChanged: (val) => displayProvider.setWeekStartMonday(val),
            activeColor: AppColors.primaryBlue,
          ),

          const SizedBox(height: 20),
          Text('other'.tr(),
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

          // Dark Mode
          SwitchListTile(
            title: Text('dark_mode'.tr()),
            value: darkMode,
            onChanged: (val) {
              themeProvider.toggleTheme(val);
            },
            activeColor: AppColors.primaryBlue,
          ),

          // Language Selector
          ListTile(
            title: Text('language'.tr()),
            subtitle: Text(
              () {
                switch (currentLocale.languageCode) {
                  case 'vi':
                    return 'vietnamese'.tr();
                  case 'en':
                    return 'english'.tr();
                  case 'zh':
                    return 'chinese'.tr();
                  case 'ja':
                    return 'japanese'.tr();
                  default:
                    return currentLocale.languageCode;
                }
              }(),
            ),
            trailing: DropdownButton<Locale>(
              value: currentLocale,
              onChanged: (Locale? locale) {
                if (locale != null) {
                  context.setLocale(locale);
                }
              },
              items: const [
                DropdownMenuItem(
                  value: Locale('en', 'US'),
                  child: Text('English'),
                ),
                DropdownMenuItem(
                  value: Locale('vi', 'VN'),
                  child: Text('Tiếng Việt'),
                ),
                DropdownMenuItem(
                  value: Locale('zh', 'CN'),
                  child: Text('中文'),
                ),
                DropdownMenuItem(
                  value: Locale('ja', 'JP'),
                  child: Text('日本語'),
                ),
              ],
            ),
          ),
          ListTile(
            title: Text('credits'.tr()),
            leading: Icon(Icons.info_outline, color: AppColors.primaryBlue),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreditsScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
