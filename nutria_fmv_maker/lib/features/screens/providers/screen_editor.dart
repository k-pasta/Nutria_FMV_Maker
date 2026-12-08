// Named, undoable editing commands for the designed screens: their
// elements, styles, effects, music and how they come and go.
import 'package:nutria_fmv_maker/core/document/music.dart';
import 'package:nutria_fmv_maker/core/document/screen.dart';
import 'package:nutria_fmv_maker/core/graph/screen_ops.dart';
import 'package:nutria_fmv_maker/features/project/providers/document_editor.dart';
import 'package:nutria_fmv_maker/features/screens/providers/screens_provider.dart';
import 'package:nutria_fmv_protocol/nutria_fmv_protocol.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'screen_editor.g.dart';

/// The screen designer's commands. Those without a screen id act on the
/// screen being designed; element ids are unique across screens.
class ScreenEditor extends DocumentEditor {
  ScreenEditor(super.ref);

  /// The id of the screen being designed.
  String get _screen => ref.read(designedScreenProvider).id;

  // ---------------------------------------------------------------- screens

  /// Adds a screen of [kind] named [name], designs it, and returns its id.
  String addScreen(ScreenKind kind, String name) {
    final id = newId();
    document.apply('New screen', (d) => d.addScreen(kind, id, name, newId));
    ref.read(selectedScreenProvider.notifier).select(id);
    return id;
  }

  void renameScreen(String id, String name, {Object? mergeKey}) =>
      document.apply(
        'Rename screen',
        (d) => d.renameScreen(id, name),
        mergeKey: mergeKey,
      );

  /// Deletes answer screen [id]; what used it uses the first of its kind.
  void removeScreen(String id) {
    if (!current.canRemoveScreen(id)) return;
    document.apply('Delete screen', (d) => d.removeScreen(id));
    if (ref.read(selectedScreenProvider) == id) {
      ref
          .read(selectedScreenProvider.notifier)
          .select(ScreenKind.menu.defaultId);
    }
  }

  /// The background of the screen being designed.
  void setBackground(String? mediaId) {
    final screen = _screen;
    document.apply(
      'Set background',
      (d) => d.setScreenBackground(screen, mediaId),
    );
  }

  /// Replaces the elements of the screen being designed with [preset]'s
  /// layout.
  void applyPreset(ScreenPreset preset) {
    final screen = _screen;
    document.apply('Layout', (d) => d.applyScreenPreset(screen, preset, newId));
    ref.read(selectedScreenElementProvider.notifier).select(null);
  }

  /// Sets (or with `null` removes) the music of screen [screenId].
  void setMusic(String screenId, ScreenMusic? music, {Object? mergeKey}) =>
      document.apply(
        'Screen music',
        (d) => d.setScreenMusic(screenId, music),
        mergeKey: mergeKey,
      );

  /// Edits how the screen being designed comes in and goes.
  void editMotion(
    ScreenDesign Function(ScreenDesign s) edit, {
    Object? mergeKey,
  }) {
    final screen = _screen;
    document.apply(
      'Change screen',
      (d) => d.editScreenMotion(screen, edit),
      mergeKey: mergeKey,
    );
  }

  // ---------------------------------------------------------------- effects

  /// Adds effect [type] to the screen being designed (once).
  void addEffect(FmvScreenEffect type) {
    final screen = _screen;
    final id = newId();
    document.apply('Add effect', (d) => d.addScreenEffect(screen, id, type));
  }

  void editEffect(
    String effectId,
    ScreenEffect Function(ScreenEffect e) edit, {
    Object? mergeKey,
  }) {
    final screen = _screen;
    document.apply(
      'Change effect',
      (d) => d.editScreenEffect(screen, effectId, edit),
      mergeKey: mergeKey,
    );
  }

  void removeEffect(String effectId) {
    final screen = _screen;
    document.apply(
      'Remove effect',
      (d) => d.removeScreenEffect(screen, effectId),
    );
  }

  // --------------------------------------------------------------- elements

  /// Adds an element of [kind] to the screen being designed, at ([x], [y])
  /// if given (fractions of the screen), and selects it. A Settings, Load
  /// or Save button brings its screen along.
  void addElement(ScreenElementKind kind, {double? x, double? y}) {
    final id = newId();
    final screen = _screen;
    document.apply(
      'Add element',
      (d) => d.addScreenElement(screen, id, kind, x: x, y: y),
    );
    ref.read(selectedScreenElementProvider.notifier).select(id);
  }

