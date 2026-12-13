import 'dart:async';

import 'package:bond/core/services/realtime/realtime_ids.dart';
import 'package:bond/core/services/socket.dart';
import 'package:bond/core/utils/api_config.dart';
import 'package:injectable/injectable.dart';

/// Starts and stops the single [SocketService] with the authenticated session.
///
/// Connecting is never awaited by login, so a slow socket cannot block auth.
@lazySingleton
class RealtimeSession {
  RealtimeSession(this._socket);

  final SocketService _socket;
  final _sessions = StreamController<String?>.broadcast();

  String? _token;
  String? _sessionId;
  bool _attached = false;

  String? get sessionId => _sessionId;

  Stream<String?> get sessions => _sessions.stream;

  void attach() {
    if (_attached) {
      _sync();
      return;
    }
    _attached = true;
    ApiConfig.changes.addListener(_sync);
    _sync();
  }

  void onResume() {
    if (!_attached || _sessionId == null) return;
    unawaited(_socket.reconnect());
  }

  void dispose() {
    if (_attached) {
      ApiConfig.changes.removeListener(_sync);
      _attached = false;
    }
    _token = null;
    _sessionId = null;
    _socket.stop();
  }

  void _sync() {
    final token = ApiConfig.userToken?.trim();
    final signedIn =
        ApiConfig.isGuest == false && token != null && token.isNotEmpty;

    if (!signedIn) {
      _token = null;
      if (_sessionId != null) {
        _sessionId = null;
        if (!_sessions.isClosed) _sessions.add(null);
      }
      _socket.stop();
      return;
    }

    if (_token == token && _sessionId != null) return;

    _token = token;
    _sessionId = newRealtimeSessionId();
    final sessionId = _sessionId!;
    if (!_sessions.isClosed) _sessions.add(sessionId);
    unawaited(_socket.start(sessionId: sessionId));
  }
}
