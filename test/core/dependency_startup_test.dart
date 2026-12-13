import 'package:bond/config/dependencies/injectable_dependencies.dart';
import 'package:bond/core/services/realtime/realtime_session.dart';
import 'package:bond/core/services/socket.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dependency setup completes before realtime can be resolved', () async {
    dotenv.loadFromString(envString: 'API_BASE_URL=https://example.test');
    SharedPreferences.setMockInitialValues({});
    addTearDown(() => sl.reset());

    await configureDependencies();

    final socket = sl<SocketService>();
    addTearDown(socket.dispose);
    expect(sl<RealtimeSession>(), same(sl<RealtimeSession>()));
    expect(socket.state, SocketConnectionState.disconnected);
  });
}
