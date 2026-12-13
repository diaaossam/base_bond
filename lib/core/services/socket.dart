
import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

enum SocketConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  disabled,
  failed,
}

enum SocketEventType {
  ticketMessageCreated('ticket.message.created'),
  ticketStatusChanged('ticket.status.changed');

  const SocketEventType(this.event);

  final String event;
}

class SocketEvent {
  const SocketEvent({
    required this.type,
    required this.data,
    required this.sessionId,
  });

  final SocketEventType type;
  final Map<String, dynamic> data;
  final String sessionId;
}

class RealtimeConfig {
  const RealtimeConfig({
    required this.enabled,
    this.token,
    this.url,
    this.path,
    this.expiresAt,
    this.rooms = const [],
  });

  factory RealtimeConfig.fromJson(Map<String, dynamic> json) {
    return RealtimeConfig(
      enabled: json['enabled'] == true,
      token: json['token']?.toString(),
      url: json['url']?.toString(),
      path: json['path']?.toString(),
      expiresAt: DateTime.tryParse(
        json['expires_at']?.toString() ?? '',
      ),
      rooms: (json['rooms'] as List?)
          ?.whereType<String>()
          .toList() ??
          const [],
    );
  }

  final bool enabled;
  final String? token;
  final String? url;
  final String? path;
  final DateTime? expiresAt;
  final List<String> rooms;

  static const refreshMargin = Duration(seconds: 15);

  bool get isUsable {
    final uri = Uri.tryParse(url ?? '');

    return enabled &&
        token?.trim().isNotEmpty == true &&
        uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        path?.startsWith('/') == true &&
        path?.startsWith('//') == false &&
        expiresAt != null &&
        expiresAt!.isAfter(
          DateTime.now().add(refreshMargin),
        );
  }
}

/// Implement using the existing authenticated API client.
abstract class RealtimeTokenProvider {
  Future<RealtimeConfig> fetchConfig();
}

/// Thrown by the provider when the REST token endpoint returns 401.
class RealtimeUnauthorized implements Exception {
  const RealtimeUnauthorized();
}

/// Socket.IO auth failures arrive as maps or plain error strings.
bool socketErrorIsUnauthorized(dynamic error) {
  if (error is Map && error['code']?.toString() == '401') return true;

  final message = error.toString().toLowerCase();
  return message.contains('unauthorized') ||
      message.contains('token expired') ||
      message.contains('jwt expired') ||
      RegExp(r'\b401\b').hasMatch(message);
}

@lazySingleton
class SocketService {
  SocketService(this._tokenProvider);

  final RealtimeTokenProvider _tokenProvider;

