// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recent_projects_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The recent projects' paths, newest first.

@ProviderFor(RecentProjects)
final recentProjectsProvider = RecentProjectsProvider._();

/// The recent projects' paths, newest first.
final class RecentProjectsProvider
    extends $NotifierProvider<RecentProjects, List<String>> {
  /// The recent projects' paths, newest first.
  RecentProjectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recentProjectsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recentProjectsHash();

  @$internal
  @override
  RecentProjects create() => RecentProjects();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<String>>(value),
    );
  }
}

String _$recentProjectsHash() => r'0b2a9c646ec9e659ddfc34501b16c57de7f54c28';

/// The recent projects' paths, newest first.

abstract class _$RecentProjects extends $Notifier<List<String>> {
  List<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<String>, List<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<String>, List<String>>,
              List<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
