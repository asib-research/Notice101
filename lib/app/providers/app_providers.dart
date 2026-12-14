import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/read_state_store.dart';
import '../../features/notices/data/datasources/mock_http_adapter.dart';
import '../../features/notices/data/datasources/notices_api_data_source.dart';
import '../../features/notices/data/notice_runtime.dart';
import '../../features/notices/data/repositories/notice_repository_impl.dart';
import '../../features/notices/domain/repositories/notice_repository.dart';
import 'debug_flags_provider.dart';

part 'app_providers.g.dart';

@Riverpod(keepAlive: true)
Future<SharedPreferences> sharedPreferences(Ref ref) =>
    SharedPreferences.getInstance();

@Riverpod(keepAlive: true)
Future<ReadStateStore> readStateStore(Ref ref) async =>
    SharedPreferencesReadStateStore(
      await ref.watch(sharedPreferencesProvider.future),
    );

@Riverpod(keepAlive: true)
Future<NoticeBootstrap> noticeBootstrap(Ref ref) async {
  final store = await ref.watch(readStateStoreProvider.future);
  final result = await loadNoticeBootstrap(store: store);
  return result.fold(onSuccess: (b) => b, onFailure: (f) => throw f);
}

@Riverpod(keepAlive: true)
Future<MockHttpAdapter> mockHttpAdapter(Ref ref) async {
  final controls = ref.watch(mockDebugControlsProvider);
  final boot = await ref.watch(noticeBootstrapProvider.future);
  final store = await ref.watch(readStateStoreProvider.future);
  return MockHttpAdapter(
    notices: boot.notices,
    persistedReadIds: boot.readIds,
    store: store,

    isOnline: () async {
      try {
        final results = await Connectivity().checkConnectivity();
        return results.isNotEmpty &&
            results.any((r) => r != ConnectivityResult.none);
      } catch (_) {
        return true;
      }
    },
    debugControls: controls,
  );
}

@Riverpod(keepAlive: true)
Future<Dio> dio(Ref ref) async {
  final adapter = await ref.watch(mockHttpAdapterProvider.future);
  final dio = Dio(BaseOptions(baseUrl: 'http://mock.local'));
  dio.httpClientAdapter = adapter;
  ref.onDispose(() => dio.close());
  return dio;
}

@Riverpod(keepAlive: true)
Future<NoticesApiDataSource> noticesApiDataSource(Ref ref) async =>
    NoticesApiDataSource(dio: await ref.watch(dioProvider.future));

@Riverpod(keepAlive: true)
Future<NoticeRepository> noticeRepository(Ref ref) async =>
    NoticeRepositoryImpl(
      api: await ref.watch(noticesApiDataSourceProvider.future),
      mockAdapter: await ref.watch(mockHttpAdapterProvider.future),
    );
