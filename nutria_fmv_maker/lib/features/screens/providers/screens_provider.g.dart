// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screens_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(EditorViewNotifier)
final editorViewProvider = EditorViewNotifierProvider._();

final class EditorViewNotifierProvider
    extends $NotifierProvider<EditorViewNotifier, EditorView> {
  EditorViewNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'editorViewProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$editorViewNotifierHash();

  @$internal
  @override
  EditorViewNotifier create() => EditorViewNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EditorView value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EditorView>(value),
    );
  }
}

String _$editorViewNotifierHash() =>
    r'29913b801e45e487b8d3a2d147bc81ce20dbbe74';

abstract class _$EditorViewNotifier extends $Notifier<EditorView> {
  EditorView build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<EditorView, EditorView>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<EditorView, EditorView>,
              EditorView,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The id of the screen being designed (the main menu at first).

@ProviderFor(SelectedScreen)
final selectedScreenProvider = SelectedScreenProvider._();

/// The id of the screen being designed (the main menu at first).
final class SelectedScreenProvider
    extends $NotifierProvider<SelectedScreen, String> {
  /// The id of the screen being designed (the main menu at first).
  SelectedScreenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedScreenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedScreenHash();

  @$internal
  @override
  SelectedScreen create() => SelectedScreen();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$selectedScreenHash() => r'735e73ad6d3a1c575de295fcf272978becd3943d';

/// The id of the screen being designed (the main menu at first).

abstract class _$SelectedScreen extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The screen being designed: the selected one, or the main menu if it's
/// gone (deleted, or undone away).

@ProviderFor(designedScreen)
final designedScreenProvider = DesignedScreenProvider._();

/// The screen being designed: the selected one, or the main menu if it's
/// gone (deleted, or undone away).

final class DesignedScreenProvider
    extends $FunctionalProvider<ScreenDesign, ScreenDesign, ScreenDesign>
    with $Provider<ScreenDesign> {
  /// The screen being designed: the selected one, or the main menu if it's
  /// gone (deleted, or undone away).
  DesignedScreenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'designedScreenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$designedScreenHash();

  @$internal
  @override
  $ProviderElement<ScreenDesign> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenDesign create(Ref ref) {
    return designedScreen(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenDesign value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenDesign>(value),
    );
  }
}

String _$designedScreenHash() => r'77a84c062fab65ba3bdbb4b481c56f9930e6c58f';

/// The style being edited when no element is selected (picked from the
/// style list), or `null`.

@ProviderFor(SelectedScreenStyle)
final selectedScreenStyleProvider = SelectedScreenStyleProvider._();

/// The style being edited when no element is selected (picked from the
/// style list), or `null`.
final class SelectedScreenStyleProvider
    extends $NotifierProvider<SelectedScreenStyle, String?> {
  /// The style being edited when no element is selected (picked from the
  /// style list), or `null`.
  SelectedScreenStyleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedScreenStyleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedScreenStyleHash();

  @$internal
  @override
  SelectedScreenStyle create() => SelectedScreenStyle();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedScreenStyleHash() =>
    r'cfe0daaada034302c213354050836aa0cb99d57d';

/// The style being edited when no element is selected (picked from the
/// style list), or `null`.

abstract class _$SelectedScreenStyle extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ChoiceScenarioNotifier)
final choiceScenarioProvider = ChoiceScenarioNotifierProvider._();

final class ChoiceScenarioNotifierProvider
    extends $NotifierProvider<ChoiceScenarioNotifier, ChoiceScenario> {
  ChoiceScenarioNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'choiceScenarioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$choiceScenarioNotifierHash();

  @$internal
  @override
  ChoiceScenarioNotifier create() => ChoiceScenarioNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChoiceScenario value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChoiceScenario>(value),
    );
  }
}

String _$choiceScenarioNotifierHash() =>
    r'd232858ad071522581593746bb08912900529df7';

