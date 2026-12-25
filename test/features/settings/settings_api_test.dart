import 'package:bond/features/settings/data/datasources/settings_remote_data_source.dart';
import 'package:bond/features/settings/data/repositories/settings_repo_impl.dart';
import 'package:bond/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/api_test_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const offerUrl = 'https://example.test/storage/offers.jpeg';
  const bundleUrl = 'https://example.test/storage/bundles.jpeg';
  late ApiTestClient client;
  late SettingsRemoteDataSourceImpl source;

  setUpAll(initializeApiTests);
  setUp(() {
    client = ApiTestClient();
    source = SettingsRemoteDataSourceImpl(dioConsumer: client.consumer);
  });
  tearDown(() => client.dispose());

  test('Settings Cubit reads artwork from the API data envelope', () async {
    client.body = {
      'ok': true,
      'data': {
        'title': 'Cairo Pharmacy',
        'offer_icon': offerUrl,
        'bundle_icon': '',
      },
    };
    final cubit = SettingsCubit(
      SettingsRepositoryImpl(settingsRemoteDataSource: source),
    );
    addTearDown(cubit.close);

    final initial = await cubit.stream.firstWhere((state) => state.isSuccess);
    expect(initial.data?.title, 'Cairo Pharmacy');
    expect(initial.data?.offerIcon, offerUrl);
    expect(initial.data?.bundleIcon, isEmpty);
    expect(client.requests.single.uri.path, '/api/v1/app-settings');

    client.body = {
      'ok': true,
      'data': {'offer_icon': null, 'bundle_icon': bundleUrl},
    };
    await cubit.getAppSettings();
    expect(cubit.state.data?.offerIcon, isNull);
    expect(cubit.state.data?.bundleIcon, bundleUrl);
    expect(client.requests, hasLength(2));
  });

  test(
    'flat Settings responses tolerate invalid artwork independently',
    () async {
      client.body = {'offer_icon': false, 'bundle_icon': bundleUrl};
      final settings = await source.getAppSettings();
      expect(settings.offerIcon, isNull);
      expect(settings.bundleIcon, bundleUrl);
      expect(client.requests, hasLength(1));
    },
  );
}
