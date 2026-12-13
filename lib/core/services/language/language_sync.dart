import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/api_config.dart';
import '../../utils/app_strings.dart';
import '../api/api_language_headers.dart';
import '../api/dio_consumer.dart';
import '../api/end_points.dart';

/// Keeps the authenticated profile language aligned with the selected locale.
@lazySingleton
class LanguageSync {
  LanguageSync(this._dio, this._prefs);

  LanguageSync.idle(SharedPreferences prefs) : _dio = null, _prefs = prefs;

  final DioConsumer? _dio;
  final SharedPreferences _prefs;

  static const pendingKey = 'pending_profile_language';
  static Duration retryDelay = const Duration(seconds: 2);

  int _generation = 0;
  String? _inFlight;
  Future<void>? _pending;

  bool get _authenticated =>
      ApiConfig.isGuest != true && (ApiConfig.userToken?.isNotEmpty ?? false);

  /// Stores the pending language, then starts the request without waiting.
  Future<void> remember(String code) async {
    final lang = _code(code);
    if (!_authenticated) {
      _generation++;
      _inFlight = null;
      _pending = null;
      await _prefs.remove(pendingKey);
      return;
    }
    if (_inFlight == lang && _pending != null) return;
    final generation = ++_generation;
    await _prefs.setString(pendingKey, lang);
    _inFlight = lang;
    _pending = _send(lang, generation);
  }

  Future<void> synchronize(String code) async {
    await remember(code);
    await (_pending ?? Future<void>.value());
  }

  Future<void> retryPending() async {
    final pending = _prefs.getString(pendingKey);
    if (pending == null || !_authenticated) return;
    await synchronize(pending);
  }

  Future<void> _send(String lang, int generation) async {
    try {
      await _post(lang);
      await _clear(lang, generation);
    } catch (_) {
      if (generation != _generation) return;
      await Future<void>.delayed(retryDelay);
      if (generation != _generation) return;
      try {
        await _post(lang);
        await _clear(lang, generation);
      } catch (_) {
        // The selected language is already saved locally.
      }
    } finally {
      if (generation == _generation) {
        _inFlight = null;
        _pending = null;
      }
    }
  }

  Future<void> _clear(String lang, int generation) async {
    if (generation != _generation) return;
    if (_prefs.getString(pendingKey) == lang) {
      await _prefs.remove(pendingKey);
    }
  }

  Future<void> _post(String lang) {
    final dio = _dio;
    if (dio == null) return Future<void>.value();
    return dio
        .post(EndPoints.language)
        .body({'default_lang': lang})
        .headers(ApiLanguageHeaders.arabicOrEnglish())
        .factory((_) => true)
        .execute();
  }

  String _code(String code) => code == AppStrings.englishCode
      ? AppStrings.englishCode
      : AppStrings.arabicCode;
}
