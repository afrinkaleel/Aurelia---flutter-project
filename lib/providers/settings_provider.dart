import 'package:flutter/material.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isDarkMode = false;
  String _language = 'English';
  String _currencyCode = 'LKR'; // Default based on user screenshot
  String _currencySymbol = 'Rs.';

  bool get isDarkMode => _isDarkMode;
  String get language => _language;
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;

  // Conversion rates (Base: USD)
  final Map<String, double> _rates = {
    'USD': 1.0,
    'LKR': 300.0,
    'EUR': 0.92,
    'GBP': 0.79,
    'AED': 3.67,
  };

  final Map<String, String> _symbols = {
    'USD': '\$',
    'LKR': 'Rs.',
    'EUR': '€',
    'GBP': '£',
    'AED': 'د.إ',
  };
  final Map<String, String> _languageCodes = {
    'English': 'en',
    'Spanish': 'es',
    'French': 'fr',
    'German': 'de',
  };

  Locale get locale => Locale(_languageCodes[_language] ?? 'en');
  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void setLanguage(String lang) {
    _language = lang;
    notifyListeners();
  }

  void setCurrency(String code) {
    if (_rates.containsKey(code)) {
      _currencyCode = code;
      _currencySymbol = _symbols[code] ?? '\$';
      notifyListeners();
    }
  }

  String formatPrice(double usdPrice) {
    double rate = _rates[_currencyCode] ?? 1.0;
    double convertedPrice = usdPrice * rate;
    
    // Format with commas and 2 decimal places if needed, but keeping it simple for now
    String priceStr = convertedPrice.toStringAsFixed(convertedPrice == convertedPrice.toInt() ? 0 : 2);
    
    if (_currencyCode == 'AED') {
      return '$priceStr $_currencySymbol';
    }
    return '$_currencySymbol$priceStr';
  }
}
