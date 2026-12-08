// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'play_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// More overrides for each play session's providers: tests give fake video
/// and audio engines.

@ProviderFor(playOverrides)
final playOverridesProvider = PlayOverridesProvider._();

/// More overrides for each play session's providers: tests give fake video
/// and audio engines.

final class PlayOverridesProvider
    extends $FunctionalProvider<List<Override>, List<Override>, List<Override>>
    with $Provider<List<Override>> {
  /// More overrides for each play session's providers: tests give fake video
  /// and audio engines.
  PlayOverridesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playOverridesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playOverridesHash();

  @$internal
  @override
  $ProviderElement<List<Override>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Override> create(Ref ref) {
    return playOverrides(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Override> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Override>>(value),
    );
  }
}

String _$playOverridesHash() => r'd8a2314f82319f3dc68ccfd635a4ac4ee52e327d';

/// The play session, or `null` while editing.

@ProviderFor(PlayMode)
final playModeProvider = PlayModeProvider._();

/// The play session, or `null` while editing.
final class PlayModeProvider extends $NotifierProvider<PlayMode, PlaySession?> {
  /// The play session, or `null` while editing.
  PlayModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playModeHash();

  @$internal
  @override
  PlayMode create() => PlayMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PlaySession? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PlaySession?>(value),
    );
  }
}

String _$playModeHash() => r'e1dd19d4ef776e40b57da25b47863c6681ddae18';

/// The play session, or `null` while editing.

abstract class _$PlayMode extends $Notifier<PlaySession?> {
  PlaySession? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PlaySession?, PlaySession?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PlaySession?, PlaySession?>,
              PlaySession?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
