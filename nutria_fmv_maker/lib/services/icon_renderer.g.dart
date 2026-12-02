// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'icon_renderer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [IconRenderer]. Override in tests.

@ProviderFor(iconRenderer)
final iconRendererProvider = IconRendererProvider._();

/// The app's [IconRenderer]. Override in tests.

final class IconRendererProvider
    extends $FunctionalProvider<IconRenderer, IconRenderer, IconRenderer>
    with $Provider<IconRenderer> {
  /// The app's [IconRenderer]. Override in tests.
  IconRendererProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'iconRendererProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$iconRendererHash();

  @$internal
  @override
  $ProviderElement<IconRenderer> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IconRenderer create(Ref ref) {
    return iconRenderer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IconRenderer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IconRenderer>(value),
    );
  }
}

String _$iconRendererHash() => r'b5b3ad1c248fbf9aba31d1720d79a2d1a7834ded';
