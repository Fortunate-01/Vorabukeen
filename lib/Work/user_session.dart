import 'package:shared_preferences/shared_preferences.dart';

class UserSession {
  static String name = '';
  static String landmark = '';
  static String state = '';
  static String country = '';
  static String countryCode = 'NG';
  static String nearbyState = '';

  static String get nearbyLocation {
    final selectedState = nearbyState.isNotEmpty ? nearbyState : state;
    if (selectedState.isNotEmpty && country.isNotEmpty) {
      return '$selectedState, $country';
    }
    return country.isNotEmpty ? country : 'Set your location';
  }

  static String get firstName =>
      name.trim().isEmpty ? '' : name.trim().split(' ').first;

  /// Shows "Landmark, State" if a landmark exists, otherwise "State, Country"
  static String get location {
    if (landmark.trim().isNotEmpty && state.isNotEmpty) {
      return '$landmark, $state';
    }
    if (state.isNotEmpty) return '$state, $country';
    return country.isNotEmpty ? country : 'Set your location';
  }

  static Future<void> save({
    required String name,
    required String landmark,
    required String state,
    required String country,
    required String countryCode,
  }) async {
    UserSession.name = name;
    UserSession.landmark = landmark;
    UserSession.state = state;
    UserSession.country = country;
    UserSession.countryCode = countryCode;
    UserSession.nearbyState = state;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', name);
    await prefs.setString('landmark', landmark);
    await prefs.setString('state', state);
    await prefs.setString('country', country);
    await prefs.setString('countryCode', countryCode);
    await prefs.setString('nearbyState', state);
  }

  static Future<void> setNearbyState(String state) async {
    nearbyState = state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('nearbyState', state);
  }

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    name = prefs.getString('name') ?? '';
    landmark = prefs.getString('landmark') ?? '';
    state = prefs.getString('state') ?? '';
    country = prefs.getString('country') ?? '';
    countryCode = prefs.getString('countryCode') ?? 'NG';
    nearbyState = prefs.getString('nearbyState') ?? state;
  }
}
