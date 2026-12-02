// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'variable_editor.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's [VariableEditor].

@ProviderFor(variableEditor)
final variableEditorProvider = VariableEditorProvider._();

/// The app's [VariableEditor].

final class VariableEditorProvider
    extends $FunctionalProvider<VariableEditor, VariableEditor, VariableEditor>
    with $Provider<VariableEditor> {
  /// The app's [VariableEditor].
  VariableEditorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'variableEditorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$variableEditorHash();

  @$internal
  @override
  $ProviderElement<VariableEditor> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  VariableEditor create(Ref ref) {
    return variableEditor(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VariableEditor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VariableEditor>(value),
    );
  }
}

String _$variableEditorHash() => r'6c9bf25ac9f997521c85163c3e559564b4ab1f1a';
