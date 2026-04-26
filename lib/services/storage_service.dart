import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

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
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        throw const StorageUploadException(
          'Unable to read the selected image.',
        );
      }

      final downloadUrl = await _uploadImageBytes(
        userId: userId,
        folder: folder,
        fileName: file.name,
        bytes: bytes,
        extension: file.extension,
      );
      uploadedUrls.add(downloadUrl);
    }

    return List<String>.unmodifiable(uploadedUrls);
  }

  Future<String> _uploadImageBytes({
    required String userId,
    required String folder,
    required String fileName,
    required Uint8List bytes,
    String? extension,
  }) async {
    final safeExtension = (extension ?? _extensionFromFileName(fileName))
        .toLowerCase()
        .replaceAll('.', '');
    final normalizedExtension =
        safeExtension.isEmpty ? 'jpg' : safeExtension;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final baseName = fileName.replaceAll(RegExp(r'\.[^.]+$'), '');
    final objectPath =
        '$folder/$userId/${timestamp}_$baseName.$normalizedExtension';
    final ref = _storage.ref().child(objectPath);

    final metadata = SettableMetadata(
      contentType: 'image/$normalizedExtension',
    );

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  String _extensionFromFileName(String fileName) {
    final segments = fileName.split('.');
    if (segments.length < 2) {
      return '';
    }
    return segments.last;
  }
}
