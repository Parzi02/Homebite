import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';

class OrderProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService.instance;

  // ---------------------------------------------------------------------------
  // STREAMS
  // ---------------------------------------------------------------------------

  /// Listens to the raw Firestore stream and converts it into a List of FoodOrder objects
  /// This automatically updates whenever a new order comes in or status changes.
  Stream<List<FoodOrder>> get activeOrdersStream {
    return _firestoreService.getIncomingOrdersStream().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return FoodOrder.fromMap(data, doc.id);
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // ACTIONS
  // ---------------------------------------------------------------------------

  /// Accept an order -> Moves state to 'inProgress'
  Future<void> acceptOrder(String orderId) async {
    try {
      await _firestoreService.updateOrderStatus(
        orderId,
        OrderStatus.inProgress.name, // "inProgress"
      );
      // No need to notifyListeners() because the Stream above will
      // automatically emit a new value when Firestore updates.
    } catch (e) {
      debugPrint("Error accepting order: $e");
      rethrow;
    }
  }

  /// Mark as Ready -> Moves state to 'readyForPickup'
  Future<void> markOrderAsReady(String orderId) async {
    try {
      await _firestoreService.updateOrderStatus(
        orderId,
        OrderStatus.readyForPickup.name, // "readyForPickup"
      );
    } catch (e) {
      debugPrint("Error marking ready: $e");
      rethrow;
    }
  }

  /// Reject an order -> Moves state to 'rejected'
  Future<void> rejectOrder(String orderId) async {
    try {
      await _firestoreService.updateOrderStatus(
        orderId,
        OrderStatus.rejected.name, // "rejected"
      );
    } catch (e) {
      debugPrint("Error rejecting order: $e");
      rethrow;
    }
  }

  /// Mark as Completed (Picked up) -> Moves state to 'completed'
  Future<void> completeOrder(String orderId) async {
    try {
      await _firestoreService.updateOrderStatus(
        orderId,
        OrderStatus.completed.name, // "completed"
      );
    } catch (e) {
      debugPrint("Error completing order: $e");
      rethrow;
    }
  }
}
