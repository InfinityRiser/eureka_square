import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/logger.dart';

part 'storage_service.g.dart';

/// Firebase Storage Service - Enterprise-grade file storage
/// Implements Netflix-style media handling with progress tracking
class StorageService {
  final FirebaseStorage _storage;

  StorageService({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

  // ═══════════════════════════════════════════════════════════
  // UPLOAD OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Upload file to Firebase Storage
  /// Returns download URL
  Future<String> uploadFile({
    required File file,
    required String path,
    Function(double progress)? onProgress,
    Map<String, String>? metadata,
  }) async {
    try {
      final ref = _storage.ref(path);

      // Set metadata
      final settableMetadata = SettableMetadata(
        contentType: metadata?['contentType'],
        customMetadata: metadata,
      );

      // Start upload
      final uploadTask = ref.putFile(file, settableMetadata);

      // Listen to progress
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((snapshot) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      // Wait for completion
      final snapshot = await uploadTask;

      // Get download URL
      final downloadUrl = await snapshot.ref.getDownloadURL();

      AppLogger.info('File uploaded: $path');
      return downloadUrl;
    } catch (e) {
      AppLogger.error('Failed to upload file', error: e);
      rethrow;
    }
  }

  /// Upload user profile picture
  Future<String> uploadProfilePicture({
    required String userId,
    required File image,
    Function(double progress)? onProgress,
  }) async {
    final path = 'users/$userId/profile/avatar.jpg';
    return uploadFile(
      file: image,
      path: path,
      onProgress: onProgress,
      metadata: {'contentType': 'image/jpeg', 'userId': userId},
    );
  }

  /// Upload multiple files
  Future<List<String>> uploadMultiple({
    required List<File> files,
    required String basePath,
    Function(int current, int total)? onProgress,
  }) async {
    final urls = <String>[];

    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      final fileName = file.path.split('/').last;
      final path = '$basePath/$fileName';

      final url = await uploadFile(file: file, path: path);
      urls.add(url);

      if (onProgress != null) {
        onProgress(i + 1, files.length);
      }
    }

    return urls;
  }

  // ═══════════════════════════════════════════════════════════
  // DOWNLOAD OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Get download URL for a file
  Future<String> getDownloadURL(String path) async {
    try {
      final ref = _storage.ref(path);
      return await ref.getDownloadURL();
    } catch (e) {
      AppLogger.error('Failed to get download URL', error: e);
      rethrow;
    }
  }

  /// Download file to local path
  Future<File> downloadFile({
    required String storagePath,
    required String localPath,
    Function(double progress)? onProgress,
  }) async {
    try {
      final ref = _storage.ref(storagePath);
      final file = File(localPath);

      // Start download
      final downloadTask = ref.writeToFile(file);

      // Listen to progress
      if (onProgress != null) {
        downloadTask.snapshotEvents.listen((snapshot) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      // Wait for completion
      await downloadTask;

      AppLogger.info('File downloaded: $storagePath');
      return file;
    } catch (e) {
      AppLogger.error('Failed to download file', error: e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // DELETE OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Delete file from storage
  Future<void> deleteFile(String path) async {
    try {
      final ref = _storage.ref(path);
      await ref.delete();
      AppLogger.info('File deleted: $path');
    } catch (e) {
      AppLogger.error('Failed to delete file', error: e);
      rethrow;
    }
  }

  /// Delete folder (all files in folder)
  Future<void> deleteFolder(String folderPath) async {
    try {
      final ref = _storage.ref(folderPath);
      final listResult = await ref.listAll();

      // Delete all files
      for (final item in listResult.items) {
        await item.delete();
      }

      // Recursively delete subfolders
      for (final prefix in listResult.prefixes) {
        await deleteFolder(prefix.fullPath);
      }

      AppLogger.info('Folder deleted: $folderPath');
    } catch (e) {
      AppLogger.error('Failed to delete folder', error: e);
      rethrow;
    }
  }

  /// Delete user profile picture
  Future<void> deleteProfilePicture(String userId) async {
    final path = 'users/$userId/profile/avatar.jpg';
    return deleteFile(path);
  }

  // ═══════════════════════════════════════════════════════════
  // METADATA OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Get file metadata
  Future<FullMetadata> getMetadata(String path) async {
    try {
      final ref = _storage.ref(path);
      return await ref.getMetadata();
    } catch (e) {
      AppLogger.error('Failed to get metadata', error: e);
      rethrow;
    }
  }

  /// Update file metadata
  Future<void> updateMetadata({required String path, required Map<String, String> metadata}) async {
    try {
      final ref = _storage.ref(path);
      final settableMetadata = SettableMetadata(customMetadata: metadata);
      await ref.updateMetadata(settableMetadata);
      AppLogger.info('Metadata updated: $path');
    } catch (e) {
      AppLogger.error('Failed to update metadata', error: e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // LIST OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// List files in a folder
  Future<List<String>> listFiles(String folderPath) async {
    try {
      final ref = _storage.ref(folderPath);
      final listResult = await ref.listAll();

      final files = <String>[];
      for (final item in listResult.items) {
        files.add(item.fullPath);
      }

      return files;
    } catch (e) {
      AppLogger.error('Failed to list files', error: e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // UTILITY METHODS
  // ═══════════════════════════════════════════════════════════

  /// Generate unique filename
  String generateFileName({
    required String userId,
    required String folder,
    required String extension,
  }) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'users/$userId/$folder/${timestamp}_${userId.substring(0, 8)}.$extension';
  }

  /// Get file size in bytes
  Future<int> getFileSize(String path) async {
    final metadata = await getMetadata(path);
    return metadata.size ?? 0;
  }

  /// Check if file exists
  Future<bool> fileExists(String path) async {
    try {
      await getMetadata(path);
      return true;
    } catch (e) {
      return false;
    }
  }
}

/// Provider for StorageService
@Riverpod(keepAlive: true)
StorageService storageService(Ref ref) {
  return StorageService();
}
