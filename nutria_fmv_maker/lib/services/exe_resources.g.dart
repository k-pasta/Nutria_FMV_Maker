// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exe_resources.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [ExeResourceWriter]. Override in tests.

@ProviderFor(exeResourceWriter)
final exeResourceWriterProvider = ExeResourceWriterProvider._();

/// The app's [ExeResourceWriter]. Override in tests.

final class ExeResourceWriterProvider
    extends
        $FunctionalProvider<
          ExeResourceWriter,
          ExeResourceWriter,
          ExeResourceWriter
        >
    with $Provider<ExeResourceWriter> {
  /// The app's [ExeResourceWriter]. Override in tests.
  ExeResourceWriterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exeResourceWriterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exeResourceWriterHash();

  @$internal
  @override
  $ProviderElement<ExeResourceWriter> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExeResourceWriter create(Ref ref) {
    return exeResourceWriter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExeResourceWriter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExeResourceWriter>(value),
    );
  }
}

String _$exeResourceWriterHash() => r'4346505884f30ab1ba9b81a02b37c42517faf42b';
