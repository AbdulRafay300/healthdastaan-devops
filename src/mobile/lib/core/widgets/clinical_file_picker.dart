import 'dart:typed_data';

import 'package:android_file_picker/android_file_picker.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:healthdastaan/core/error/app_exception.dart';

class ClinicalFile {
  const ClinicalFile(this.name, this.bytes, this.mimeType);

  factory ClinicalFile.validated(String name, Uint8List bytes) {
    if (bytes.length < 4 || bytes.length > maxBytes) throw _invalid;
    final extension = name.split('.').last.toLowerCase();
    final signature = switch (extension) {
      'pdf' => [0x25, 0x50, 0x44, 0x46],
      'jpg' || 'jpeg' => [0xff, 0xd8, 0xff],
      'png' => [0x89, 0x50, 0x4e, 0x47],
      _ => throw _invalid,
    };
    for (var i = 0; i < signature.length; i++) {
      if (bytes[i] != signature[i]) throw _invalid;
    }
    return ClinicalFile(name, bytes, mimeFor(name));
  }

  final String name;
  final Uint8List bytes;
  final String mimeType;
  static const int maxBytes = 5 * 1024 * 1024;
  static const _reader = MethodChannel('com.healthdastaan.app/clinical_file');

  static Future<ClinicalFile?> pick() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      final file = await _reader.invokeMapMethod<String, Object?>('pick');
      if (file == null) return null;
      return ClinicalFile.validated(
        file['name']! as String,
        file['bytes']! as Uint8List,
      );
    }
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpeg', 'jpg', 'png'],
      androidOptions: const FilePickerAndroidOptions(
        safOptions: AndroidSAFOptions(copyToCache: false, persistGrant: false),
      ),
    );
    if (file == null) return null;
    final length = await file.length();
    if (length != null && length > maxBytes) throw _invalid;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final bytes = await _reader.invokeMethod<Uint8List>(
        'read',
        file.uri.toString(),
      );
      if (bytes == null) throw _invalid;
      return ClinicalFile.validated(file.name, bytes);
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      if (bytes.length + chunk.length > maxBytes) throw _invalid;
      bytes.add(chunk);
    }
    return ClinicalFile.validated(file.name, bytes.takeBytes());
  }

  static const _invalid = ApiException(
    message: 'Select a PDF, JPEG, or PNG file up to 5 MiB.',
    errorCode: 'BAD_REQUEST',
  );

  static String mimeFor(String name) =>
      switch (name.split('.').last.toLowerCase()) {
        'pdf' => 'application/pdf',
        'jpg' || 'jpeg' => 'image/jpeg',
        'png' => 'image/png',
        _ => throw _invalid,
      };

  MultipartFile toMultipart() => MultipartFile.fromBytes(
    bytes,
    filename: name,
    contentType: DioMediaType.parse(mimeType),
  );
}
