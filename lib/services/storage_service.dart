import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageUploadException implements Exception {
  const StorageUploadException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  FirebaseStorage get _storage => FirebaseStorage.instance;

  Future<List<String>> pickAndUploadImages({
    required String userId,
    required String folder,
    bool allowMultiple = false,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: allowMultiple,
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return const <String>[];
    }

    final uploadedUrls = <String>[];
    for (final file in result.files) {
      final bytes = await _readPickedFileBytes(file);
      if (bytes == null || bytes.isEmpty) {
        throw const StorageUploadException(
          'Unable to read the selected image.',
        );
      }

      final downloadUrl = await _uploadBytes(
        userId: userId,
        folder: folder,
        fileName: file.name,
        bytes: bytes,
        extension: file.extension,
        fallbackExtension: 'jpg',
        contentType: 'image',
      );
      uploadedUrls.add(downloadUrl);
    }

    return List<String>.unmodifiable(uploadedUrls);
  }

  Future<String?> pickAndUploadPdf({
    required String userId,
    required String folder,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      allowMultiple: false,
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return null;
    }

    final file = result.files.single;
    final bytes = await _readPickedFileBytes(file);
    if (bytes == null || bytes.isEmpty) {
      throw const StorageUploadException(
        'Unable to read the selected file.',
      );
    }

    return _uploadBytes(
      userId: userId,
      folder: folder,
      fileName: file.name,
      bytes: bytes,
      extension: file.extension,
      fallbackExtension: 'pdf',
      contentType: 'application/pdf',
    );
  }

  Future<void> deleteFileByUrl(String fileUrl) async {
    final normalizedUrl = fileUrl.trim();
    if (normalizedUrl.isEmpty) {
      return;
    }

    await _storage.refFromURL(normalizedUrl).delete();
  }

  Future<String> _uploadBytes({
    required String userId,
    required String folder,
    required String fileName,
    required Uint8List bytes,
    required String fallbackExtension,
    required String contentType,
    String? extension,
  }) async {
    final safeExtension = (extension ?? _extensionFromFileName(fileName))
        .toLowerCase()
        .replaceAll('.', '');
    final normalizedExtension = safeExtension.isEmpty
        ? fallbackExtension
        : safeExtension;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final baseName = fileName.replaceAll(RegExp(r'\.[^.]+$'), '');
    final objectPath =
        '$folder/$userId/${timestamp}_$baseName.$normalizedExtension';
    final ref = _storage.ref().child(objectPath);

    final metadata = SettableMetadata(
      contentType: contentType == 'application/pdf'
          ? contentType
          : '$contentType/$normalizedExtension',
    );

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  Future<Uint8List?> _readPickedFileBytes(PlatformFile file) async {
    if (file.bytes != null && file.bytes!.isNotEmpty) {
      return file.bytes!;
    }

    if (!kIsWeb) {
      final path = file.path;
      if (path != null && path.isNotEmpty) {
        final pickedFile = File(path);
        if (await pickedFile.exists()) {
          return pickedFile.readAsBytes();
        }
      }
    }

    return null;
  }

  String _extensionFromFileName(String fileName) {
    final segments = fileName.split('.');
    if (segments.length < 2) {
      return '';
    }
    return segments.last;
  }
}