  static const defaultRetryDelays = [
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 16),
    Duration(seconds: 20),
    Duration(seconds: 30),
  ];

  /// Replaced in tests so reconnection does not wait on the production delays.
  static List<Duration> retrySchedule = defaultRetryDelays;

  final _events = StreamController<SocketEvent>.broadcast();

  final _connectionChanges =
  StreamController<SocketConnectionState>.broadcast();

  io.Socket? _socket;
  RealtimeConfig? _config;
  late final List<Duration> _retryDelays = List<Duration>.unmodifiable(
    retrySchedule,
  );

  Timer? _retryTimer;
  Timer? _expiryTimer;

  String? _sessionId;

  int _generation = 0;
  int _retryAttempts = 0;

  bool _opening = false;
  bool _disposed = false;

  SocketConnectionState _state =
      SocketConnectionState.disconnected;

  // Public API

  SocketConnectionState get state => _state;

  bool get isConnected => _socket?.connected == true;

  String? get sessionId => _sessionId;

  Stream<SocketConnectionState> get connectionChanges =>
      _connectionChanges.stream;

  Stream<SocketEvent> eventsFor(String sessionId) {
    return _events.stream.where(
          (event) =>
      event.sessionId == sessionId &&
          _sessionId == sessionId,
    );
  }

  Future<void> start({
    required String sessionId,
  }) async {
    if (_disposed || sessionId.trim().isEmpty) return;

    if (_sessionId == sessionId) return;

    stop();

    _sessionId = sessionId;

    await _open(_generation);
  }

  Future<void> reconnect() async {
    final generation = _generation;

    if (!_isCurrent(generation) || _opening) return;

    // A live socket with a still-valid token does not need a new connection.
    // A socket object that exists but is disconnected must be replaced.
    if (isConnected && _config?.isUsable == true) return;

    _retryTimer?.cancel();
    _retryTimer = null;
    _retryAttempts = 0;

    _closeSocket();

    await _open(generation);
  }

  void stop() {
    // Invalidate pending operations from the previous session.
    _generation++;

    _sessionId = null;
    _config = null;
    _opening = false;
    _retryAttempts = 0;

    _retryTimer?.cancel();
    _retryTimer = null;

    _closeSocket();

    _setState(SocketConnectionState.disconnected);
  }

  // Connection

  Future<void> _open(int generation) async {
    if (!_isCurrent(generation) ||
        _opening ||
        _socket != null) {
      return;
    }

    _opening = true;

    _setState(SocketConnectionState.connecting);

    try {
      var config = _config;

      if (config == null || !config.isUsable) {
        _config = null;

        config = await _tokenProvider.fetchConfig();

        if (!_isCurrent(generation)) return;
      }

      if (!config.enabled) {
        _config = null;
        _setState(SocketConnectionState.disabled);
        return;
      }

      if (!config.isUsable) {
        _config = null;
        _scheduleRetry(generation);
        return;
      }

      _config = config;

      _createSocket(
        config: config,
        generation: generation,
      );
    } on RealtimeUnauthorized {
      if (_isCurrent(generation)) {
        stop();
      }
    } catch (_) {
      if (!_isCurrent(generation)) return;

      _closeSocket();
      _scheduleRetry(generation);
    } finally {
      if (_isCurrent(generation)) {
        _opening = false;
      }
    }
  }

  void _createSocket({
    required RealtimeConfig config,
    required int generation,
  }) {
    final socket = io.io(
      config.url!,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setPath(config.path!)
          .setAuth({'token': config.token!})
          .enableForceNew()
          .disableAutoConnect()
          .disableReconnection()
          .setTimeout(20000)
          .build(),
    );

    _socket = socket;

    _registerListeners(socket, generation);

    _scheduleTokenRefresh(
      socket: socket,
      config: config,
      generation: generation,
    );

    socket.connect();
  }

  // Events

  void _registerListeners(
      io.Socket socket,
      int generation,
      ) {
    socket.onConnect((_) {
      if (!_isCurrentSocket(socket, generation)) return;

      _retryAttempts = 0;

      _retryTimer?.cancel();
      _retryTimer = null;

      _setState(SocketConnectionState.connected);
    });

    socket.onDisconnect((_) {
      _handleFailure(
        socket,
        generation,
      );
    });

    socket.onConnectError((error) {
      _handleFailure(
        socket,
        generation,
        refreshToken: _isUnauthorized(error),
      );
    });

    socket.onError((error) {
      if (!_isUnauthorized(error)) return;

      _handleFailure(
        socket,
        generation,
        refreshToken: true,
      );
    });

    socket.on('token.expired', (_) {
      _handleFailure(
        socket,
        generation,
        refreshToken: true,
      );
    });

    for (final type in SocketEventType.values) {
      socket.on(type.event, (data) {
        if (!_isCurrentSocket(socket, generation)) return;

        if (data is! Map ||
            data.keys.any((key) => key is! String)) {
          return;
        }

        final sessionId = _sessionId;

        if (sessionId == null) return;

        _events.add(
          SocketEvent(
            type: type,
            data: Map<String, dynamic>.unmodifiable(
              Map<String, dynamic>.from(data),
            ),
            sessionId: sessionId,
          ),
        );
      });
    }
  }

  // Token refresh

  void _scheduleTokenRefresh({
    required io.Socket socket,
    required RealtimeConfig config,
    required int generation,
  }) {
    _expiryTimer?.cancel();

    final refreshAt = config.expiresAt!.subtract(
      RealtimeConfig.refreshMargin,
    );

    final delay = refreshAt.difference(DateTime.now());

    _expiryTimer = Timer(
      delay.isNegative ? Duration.zero : delay,
          () {
        _handleFailure(
          socket,
          generation,
          refreshToken: true,
        );
      },
    );
  }

  // Reconnection

  void _handleFailure(
      io.Socket socket,
      int generation, {
        bool refreshToken = false,
      }) {
    if (!_isCurrentSocket(socket, generation)) return;

    if (refreshToken) {
      _config = null;
    }

    _closeSocket();

    _scheduleRetry(generation);
  }

  void _scheduleRetry(int generation) {
    if (!_isCurrent(generation)) return;

    _retryTimer?.cancel();
    _retryTimer = null;

    if (_retryAttempts >= _retryDelays.length) {
      _setState(SocketConnectionState.failed);
      return;
    }

    final delay = _retryDelays[_retryAttempts++];

    _setState(SocketConnectionState.reconnecting);

    _retryTimer = Timer(delay, () {
      _retryTimer = null;

      if (!_isCurrent(generation)) return;

      unawaited(_open(generation));
    });
  }

  bool _isUnauthorized(dynamic error) => socketErrorIsUnauthorized(error);

  // Helpers

  bool _isCurrent(int generation) {
    return !_disposed &&
        _sessionId != null &&
        generation == _generation;
  }

  bool _isCurrentSocket(
      io.Socket socket,
      int generation,
      ) {
    return _isCurrent(generation) &&
        identical(_socket, socket);
  }

  void _setState(SocketConnectionState state) {
    if (_disposed || _state == state) return;

    _state = state;

    _connectionChanges.add(state);
  }

  void _closeSocket() {
    _expiryTimer?.cancel();
    _expiryTimer = null;

    final socket = _socket;

    // Invalidate callbacks before disposing the old socket.
    _socket = null;

    socket?.dispose();
  }

  Future<void> dispose() async {
    if (_disposed) return;

    stop();

    _disposed = true;

    await _events.close();
    await _connectionChanges.close();
  }
}
