import 'package:flutter/material.dart';
import '../models/food_item_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class MenuProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService.instance;
  final StorageService _storage = StorageService.instance;

  // ---------------------------------------------------------------------------
  // STREAMS
  // ---------------------------------------------------------------------------

  /// Listens to the menu collection and converts it into a list of MenuItem objects.
  /// Updates automatically when you add/edit/delete items.
  Stream<List<MenuItem>> get menuStream {
    return _firestore.getMenuStream().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return MenuItem.fromMap(data, doc.id);
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------------------------

  /// Adds a new dish to the database.
  /// Note: The UI is responsible for uploading the image first to get the [imageUrl].
  Future<void> addMenuItem({
    required String name,
    required String description,
    required double price,
    required String category,
    required String imageUrl,
  }) async {
    try {
      await _firestore.addMenuItem(
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
        category: category,
      );
      // No notifyListeners() needed as the stream handles updates
    } catch (e) {
      debugPrint("Error adding menu item: $e");
      rethrow;
    }
  }

  /// Updates an existing dish in the database.
  Future<void> updateMenuItem({
    required String id,
    required String name,
    required String description,
    required double price,
    required String category,
    required String imageUrl,
  }) async {
    try {
      await _firestore.updateMenuItem(
        id: id,
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
        category: category,
      );
    } catch (e) {
      debugPrint("Error updating menu item: $e");
      rethrow;
    }
  }

  /// Toggles the "Available" vs "Sold Out" status
  Future<void> toggleItemAvailability(MenuItem item) async {
    try {
      // Toggle the boolean value
      await _firestore.toggleItemAvailability(item.id, !item.isAvailable);
    } catch (e) {
      debugPrint("Error toggling availability: $e");
      rethrow;
    }
  }

  /// Deletes an item from the database AND removes its image from Storage.
  /// We require the full [MenuItem] object to access the imageUrl for deletion.
  Future<void> deleteMenuItem(MenuItem item) async {
    try {
      // 1. Clean up storage (Delete the image)
      if (item.imageUrl.isNotEmpty) {
        await _storage.deleteImage(item.imageUrl);
      }

      // 2. Remove the document from Firestore
      await _firestore.deleteMenuItem(item.id);
    } catch (e) {
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // RECIPES (NEW)
  // ---------------------------------------------------------------------------

  Future<void> addRecipe({
    required String title,
    required String description,
    required String imageUrl,
    required String prepTime,
    required String cookTime,
    required String servings,
    required List<String> ingredients,
    required List<String> instructions,
  }) async {
    try {
      await _firestore.addRecipe(
        title: title,
        description: description,
        imageUrl: imageUrl,
        prepTime: prepTime,
        cookTime: cookTime,
        servings: servings,
        ingredients: ingredients,
        instructions: instructions,
      );
    } catch (e) {
      debugPrint("Error adding recipe: $e");
      rethrow;
    }
  }

  Future<void> updateRecipe({
    required String id,
    required String title,
    required String description,
    required String imageUrl,
    required String prepTime,
    required String cookTime,
    required String servings,
    required List<String> ingredients,
    required List<String> instructions,
  }) async {
    try {
      await _firestore.updateRecipe(
        id: id,
        title: title,
        description: description,
        imageUrl: imageUrl,
        prepTime: prepTime,
        cookTime: cookTime,
        servings: servings,
        ingredients: ingredients,
        instructions: instructions,
      );
    } catch (e) {
      debugPrint("Error updating recipe: $e");
      rethrow;
    }
  }
}
