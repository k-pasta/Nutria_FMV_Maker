// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [ScreenEditor].

@ProviderFor(screenEditor)
final screenEditorProvider = ScreenEditorProvider._();

/// The app's [ScreenEditor].

final class ScreenEditorProvider
    extends $FunctionalProvider<ScreenEditor, ScreenEditor, ScreenEditor>
    with $Provider<ScreenEditor> {
  /// The app's [ScreenEditor].
  ScreenEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenEditorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenEditorHash();

  @$internal
  @override
  $ProviderElement<ScreenEditor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenEditor create(Ref ref) {
    return screenEditor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenEditor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenEditor>(value),
    );
  }
}

String _$screenEditorHash() => r'6e7466b63351eb355e55f98ee3b149a11fa0b6a5';
