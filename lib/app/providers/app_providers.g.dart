// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// SharedPreferences instance (plugin singleton wrapped for injection).

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// SharedPreferences instance (plugin singleton wrapped for injection).

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          AsyncValue<SharedPreferences>,
          SharedPreferences,
          FutureOr<SharedPreferences>
        >
    with
        $FutureModifier<SharedPreferences>,
        $FutureProvider<SharedPreferences> {
  /// SharedPreferences instance (plugin singleton wrapped for injection).
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $FutureProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SharedPreferences> create(Ref ref) {
    return sharedPreferences(ref);
  }
}

String _$sharedPreferencesHash() => r'ad13470fe866595ad0f58a3e26f11048d94ef22e';

/// Durable read-state store — the only SharedPreferences consumer.

@ProviderFor(readStateStore)
final readStateStoreProvider = ReadStateStoreProvider._();

/// Durable read-state store — the only SharedPreferences consumer.

final class ReadStateStoreProvider
    extends
        $FunctionalProvider<
          AsyncValue<ReadStateStore>,
          ReadStateStore,
          FutureOr<ReadStateStore>
        >
    with $FutureModifier<ReadStateStore>, $FutureProvider<ReadStateStore> {
  /// Durable read-state store — the only SharedPreferences consumer.
  ReadStateStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'readStateStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$readStateStoreHash();

  @$internal
  @override
  $FutureProviderElement<ReadStateStore> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ReadStateStore> create(Ref ref) {
    return readStateStore(ref);
  }
}

String _$readStateStoreHash() => r'cb8a39fa1c737e35b4df99eaee01e6d56dd5d442';

/// Startup hydration: dataset validation + persisted read-id reconciliation.
/// Failure surfaces as AsyncError → recoverable error state + Retry.

@ProviderFor(noticeBootstrap)
final noticeBootstrapProvider = NoticeBootstrapProvider._();

/// Startup hydration: dataset validation + persisted read-id reconciliation.
/// Failure surfaces as AsyncError → recoverable error state + Retry.

final class NoticeBootstrapProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeBootstrap>,
          NoticeBootstrap,
          FutureOr<NoticeBootstrap>
        >
    with $FutureModifier<NoticeBootstrap>, $FutureProvider<NoticeBootstrap> {
  /// Startup hydration: dataset validation + persisted read-id reconciliation.
  /// Failure surfaces as AsyncError → recoverable error state + Retry.
  NoticeBootstrapProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeBootstrapProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeBootstrapHash();

  @$internal
  @override
  $FutureProviderElement<NoticeBootstrap> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NoticeBootstrap> create(Ref ref) {
    return noticeBootstrap(ref);
  }
}

String _$noticeBootstrapHash() => r'1b2ddb275f16555357680d2cde6d4184b0d5e4d1';

/// The single authoritative mock runtime. Recreated ONLY when hydration is
/// invalidated (bootstrap retry) — never on refresh/filter/locale/theme.

@ProviderFor(mockHttpAdapter)
final mockHttpAdapterProvider = MockHttpAdapterProvider._();

/// The single authoritative mock runtime. Recreated ONLY when hydration is
/// invalidated (bootstrap retry) — never on refresh/filter/locale/theme.

final class MockHttpAdapterProvider
    extends
        $FunctionalProvider<
          AsyncValue<MockHttpAdapter>,
          MockHttpAdapter,
          FutureOr<MockHttpAdapter>
        >
    with $FutureModifier<MockHttpAdapter>, $FutureProvider<MockHttpAdapter> {
  /// The single authoritative mock runtime. Recreated ONLY when hydration is
  /// invalidated (bootstrap retry) — never on refresh/filter/locale/theme.
  MockHttpAdapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockHttpAdapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockHttpAdapterHash();

  @$internal
  @override
  $FutureProviderElement<MockHttpAdapter> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MockHttpAdapter> create(Ref ref) {
    return mockHttpAdapter(ref);
  }
}

String _$mockHttpAdapterHash() => r'efc62f6947d859d94ae2ad74bade53b618e01c2a';

/// Dio client bound to the mock adapter. baseUrl is a placeholder — the
/// adapter answers in-process; no real network exists.

@ProviderFor(dio)
final dioProvider = DioProvider._();

/// Dio client bound to the mock adapter. baseUrl is a placeholder — the
/// adapter answers in-process; no real network exists.

final class DioProvider
    extends $FunctionalProvider<AsyncValue<Dio>, Dio, FutureOr<Dio>>
    with $FutureModifier<Dio>, $FutureProvider<Dio> {
  /// Dio client bound to the mock adapter. baseUrl is a placeholder — the
  /// adapter answers in-process; no real network exists.
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $FutureProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Dio> create(Ref ref) {
    return dio(ref);
  }
}

String _$dioHash() => r'8ea9fc1de55d431185975b30d3b706a333a7eb2a';

@ProviderFor(noticesApiDataSource)
final noticesApiDataSourceProvider = NoticesApiDataSourceProvider._();

final class NoticesApiDataSourceProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticesApiDataSource>,
          NoticesApiDataSource,
          FutureOr<NoticesApiDataSource>
        >
    with
        $FutureModifier<NoticesApiDataSource>,
        $FutureProvider<NoticesApiDataSource> {
  NoticesApiDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesApiDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesApiDataSourceHash();

  @$internal
  @override
  $FutureProviderElement<NoticesApiDataSource> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NoticesApiDataSource> create(Ref ref) {
    return noticesApiDataSource(ref);
  }
}

String _$noticesApiDataSourceHash() =>
    r'00100f9c5f6962148ad2eabc8b16ebd07de50ade';

/// Domain contract implementation — the only repository the presentation
/// layer may see.

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

/// Domain contract implementation — the only repository the presentation
/// layer may see.

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeRepository>,
          NoticeRepository,
          FutureOr<NoticeRepository>
        >
    with $FutureModifier<NoticeRepository>, $FutureProvider<NoticeRepository> {
  /// Domain contract implementation — the only repository the presentation
  /// layer may see.
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<NoticeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NoticeRepository> create(Ref ref) {
    return noticeRepository(ref);
  }
}

String _$noticeRepositoryHash() => r'f03b2b2b536ebdd7438c727d7caef280abcd604f';