  /// Removes element [id], unless its screen can't do without it.
  void removeElement(String id) {
    if (!current.canRemoveScreenElement(id)) return;
    document.apply('Remove element', (d) => d.removeScreenElement(id));
    ref.read(selectedScreenElementProvider.notifier).select(null);
  }

  /// Links Credits button [elementId] to [linkId] (a video's or a credits
  /// screen's id).
  void setElementLink(String elementId, String? linkId) => document.apply(
    'Link credits',
    (d) => d.setScreenElementLink(elementId, linkId),
  );

  /// Shows imported image [imageId] (or none) in image element
  /// [elementId].
  void setElementImage(String elementId, String? imageId) => document.apply(
    'Set picture',
    (d) => d.setScreenElementImage(elementId, imageId),
  );

  /// Makes a credits screen named [name] for Credits button [elementId],
  /// links it, and designs it: one undo step.
  void newCreditsScreenFor(String elementId, String name) {
    final id = newId();
    document.apply(
      'New credits screen',
      (d) => d
          .addScreen(ScreenKind.credits, id, name, newId)
          .setScreenElementLink(elementId, id),
    );
    ref.read(selectedScreenProvider.notifier).select(id);
  }

  void setElementWidth(String id, double width, {Object? mergeKey}) =>
      document.apply(
        'Change element',
        (d) => d.setScreenElementWidth(id, width),
        mergeKey: mergeKey,
      );

  void setElementGap(String id, double gap, {Object? mergeKey}) =>
      document.apply(
        'Change element',
        (d) => d.setScreenElementGap(id, gap),
        mergeKey: mergeKey,
      );

  void setElementLayout(String id, FmvChoiceLayout layout) => document.apply(
    'Change element',
    (d) => d.setScreenElementLayout(id, layout),
  );

  void setElementRotation(String id, double degrees, {Object? mergeKey}) =>
      document.apply(
        'Change element',
        (d) => d.setScreenElementRotation(id, degrees),
        mergeKey: mergeKey,
      );

  void setElementTimerMode(String id, FmvTimerMode mode) => document.apply(
    'Change element',
    (d) => d.setScreenElementTimerMode(id, mode),
  );

  void setElementThickness(String id, double thickness, {Object? mergeKey}) =>
      document.apply(
        'Change element',
        (d) => d.setScreenElementThickness(id, thickness),
        mergeKey: mergeKey,
      );

  void setElementStyle(String id, String? styleId) => document.apply(
    'Change element',
    (d) => d.setScreenElementStyle(id, styleId),
  );

  void setElementText(String id, String text, {Object? mergeKey}) =>
      document.apply(
        'Change element',
        (d) => d.setScreenElementText(id, text),
        mergeKey: mergeKey,
      );

  // ----------------------------------------------------------------- styles

  /// Edits style [id] (every element using it changes).
  void editStyle(
    String id,
    ScreenStyle Function(ScreenStyle s) edit, {
    Object? mergeKey,
  }) => document.apply(
    'Change style',
    (d) => d.editScreenStyle(id, edit),
    mergeKey: mergeKey,
  );

  /// Adds a style copied from [fromId] (or the plain button style), named
  /// [name], gives it to the selected element if there is one, deselects the
  /// style picked from the list, and returns its id.
  String addStyle(String name, {String fromId = 'button'}) {
    final id = newId();
    final element = ref.read(selectedScreenElementProvider);
    document.apply('New style', (d) {
      final added = d.duplicateScreenStyle(fromId, id, name);
      return element == null ? added : added.setScreenElementStyle(element, id);
    });
    // The style picked from the list (the copy's source) is let go.
    ref.read(selectedScreenStyleProvider.notifier).select(null);
    return id;
  }

  void renameStyle(String id, String name, {Object? mergeKey}) =>
      document.apply(
        'Rename style',
        (d) => d.renameScreenStyle(id, name),
        mergeKey: mergeKey,
      );

  void removeStyle(String id) {
    document.apply('Delete style', (d) => d.removeScreenStyle(id));
    if (ref.read(selectedScreenStyleProvider) == id) {
      ref.read(selectedScreenStyleProvider.notifier).select(null);
    }
  }
}

/// The app's [ScreenEditor].
@Riverpod(keepAlive: true)
ScreenEditor screenEditor(Ref ref) => ScreenEditor(ref);
