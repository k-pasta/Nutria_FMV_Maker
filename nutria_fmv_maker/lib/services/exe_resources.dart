// Writes a game's icon and name into its program, with the Windows resource
// API (UpdateResource): what Explorer, the taskbar and the window show, and
// where the game keeps its settings.
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:nutria_fmv_maker/core/protocol/game_export.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'exe_resources.g.dart';

/// Makes programs the story's own.
abstract interface class ExeResourceWriter {
  /// Names the program at [exe] after [title], and replaces its icon with
  /// [images] (if there are any); `false` if it couldn't.
  Future<bool> brand(
    String exe, {
    required String title,
    List<IcoImage> images = const [],
  });
}

/// The icon group Flutter's Windows runner uses (`IDI_APP_ICON`).
const _appIconId = 101;

/// The runner's resources are in US English.
const _englishUs = 0x409;

const _rtIcon = 3;
const _rtGroupIcon = 14;
const _rtVersion = 16;
const _loadAsDatafile = 0x2;
const _loadAsImageResource = 0x20;

/// [ExeResourceWriter] on Windows, through kernel32.
class WindowsExeResourceWriter implements ExeResourceWriter {
  const WindowsExeResourceWriter();

  @override
  Future<bool> brand(
    String exe, {
    required String title,
    List<IcoImage> images = const [],
  }) async {
    if (!Platform.isWindows) return false;
    final api = _Kernel32();
    return using((arena) {
      final path = exe.toNativeUtf16(allocator: arena);
      final (language, oldIds) = _currentIcons(api, path);
      final update = api.beginUpdateResource(path, 0);
      if (update == nullptr) return false;
      var ok = true;
      bool write(int type, int id, Uint8List? data, int language) {
        final buffer = data == null ? nullptr : arena<Uint8>(data.length);
        if (data != null) buffer.asTypedList(data.length).setAll(0, data);
        return api.updateResource(
              update,
              _id(type),
              _id(id),
              language,
              buffer.cast(),
              data?.length ?? 0,
            ) !=
            0;
      }

      ok &= write(_rtVersion, 1, versionResource(title), _englishUs);
      if (images.isNotEmpty) {
        // The old images this icon doesn't reuse go; the new ones are 1 to n.
        for (final id in oldIds) {
          if (id > images.length) ok &= write(_rtIcon, id, null, language);
        }
        for (final (i, image) in images.indexed) {
          ok &= write(_rtIcon, i + 1, image.data, language);
        }
        ok &= write(
          _rtGroupIcon,
          _appIconId,
          iconGroupResource(images),
          language,
        );
      }
      // Committed only when every change went in.
      return api.endUpdateResource(update, ok ? 0 : 1) != 0 && ok;
    });
  }

  /// The ids of the images the icon of the program at [exe] lists (to
  /// check a written icon).
  List<int> iconIds(String exe) {
    if (!Platform.isWindows) return const [];
    return using(
      (arena) =>
          _currentIcons(_Kernel32(), exe.toNativeUtf16(allocator: arena)).$2,
    );
  }

  /// The language of the program's icon group and the images it lists.
  (int, List<int>) _currentIcons(_Kernel32 api, Pointer<Utf16> path) {
    final module = api.loadLibraryEx(
      path,
      nullptr,
      _loadAsDatafile | _loadAsImageResource,
    );
    if (module == nullptr) return (_englishUs, const []);
    try {
      for (final language in [_englishUs, 0]) {
        final found = api.findResourceEx(
          module,
          _id(_rtGroupIcon),
          _id(_appIconId),
          language,
        );
        if (found == nullptr) continue;
        final size = api.sizeofResource(module, found);
        final data = api.lockResource(api.loadResource(module, found));
        if (data == nullptr) continue;
        final group = Uint8List.fromList(data.cast<Uint8>().asTypedList(size));
        return (language, iconIdsOfGroup(group));
      }
      return (_englishUs, const []);
    } finally {
      api.freeLibrary(module);
    }
  }

  /// A numbered resource type or name (`MAKEINTRESOURCE`).
  static Pointer<Utf16> _id(int n) => Pointer.fromAddress(n);
}

/// The kernel32 functions used here.
class _Kernel32 {
  _Kernel32() : _lib = DynamicLibrary.open('kernel32.dll');

  final DynamicLibrary _lib;

  late final beginUpdateResource = _lib
      .lookupFunction<
        Pointer Function(Pointer<Utf16>, Int32),
        Pointer Function(Pointer<Utf16>, int)
      >('BeginUpdateResourceW');

  late final updateResource = _lib
      .lookupFunction<
        Int32 Function(
          Pointer,
          Pointer<Utf16>,
          Pointer<Utf16>,
          Uint16,
          Pointer<Void>,
          Uint32,
        ),
        int Function(
          Pointer,
          Pointer<Utf16>,
          Pointer<Utf16>,
          int,
          Pointer<Void>,
          int,
        )
      >('UpdateResourceW');

  late final endUpdateResource = _lib
      .lookupFunction<
        Int32 Function(Pointer, Int32),
        int Function(Pointer, int)
      >('EndUpdateResourceW');

  late final loadLibraryEx = _lib
      .lookupFunction<
        Pointer Function(Pointer<Utf16>, Pointer, Uint32),
        Pointer Function(Pointer<Utf16>, Pointer, int)
      >('LoadLibraryExW');

  late final findResourceEx = _lib
      .lookupFunction<
        Pointer Function(Pointer, Pointer<Utf16>, Pointer<Utf16>, Uint16),
        Pointer Function(Pointer, Pointer<Utf16>, Pointer<Utf16>, int)
      >('FindResourceExW');

  late final sizeofResource = _lib
      .lookupFunction<
        Uint32 Function(Pointer, Pointer),
        int Function(Pointer, Pointer)
      >('SizeofResource');

  late final loadResource = _lib
      .lookupFunction<
        Pointer Function(Pointer, Pointer),
        Pointer Function(Pointer, Pointer)
      >('LoadResource');

  late final lockResource = _lib
      .lookupFunction<Pointer Function(Pointer), Pointer Function(Pointer)>(
        'LockResource',
      );

  late final freeLibrary = _lib
      .lookupFunction<Int32 Function(Pointer), int Function(Pointer)>(
        'FreeLibrary',
      );
}

/// The app's [ExeResourceWriter]. Override in tests.
@Riverpod(keepAlive: true)
ExeResourceWriter exeResourceWriter(Ref ref) =>
    const WindowsExeResourceWriter();
