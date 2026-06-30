import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart'; // For debugPrint

class StorageService {
  // Singleton pattern
  StorageService._privateConstructor();
  static final StorageService instance = StorageService._privateConstructor();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ---------------------------------------------------------------------------
  // UPLOAD ACTIONS
  // ---------------------------------------------------------------------------

  /// Uploads an image to Firebase Storage and returns the Download URL.
  ///
  /// [file]: The actual file object (from image_picker)
  /// [path]: The folder path (e.g., 'menu_items' or 'cook_profiles')
  /// [fileName]: A unique name for the file (usually includes timestamp)
  Future<String> uploadImage({
    required File file,
    required String path,
    required String fileName,
  }) async {
    try {
      // Create the reference: e.g. 'menu_items/12345_burger.jpg'
      final Reference ref = _storage.ref().child('$path/$fileName');

      // Create metadata (optional, but good practice)
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {'picked-file-path': file.path},
      );

      // Start the upload
      final UploadTask uploadTask = ref.putFile(file, metadata);

      // Wait for the upload to complete
      final TaskSnapshot snapshot = await uploadTask;

      // Get the public download URL
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint("Error uploading image: $e");
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE ACTIONS
  // ---------------------------------------------------------------------------

  /// Deletes an image from Storage using its URL.
  /// useful when a Cook deletes a menu item, we should clean up the image too.
  Future<void> deleteImage(String imageUrl) async {
    try {
      // Firebase can find the file reference directly from the HTTP URL
      final Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      debugPrint("Image deleted successfully: $imageUrl");
    } catch (e) {
      debugPrint("Error deleting image: $e");
      // We generally catch this silently because if the image delete fails,
      // it shouldn't crash the app or prevent the menu item from being removed.
    }
  }
}
