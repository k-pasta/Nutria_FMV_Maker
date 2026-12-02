// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [MediaEditor].

@ProviderFor(mediaEditor)
final mediaEditorProvider = MediaEditorProvider._();

/// The app's [MediaEditor].

final class MediaEditorProvider
    extends $FunctionalProvider<MediaEditor, MediaEditor, MediaEditor>
    with $Provider<MediaEditor> {
  /// The app's [MediaEditor].
  MediaEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaEditorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaEditorHash();

  @$internal
  @override
  $ProviderElement<MediaEditor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MediaEditor create(Ref ref) {
    return mediaEditor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaEditor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaEditor>(value),
    );
  }
}

String _$mediaEditorHash() => r'4cf6e028baea8a46323b6e30d5d338f501d36868';
