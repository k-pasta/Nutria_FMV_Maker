// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exe_icon.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [ExeIconWriter]. Override in tests.

@ProviderFor(exeIconWriter)
final exeIconWriterProvider = ExeIconWriterProvider._();

/// The app's [ExeIconWriter]. Override in tests.

final class ExeIconWriterProvider
    extends $FunctionalProvider<ExeIconWriter, ExeIconWriter, ExeIconWriter>
    with $Provider<ExeIconWriter> {
  /// The app's [ExeIconWriter]. Override in tests.
  ExeIconWriterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exeIconWriterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exeIconWriterHash();

  @$internal
  @override
  $ProviderElement<ExeIconWriter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ExeIconWriter create(Ref ref) {
    return exeIconWriter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExeIconWriter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExeIconWriter>(value),
    );
  }
}

String _$exeIconWriterHash() => r'444fa309580f4dad342f2c70dd625b49a2ef74f3';
