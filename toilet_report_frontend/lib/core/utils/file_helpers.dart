import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

/// Converts an [XFile] to a Dio [MultipartFile] in a cross-platform friendly way.
/// On Web, this reads the file as bytes. On other platforms, it uploads using the file path.
Future<MultipartFile> multipartFileFromXFile(XFile file) async {
  if (kIsWeb) {
    final bytes = await file.readAsBytes();
    return MultipartFile.fromBytes(
      bytes,
      filename: file.name,
    );
  } else {
    return await MultipartFile.fromFile(
      file.path,
      filename: file.name,
    );
  }
}
