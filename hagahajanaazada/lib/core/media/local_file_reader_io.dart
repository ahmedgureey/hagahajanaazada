import 'dart:io';

Future<String> readLocalTextFile(String path) => File(path).readAsString();
