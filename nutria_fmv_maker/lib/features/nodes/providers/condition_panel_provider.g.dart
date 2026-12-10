// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'condition_panel_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The answer whose condition editor is open, as `(node id, choice id)`,
/// or `null`. Its card on the canvas shows the editor while it is.

@ProviderFor(OpenConditionNotifier)
final openConditionProvider = OpenConditionNotifierProvider._();

/// The answer whose condition editor is open, as `(node id, choice id)`,
/// or `null`. Its card on the canvas shows the editor while it is.
final class OpenConditionNotifierProvider
    extends $NotifierProvider<OpenConditionNotifier, (String, String)?> {
  /// The answer whose condition editor is open, as `(node id, choice id)`,
  /// or `null`. Its card on the canvas shows the editor while it is.
  OpenConditionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openConditionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openConditionNotifierHash();

  @$internal
  @override
  OpenConditionNotifier create() => OpenConditionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((String, String)? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(String, String)?>(value),
    );
  }
}

String _$openConditionNotifierHash() =>
    r'6b1f351b3977b84cd3e9377c3c576cea41fb4781';

/// The answer whose condition editor is open, as `(node id, choice id)`,
/// or `null`. Its card on the canvas shows the editor while it is.

abstract class _$OpenConditionNotifier extends $Notifier<(String, String)?> {
  (String, String)? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<(String, String)?, (String, String)?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<(String, String)?, (String, String)?>,
              (String, String)?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