abstract class _$ChoiceScenarioNotifier extends $Notifier<ChoiceScenario> {
  ChoiceScenario build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChoiceScenario, ChoiceScenario>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChoiceScenario, ChoiceScenario>,
              ChoiceScenario,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The designer's groups (screens, styles, layout presets, the screen's
/// settings) that are collapsed, by key. Not saved.

@ProviderFor(CollapsedDesignGroups)
final collapsedDesignGroupsProvider = CollapsedDesignGroupsProvider._();

/// The designer's groups (screens, styles, layout presets, the screen's
/// settings) that are collapsed, by key. Not saved.
final class CollapsedDesignGroupsProvider
    extends $NotifierProvider<CollapsedDesignGroups, Set<String>> {
  /// The designer's groups (screens, styles, layout presets, the screen's
  /// settings) that are collapsed, by key. Not saved.
  CollapsedDesignGroupsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'collapsedDesignGroupsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$collapsedDesignGroupsHash();

  @$internal
  @override
  CollapsedDesignGroups create() => CollapsedDesignGroups();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$collapsedDesignGroupsHash() =>
    r'54ac35da526886d2ccd0491a9aefab182a8643b5';

/// The designer's groups (screens, styles, layout presets, the screen's
/// settings) that are collapsed, by key. Not saved.

abstract class _$CollapsedDesignGroups extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(DesignerBackdropNotifier)
final designerBackdropProvider = DesignerBackdropNotifierProvider._();

final class DesignerBackdropNotifierProvider
    extends $NotifierProvider<DesignerBackdropNotifier, DesignerBackdropState> {
  DesignerBackdropNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'designerBackdropProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$designerBackdropNotifierHash();

  @$internal
  @override
  DesignerBackdropNotifier create() => DesignerBackdropNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DesignerBackdropState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DesignerBackdropState>(value),
    );
  }
}

String _$designerBackdropNotifierHash() =>
    r'6a817d2a1325f803b366d7ed04c749de11a3d050';

abstract class _$DesignerBackdropNotifier
    extends $Notifier<DesignerBackdropState> {
  DesignerBackdropState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DesignerBackdropState, DesignerBackdropState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DesignerBackdropState, DesignerBackdropState>,
              DesignerBackdropState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The branched video node the designer previews with: the one selected on
/// the story graph (alone). Its settings, question and answers are used.
/// Read from the selection as it is, so it's right however the designer
/// was reached.

@ProviderFor(previewNode)
final previewNodeProvider = PreviewNodeProvider._();

/// The branched video node the designer previews with: the one selected on
/// the story graph (alone). Its settings, question and answers are used.
/// Read from the selection as it is, so it's right however the designer
/// was reached.

final class PreviewNodeProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The branched video node the designer previews with: the one selected on
  /// the story graph (alone). Its settings, question and answers are used.
  /// Read from the selection as it is, so it's right however the designer
  /// was reached.
  PreviewNodeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'previewNodeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$previewNodeHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return previewNode(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$previewNodeHash() => r'ce01f76308167b656872641ad9649dfc2b86975d';

/// The video shown behind answer screens with the "node" backdrop: that of
/// the video node (simple or branched) selected on the story graph, alone.
/// `null` with none: the backdrop is then a solid color.

@ProviderFor(backdropVideo)
final backdropVideoProvider = BackdropVideoProvider._();

/// The video shown behind answer screens with the "node" backdrop: that of
/// the video node (simple or branched) selected on the story graph, alone.
/// `null` with none: the backdrop is then a solid color.

final class BackdropVideoProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The video shown behind answer screens with the "node" backdrop: that of
  /// the video node (simple or branched) selected on the story graph, alone.
  /// `null` with none: the backdrop is then a solid color.
  BackdropVideoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'backdropVideoProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backdropVideoHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return backdropVideo(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$backdropVideoHash() => r'2167145f4eca834844354ab2df49198bf3d0b42c';

/// The backdrop shown: the one picked, or a solid color while it isn't
/// there (no frame taken, no video node selected).

@ProviderFor(shownBackdrop)
final shownBackdropProvider = ShownBackdropProvider._();

/// The backdrop shown: the one picked, or a solid color while it isn't
/// there (no frame taken, no video node selected).

final class ShownBackdropProvider
    extends
        $FunctionalProvider<
          DesignerBackdrop,
          DesignerBackdrop,
          DesignerBackdrop
        >
    with $Provider<DesignerBackdrop> {
  /// The backdrop shown: the one picked, or a solid color while it isn't
  /// there (no frame taken, no video node selected).
  ShownBackdropProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shownBackdropProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shownBackdropHash();

  @$internal
  @override
  $ProviderElement<DesignerBackdrop> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DesignerBackdrop create(Ref ref) {
    return shownBackdrop(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DesignerBackdrop value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DesignerBackdrop>(value),
    );
  }
}

String _$shownBackdropHash() => r'352cc8c8903c73f120dd8dd46eabc99a87520299';

@ProviderFor(PreviewSettingsSourceNotifier)
final previewSettingsSourceProvider = PreviewSettingsSourceNotifierProvider._();

final class PreviewSettingsSourceNotifierProvider
    extends
        $NotifierProvider<
          PreviewSettingsSourceNotifier,
          PreviewSettingsSource
        > {
  PreviewSettingsSourceNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'previewSettingsSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$previewSettingsSourceNotifierHash();

  @$internal
  @override
  PreviewSettingsSourceNotifier create() => PreviewSettingsSourceNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreviewSettingsSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreviewSettingsSource>(value),
    );
  }
}

