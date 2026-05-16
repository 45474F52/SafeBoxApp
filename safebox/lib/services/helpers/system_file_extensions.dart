import 'dart:io';

extension CreateDirectoryIfNotExists on Directory {
  Future<Directory> createIfNotExists({bool recursive = false}) async {
    if (await exists()) {
      return this;
    }
    return create(recursive: recursive);
  }
}

extension CreateFileIfNotExists on File {
  Future<File> createIfNotExists({bool recursive = false}) async {
    if (await exists()) {
      return this;
    }
    return create(recursive: recursive);
  }
}