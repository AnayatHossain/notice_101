// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Overridden in `main.dart` with the initialized [SharedPreferences] instance.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Overridden in `main.dart` with the initialized [SharedPreferences] instance.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferences,
          SharedPreferences,
          SharedPreferences
        >
    with $Provider<SharedPreferences> {
  /// Overridden in `main.dart` with the initialized [SharedPreferences] instance.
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
  $ProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferences create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferences value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferences>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'1c2dd1a84771b17e16cc7c9461dd6736a2a28921';

@ProviderFor(noticesLocalDatasource)
final noticesLocalDatasourceProvider = NoticesLocalDatasourceProvider._();

final class NoticesLocalDatasourceProvider
    extends
        $FunctionalProvider<
          NoticesLocalDatasource,
          NoticesLocalDatasource,
          NoticesLocalDatasource
        >
    with $Provider<NoticesLocalDatasource> {
  NoticesLocalDatasourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesLocalDatasourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesLocalDatasourceHash();

  @$internal
  @override
  $ProviderElement<NoticesLocalDatasource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesLocalDatasource create(Ref ref) {
    return noticesLocalDatasource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesLocalDatasource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesLocalDatasource>(value),
    );
  }
}

String _$noticesLocalDatasourceHash() =>
    r'5445cf89607dabf726ad87d3ddccf1624b193096';

@ProviderFor(mockNoticesAdapter)
final mockNoticesAdapterProvider = MockNoticesAdapterProvider._();

final class MockNoticesAdapterProvider
    extends
        $FunctionalProvider<
          MockNoticesAdapter,
          MockNoticesAdapter,
          MockNoticesAdapter
        >
    with $Provider<MockNoticesAdapter> {
  MockNoticesAdapterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mockNoticesAdapterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mockNoticesAdapterHash();

  @$internal
  @override
  $ProviderElement<MockNoticesAdapter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MockNoticesAdapter create(Ref ref) {
    return mockNoticesAdapter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MockNoticesAdapter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MockNoticesAdapter>(value),
    );
  }
}

String _$mockNoticesAdapterHash() =>
    r'a609cf7c2ebedccf5b4db27c9ba485fb15d2fc8f';

@ProviderFor(dio)
final dioProvider = DioProvider._();

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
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
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'd17d7ae2d93ff56a929807c669a02709d4ab7333';

@ProviderFor(noticesRepository)
final noticesRepositoryProvider = NoticesRepositoryProvider._();

final class NoticesRepositoryProvider
    extends
        $FunctionalProvider<
          NoticesRepository,
          NoticesRepository,
          NoticesRepository
        >
    with $Provider<NoticesRepository> {
  NoticesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRepository create(Ref ref) {
    return noticesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRepository>(value),
    );
  }
}

String _$noticesRepositoryHash() => r'3f63040379f6477005a220809c2e990cec56aae0';

/// Persisted Light/Dark/System theme mode controller.

@ProviderFor(AppThemeMode)
final appThemeModeProvider = AppThemeModeProvider._();

/// Persisted Light/Dark/System theme mode controller.
final class AppThemeModeProvider
    extends $NotifierProvider<AppThemeMode, ThemeMode> {
  /// Persisted Light/Dark/System theme mode controller.
  AppThemeModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appThemeModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appThemeModeHash();

  @$internal
  @override
  AppThemeMode create() => AppThemeMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$appThemeModeHash() => r'8eebdd75e6300f611b442ac43174fc39202f2d9a';

/// Persisted Light/Dark/System theme mode controller.

abstract class _$AppThemeMode extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