String _$previewSettingsSourceNotifierHash() =>
    r'ff13be7caca71a3835664df6d21473ec865f6253';

abstract class _$PreviewSettingsSourceNotifier
    extends $Notifier<PreviewSettingsSource> {
  PreviewSettingsSource build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PreviewSettingsSource, PreviewSettingsSource>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PreviewSettingsSource, PreviewSettingsSource>,
              PreviewSettingsSource,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(previewSetup)
final previewSetupProvider = PreviewSetupProvider._();

final class PreviewSetupProvider
    extends $FunctionalProvider<PreviewSetup, PreviewSetup, PreviewSetup>
    with $Provider<PreviewSetup> {
  PreviewSetupProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'previewSetupProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$previewSetupHash();

  @$internal
  @override
  $ProviderElement<PreviewSetup> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PreviewSetup create(Ref ref) {
    return previewSetup(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreviewSetup value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreviewSetup>(value),
    );
  }
}

String _$previewSetupHash() => r'daba02e0ae068d21d04e26b7c9db80a715a898b5';

/// The selected element of the screen being designed, or `null`.

@ProviderFor(SelectedScreenElement)
final selectedScreenElementProvider = SelectedScreenElementProvider._();

/// The selected element of the screen being designed, or `null`.
final class SelectedScreenElementProvider
    extends $NotifierProvider<SelectedScreenElement, String?> {
  /// The selected element of the screen being designed, or `null`.
  SelectedScreenElementProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedScreenElementProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedScreenElementHash();

  @$internal
  @override
  SelectedScreenElement create() => SelectedScreenElement();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$selectedScreenElementHash() =>
    r'cf9cff705b97c339ee7af46c25562cf829e43dd2';

/// The selected element of the screen being designed, or `null`.

abstract class _$SelectedScreenElement extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Dragging an element on the stage: one undo step per drag, snapping to
/// the middle and to other elements.

@ProviderFor(ScreenDragNotifier)
final screenDragProvider = ScreenDragNotifierProvider._();

/// Dragging an element on the stage: one undo step per drag, snapping to
/// the middle and to other elements.
final class ScreenDragNotifierProvider
    extends $NotifierProvider<ScreenDragNotifier, ScreenGuides?> {
  /// Dragging an element on the stage: one undo step per drag, snapping to
  /// the middle and to other elements.
  ScreenDragNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenDragProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenDragNotifierHash();

  @$internal
  @override
  ScreenDragNotifier create() => ScreenDragNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenGuides? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenGuides?>(value),
    );
  }
}

