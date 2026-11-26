// Reads downloaded media from the app's storage directory. Bundled assets
// start with `assets/` and are read from the asset bundle instead.
export 'local_file_reader_stub.dart' if (dart.library.io) 'local_file_reader_io.dart';

/// True for paths of downloaded files (not bundled assets).
bool isLocalFilePath(String path) => !path.startsWith('assets/');
