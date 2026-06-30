import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  // Singleton pattern for easy access
  FirestoreService._privateConstructor();
  static final FirestoreService instance =
      FirestoreService._privateConstructor();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ---------------------------------------------------------------------------
  // 1. COOK PROFILE MANAGEMENT
  // ---------------------------------------------------------------------------

  /// Creates a document in the 'cooks' collection when a user signs up.
  /// This is separate from the 'users' collection used by customers.
  Future<void> createCookProfile({
    required User user,
    required String businessName,
    String address = '',
    String phone = '',
    String about = '',
    String imageUrl = '', // Added imageUrl
  }) async {
    try {
      debugPrint("📝 Creating cook profile for UID: ${user.uid}");
      final docRef = _db.collection('cooks').doc(user.uid);

      final snapshot = await docRef.get();
      if (snapshot.exists) {
        debugPrint("⚠️ Cook profile already exists for ${user.uid}");
        return; // Don't overwrite if exists
      }

      await docRef.set({
        'cookId': user.uid,
        'email': user.email,
        'businessName': businessName, // e.g. "Mama's Kitchen"
        'displayName': user.displayName ?? businessName, // Cook Name
        'phone': phone,
        'address': address,
        'about': about,
        'imageUrl': imageUrl, // Added imageUrl
        'isOnline': false, // Default to closed
        'rating': 0.0,
        'orderCount': 0,
        'joinedAt': FieldValue.serverTimestamp(),
        'balance': 0.0, // Earnings
      });
      debugPrint("✅ Cook profile created successfully for ${user.uid}");
    } catch (e) {
      debugPrint("❌ Error creating cook profile: $e");
      rethrow;
    }
  }

  /// Updates the Cook's profile details (Cook Name, About, etc.)
  Future<void> updateCookProfile({
    required String cookName,
    required String about,
    required String businessName,
    required String address, // Added address
    required String phone, // Added phone
    required String imageUrl, // Added imageUrl
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      await _db.collection('cooks').doc(uid).update({
        'displayName': cookName,
        'about': about,
        'businessName': businessName,
        'address': address, // Added address
        'phone': phone, // Added phone
        'imageUrl': imageUrl, // Added imageUrl
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint("✅ Cook profile updated successfully for $uid");
    } catch (e) {
      debugPrint("❌ Error updating cook profile: $e");
      rethrow;
    }
  }

  /// Updates the Cook's "Online/Offline" status
  Future<void> toggleStoreStatus(bool isOpen) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final docRef = _db.collection('cooks').doc(uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      // Create a basic profile if it's missing so the toggle works
      await docRef.set({
        'cookId': uid,
        'email': _auth.currentUser?.email,
        'businessName': 'New Kitchen',
        'isOnline': isOpen,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } else {
      await docRef.update({'isOnline': isOpen});
    }
  }

  /// Get the current cook's profile stream (for real-time updates on Dashboard)
  Stream<DocumentSnapshot> getCookProfileStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db.collection('cooks').doc(uid).snapshots();
  }

  // ---------------------------------------------------------------------------
  // 2. ORDER MANAGEMENT (The "Heart" of the App)
  // ---------------------------------------------------------------------------

  /// Listens to orders specifically assigned to this Cook.
  /// Filters for orders that are NOT 'delivered' or 'cancelled' yet.
  Stream<QuerySnapshot> getIncomingOrdersStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    // ASSUMPTION: The Customer App creates orders in a global 'orders' collection
    // and adds a field 'cookId' to identify who the order is for.
    debugPrint("👨‍🍳 STREAM STARTING: Listening for orders for Cook ID: $uid");
    
    return _db
        .collection('orders')
        .where('cookId', isEqualTo: uid)
        .where('status', whereIn: ['pending', 'inProgress', 'readyForPickup'])
        // .orderBy('orderTime', descending: true) // REMOVED AGAIN to ensure no Index Error blocks us
        .snapshots()
        .handleError((error) {
          debugPrint("🔥 FIRESTORE QUERY ERROR: $error");
          // Check for index error specifically
          if (error.toString().contains('failed-precondition')) {
            debugPrint("⚠️ MISSING INDEX! Look for the URL in the log above ⚠️");
          }
          throw error;
        })
        .map((snapshot) {
          debugPrint("📦 STREAM UPDATE: Found ${snapshot.docs.length} orders for this cook.");
          return snapshot;
        });
  }

  /// Updates the status of an order (e.g., pending -> preparing -> ready)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _db.collection('orders').doc(orderId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // --- NOTIFICATION: Status Update ---
      debugPrint("🔔 Attempting to send notification for Order: $orderId, Status: $newStatus");
      
      // 1. Get the order to find the customerId and details
      final orderDoc = await _db.collection('orders').doc(orderId).get();
      if (orderDoc.exists) {
        final data = orderDoc.data() as Map<String, dynamic>;
        final customerId = data['customerId'];
        // Fallback: If cookId is missing in order, use the current logged-in cook's ID
        final cookId = data['cookId'] ?? _auth.currentUser?.uid;
        final totalAmount = (data['total'] as num?)?.toDouble() ?? 0.0;

        debugPrint("🔔 Order Data Dump: $data");
        debugPrint("🔔 Target Cook ID: $cookId");
        debugPrint("🔔 Total Amount: $totalAmount");
        
        String message = '';
        if (newStatus == 'cooking' || newStatus == 'inProgress') {
          message = 'Your order is being prepared! 🍳';
        } else if (newStatus == 'ready' || newStatus == 'readyForPickup') {
          message = 'Your order is ready! 🍽️';
        } else if (newStatus == 'delivered' || newStatus == 'completed') {
           // Added 'completed' check as well just in case
          message = 'Order delivered. Enjoy your meal! 😋';

          // --- CRITICAL: Update Cook's Balance & Order Count ---
          if (cookId != null) {
            try {
              debugPrint("💰 Executing Balance Update for Cook: $cookId, Adding: $totalAmount");
              await _db.collection('cooks').doc(cookId).update({
                'balance': FieldValue.increment(totalAmount),
                'orderCount': FieldValue.increment(1),
              });
              debugPrint("💰 Balance Update SUCCESS");
            } catch (e) {
              debugPrint("💰 Balance Update FAILED: $e");
            }
          } else {
            debugPrint("💰 Balance Update SKIPPED: cookId is null");
          }
        }

        if (message.isNotEmpty && customerId != null) {
          debugPrint("🔔 Sending Message: $message");
          await _db.collection('notifications').add({
            'userId': customerId,
            'type': 'Order',
            'message': message,
            'timestamp': FieldValue.serverTimestamp(),
            'read': false,
          });
          debugPrint("🔔 Notification Sent Successfully!");
        } else {
           debugPrint("🔔 Notification SKIPPED. Message empty? ${message.isEmpty}, CustomerId null? ${customerId == null}");
        }
      } else {
        debugPrint("🔔 Order Document NOT FOUND: $orderId");
      }
    } catch (e) {
      debugPrint("Error updating order: $e");
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // 3. MENU MANAGEMENT
  // ---------------------------------------------------------------------------

  /// Adds a new food item to the cook's menu
  Future<void> addMenuItem({
    required String name,
    required String description,
    required double price,
    required String imageUrl,
    required String category,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Fetch Cook's Business Name
    final cookDoc = await _db.collection('cooks').doc(uid).get();
    final businessName = cookDoc.data()?['businessName'] ?? 'Home Chef';

    // We store menu items in a sub-collection for better organization:
    // cooks/{cookId}/menu/{itemId}
    await _db.collection('cooks').doc(uid).collection('menu').add({
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'isAvailable': true,
      'createdAt': FieldValue.serverTimestamp(),
      'cookId': uid,
      'cook': businessName,
    });
  }

  /// Updates an existing menu item (Added for Edit functionality)
  Future<void> updateMenuItem({
    required String id,
    required String name,
    required String description,
    required double price,
    required String imageUrl,
    required String category,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('cooks').doc(uid).collection('menu').doc(id).update({
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get the list of menu items
  Stream<QuerySnapshot> getMenuStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('cooks')
        .doc(uid)
        .collection('menu')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Delete a menu item
  Future<void> deleteMenuItem(String itemId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db
        .collection('cooks')
        .doc(uid)
        .collection('menu')
        .doc(itemId)
        .delete();
  }

  /// Toggle if a specific dish is available (sold out or not)
  Future<void> toggleItemAvailability(String itemId, bool isAvailable) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db
        .collection('cooks')
        .doc(uid)
        .collection('menu')
        .doc(itemId)
        .update({'isAvailable': isAvailable});
  }

  // ---------------------------------------------------------------------------
  // 4. REVIEWS MANAGEMENT (NEW)
  // ---------------------------------------------------------------------------

  /// Get the stream of reviews for the current cook
  Stream<QuerySnapshot> getReviewsStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    // Reviews are stored in a subcollection under the cook's profile:
    // cooks/{cookId}/reviews/{reviewId}
    return _db
        .collection('cooks')
        .doc(uid)
        .collection('reviews')
        .orderBy('date', descending: true) // Newest review first
        .snapshots();
  }

  // ---------------------------------------------------------------------------
  // 5. RECIPE MANAGEMENT (NEW)
  // ---------------------------------------------------------------------------

  /// Adds a new recipe to the global 'recipes' collection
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
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Fetch Cook's Business Name
    final cookDoc = await _db.collection('cooks').doc(uid).get();
    final businessName = cookDoc.data()?['businessName'] ?? 'Home Chef';

    await _db.collection('recipes').add({
      'cookId': uid,
      'cookName': businessName,
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'ingredients': ingredients,
      'instructions': instructions,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Updates an existing recipe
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
    await _db.collection('recipes').doc(id).update({
      'title': title,
      'description': description,
      'imageUrl': imageUrl,
      'prepTime': prepTime,
      'cookTime': cookTime,
      'servings': servings,
      'ingredients': ingredients,
      'instructions': instructions,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  // ---------------------------------------------------------------------------
  // 6. ANALYTICS & EARNINGS (NEW)
  // ---------------------------------------------------------------------------

  /// Get ALL orders for this cook (for Analytics)
  Stream<QuerySnapshot> getAllOrdersStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('orders')
        .where('cookId', isEqualTo: uid)
        // .orderBy('orderTime', descending: true) // Removed to avoid index requirement
        .snapshots();
  }

  /// Request a payout (Simulated)
  Future<void> requestPayout(double amount) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // 1. Create Payout Record
    final payoutRef = _db
        .collection('cooks')
        .doc(uid)
        .collection('payouts')
        .doc(); // Auto-ID

    await payoutRef.set({
      'amount': amount,
      'date': FieldValue.serverTimestamp(),
      'status': 'processed', // Auto-approve for demo
      'accountTail': '****', // Mock
    });

    // 2. Deduct from Balance
    await _db.collection('cooks').doc(uid).update({
      'balance': FieldValue.increment(-amount),
    });
  }

  /// Get Payout History
  Stream<QuerySnapshot> getPayoutsStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db
        .collection('cooks')
        .doc(uid)
        .collection('payouts')
        // .orderBy('date', descending: true) // Removed to avoid index requirement
        .snapshots();
  }
}
