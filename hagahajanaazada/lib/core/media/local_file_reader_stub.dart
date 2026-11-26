/// Web builds use bundled assets only.
Future<String> readLocalTextFile(String path) =>
    Future.error(UnsupportedError('Local files are not available on this platform'));
