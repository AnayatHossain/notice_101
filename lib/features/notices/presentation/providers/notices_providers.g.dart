// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages notice loading, filtering, in-place expansion, and optimistic
/// mark-as-read with snapshot rollback and double-tap protection.

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

/// Manages notice loading, filtering, in-place expansion, and optimistic
/// mark-as-read with snapshot rollback and double-tap protection.
final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesViewState> {
  /// Manages notice loading, filtering, in-place expansion, and optimistic
  /// mark-as-read with snapshot rollback and double-tap protection.
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'noticesControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'76807481fb30aaaa7930c33402fd22d7fe888128';

/// Manages notice loading, filtering, in-place expansion, and optimistic
/// mark-as-read with snapshot rollback and double-tap protection.

abstract class _$NoticesController extends $AsyncNotifier<NoticesViewState> {
  FutureOr<NoticesViewState> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NoticesViewState>, NoticesViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesViewState>, NoticesViewState>,
              AsyncValue<NoticesViewState>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