String _$screenDragNotifierHash() =>
    r'a760370d60f15d88a773df7e69fe1c54fa8266ae';

/// Dragging an element on the stage: one undo step per drag, snapping to
/// the middle and to other elements.

abstract class _$ScreenDragNotifier extends $Notifier<ScreenGuides?> {
  ScreenGuides? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ScreenGuides?, ScreenGuides?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ScreenGuides?, ScreenGuides?>,
              ScreenGuides?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the designer plays the answer screen (from when the answers
/// appear, with the preview's settings) instead of showing it still.
/// Editor-only.

@ProviderFor(DesignerPlayback)
final designerPlaybackProvider = DesignerPlaybackProvider._();

/// Whether the designer plays the answer screen (from when the answers
/// appear, with the preview's settings) instead of showing it still.
/// Editor-only.
final class DesignerPlaybackProvider
    extends $NotifierProvider<DesignerPlayback, bool> {
  /// Whether the designer plays the answer screen (from when the answers
  /// appear, with the preview's settings) instead of showing it still.
  /// Editor-only.
  DesignerPlaybackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'designerPlaybackProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$designerPlaybackHash();

  @$internal
  @override
  DesignerPlayback create() => DesignerPlayback();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$designerPlaybackHash() => r'3bd76256bec4b3d9ce914be952773be97176fcdf';

/// Whether the designer plays the answer screen (from when the answers
/// appear, with the preview's settings) instead of showing it still.
/// Editor-only.

abstract class _$DesignerPlayback extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Makes the player the designer's playback plays the preview node's video
/// with; it returns `null` for none (tests, which have no native video).

@ProviderFor(playbackPlayerFactory)
final playbackPlayerFactoryProvider = PlaybackPlayerFactoryProvider._();

/// Makes the player the designer's playback plays the preview node's video
/// with; it returns `null` for none (tests, which have no native video).

final class PlaybackPlayerFactoryProvider
    extends
        $FunctionalProvider<
          PreviewPlayer? Function(),
          PreviewPlayer? Function(),
          PreviewPlayer? Function()
        >
    with $Provider<PreviewPlayer? Function()> {
  /// Makes the player the designer's playback plays the preview node's video
  /// with; it returns `null` for none (tests, which have no native video).
  PlaybackPlayerFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playbackPlayerFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playbackPlayerFactoryHash();

  @$internal
  @override
  $ProviderElement<PreviewPlayer? Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PreviewPlayer? Function() create(Ref ref) {
    return playbackPlayerFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PreviewPlayer? Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PreviewPlayer? Function()>(value),
    );
  }
}

String _$playbackPlayerFactoryHash() =>
    r'6410cb23e94dcd185e2a1bfc75a35e9957f99ee9';

/// Where the designer's playback gets gamepad actions from (tests, which
/// have no gamepad plugin, give none).

@ProviderFor(gamepadInput)
final gamepadInputProvider = GamepadInputProvider._();

/// Where the designer's playback gets gamepad actions from (tests, which
/// have no gamepad plugin, give none).

final class GamepadInputProvider
    extends
        $FunctionalProvider<
          Stream<ScreenInputAction> Function(),
          Stream<ScreenInputAction> Function(),
          Stream<ScreenInputAction> Function()
        >
    with $Provider<Stream<ScreenInputAction> Function()> {
  /// Where the designer's playback gets gamepad actions from (tests, which
  /// have no gamepad plugin, give none).
  GamepadInputProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gamepadInputProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gamepadInputHash();

  @$internal
  @override
  $ProviderElement<Stream<ScreenInputAction> Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  Stream<ScreenInputAction> Function() create(Ref ref) {
    return gamepadInput(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Stream<ScreenInputAction> Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<Stream<ScreenInputAction> Function()>(value),
    );
  }
}

String _$gamepadInputHash() => r'0bf30ba1ab69649ac3b3c1698da38ad13b12b5fc';
