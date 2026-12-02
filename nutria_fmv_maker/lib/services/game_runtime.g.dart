// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_runtime.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Maker's runtime. Override in tests.

@ProviderFor(gameRuntime)
final gameRuntimeProvider = GameRuntimeProvider._();

/// The Maker's runtime. Override in tests.

final class GameRuntimeProvider
    extends $FunctionalProvider<GameRuntime, GameRuntime, GameRuntime>
    with $Provider<GameRuntime> {
  /// The Maker's runtime. Override in tests.
  GameRuntimeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameRuntimeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameRuntimeHash();

  @$internal
  @override
  $ProviderElement<GameRuntime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GameRuntime create(Ref ref) {
    return gameRuntime(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GameRuntime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GameRuntime>(value),
    );
  }
}

String _$gameRuntimeHash() => r'b399c376e0d5a5e4b49f437564571014e1593a63';
