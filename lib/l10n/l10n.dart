import 'package:flutter/material.dart';

/// Supported locales for the application
class L10n {
  static const supportedLocales = [
    Locale('en', 'US'), // English
    Locale('es', 'ES'), // Spanish
    Locale('fr', 'FR'), // French
    Locale('de', 'DE'), // German
    Locale('pt', 'BR'), // Portuguese
    Locale('ja', 'JP'), // Japanese
    Locale('ko', 'KR'), // Korean
    Locale('zh', 'CN'), // Chinese
    Locale('ar', 'SA'), // Arabic (RTL)
    Locale('hi', 'IN'), // Hindi
  ];

  /// RTL languages
  static const rtlLanguages = ['ar', 'he', 'fa', 'ur'];

  /// Check if locale is RTL
  static bool isRTL(Locale locale) {
    return rtlLanguages.contains(locale.languageCode);
  }

  /// Get language name from locale
  static String getLanguageName(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'pt':
        return 'Português';
      case 'ja':
        return '日本語';
      case 'ko':
        return '한국어';
      case 'zh':
        return '中文';
      case 'ar':
        return 'العربية';
      case 'hi':
        return 'हिन्दी';
      default:
        return locale.languageCode;
    }
  }

  /// Get flag emoji from locale
  static String getFlag(Locale locale) {
    switch (locale.countryCode) {
      case 'US':
        return '🇺🇸';
      case 'ES':
        return '🇪🇸';
      case 'FR':
        return '🇫🇷';
      case 'DE':
        return '🇩🇪';
      case 'BR':
        return '🇧🇷';
      case 'JP':
        return '🇯🇵';
      case 'KR':
        return '🇰🇷';
      case 'CN':
        return '🇨🇳';
      case 'SA':
        return '🇸🇦';
      case 'IN':
        return '🇮🇳';
      default:
        return '🌐';
    }
  }
}
