// The Windows "open file" dialog with several named file-type filters
// (file_picker offers only one), run on a worker isolate that stays alive.
import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// One entry of the dialog's file-type list: its [name] and the
/// extensions it shows (without the dot); empty shows every file.
typedef FileFilter = ({String name, List<String> extensions});

/// A request to the worker: what to show, and where to send the answer.
typedef _Request = ({
  List<FileFilter> filters,
  int selected,
  bool multiple,
  int parent,
  SendPort reply,
});

/// Shows Windows' file dialog on a worker isolate that's started once and
/// kept: the dialog blocks the thread it runs on, and starting an isolate
/// and COM for every dialog (as file_picker does) adds to the wait before
/// it appears.
class WindowsOpenDialog {
  WindowsOpenDialog._();

  static final instance = WindowsOpenDialog._();

  Future<SendPort>? _worker;

  /// Starts the worker ahead of time, so the first dialog opens sooner.
  void warmUp() => _worker ??= _start();

  /// Asks for files ([multiple]) or one file, offering [filters] with
  /// [selected] (an index into [filters]) picked. An empty list means the
  /// user cancelled.
  Future<List<String>> pick({
    required List<FileFilter> filters,
    int selected = 0,
    bool multiple = true,
  }) async {
    final worker = await (_worker ??= _start());
    final reply = ReceivePort();
    worker.send((
      filters: filters,
      selected: selected,
      multiple: multiple,
      // Modal to the app's window, which is in front while it's clicked.
      parent: GetForegroundWindow().address,
      reply: reply.sendPort,
    ));
    final result = await reply.first;
    reply.close();
    if (result is List<String>) return result;
    throw StateError('File dialog failed: $result');
  }

  static Future<SendPort> _start() async {
    final ready = ReceivePort();
    await Isolate.spawn(_serve, ready.sendPort, debugName: 'file dialogs');
    return await ready.first as SendPort;
  }

  /// The worker: COM is set up once, then each request shows a dialog.
  static void _serve(SendPort ready) {
    final requests = ReceivePort();
    CoInitializeEx(COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    ready.send(requests.sendPort);
    requests.listen((message) {
      final request = message as _Request;
      try {
        request.reply.send(_show(request));
      } on Object catch (e) {
        request.reply.send('$e');
      }
    });
  }

  static List<String> _show(_Request request) => using((arena) {
    final dialog = arena.com<IFileOpenDialog>(FileOpenDialog);
    var options =
        dialog.getOptions() |
        FOS_FORCEFILESYSTEM |
        FOS_FILEMUSTEXIST |
        FOS_NOCHANGEDIR;
    if (request.multiple) options |= FOS_ALLOWMULTISELECT;
    dialog.setOptions(FILEOPENDIALOGOPTIONS(options));

    final filters = request.filters;
    final specs = arena<COMDLG_FILTERSPEC>(filters.length);
    for (var i = 0; i < filters.length; i++) {
      final extensions = filters[i].extensions;
      specs[i]
        ..pszName = arena.pwstr(filters[i].name)
        ..pszSpec = arena.pwstr(
          extensions.isEmpty ? '*.*' : '*.${extensions.join(';*.')}',
        );
    }
    dialog.setFileTypes(filters.length, specs);
    // The dialog counts its file types from 1.
    dialog.setFileTypeIndex(request.selected + 1);

    try {
      dialog.show(
        request.parent == 0
            ? null
            : Pointer.fromAddress(request.parent) as HWND,
      );
    } on WindowsException catch (e) {
      if (e.hr == HRESULT_FROM_WIN32(ERROR_CANCELLED)) return const [];
      rethrow;
    }
    final results = dialog.getResults();
    if (results == null) return const [];
    final items = arena.adopt(results);
    return [
      for (var i = 0; i < items.getCount(); i++)
        if (items.getItemAt(i) case final item?) _path(arena.adopt(item)),
    ];
  });

  static String _path(IShellItem item) {
    final path = item.getDisplayName(SIGDN_FILESYSPATH);
    try {
      return path.toDartString();
    } finally {
      CoTaskMemFree(path);
    }
  }
}
