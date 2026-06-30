import 'package:cloud_firestore/cloud_firestore.dart';

class CookUser {
  final String cookId;
  final String email;
  final String businessName;
  final String displayName;
  final String phone;
  final String address;
  final String about;
  final String imageUrl; // Added imageUrl
  final bool isOnline;
  final double rating;
  final int orderCount;
  final double balance;
  final DateTime joinedAt;

  CookUser({
    required this.cookId,
    required this.email,
    required this.businessName,
    required this.displayName,
    required this.phone,
    required this.address,
    required this.about,
    required this.imageUrl, // Added imageUrl
    required this.isOnline,
    required this.rating,
    required this.orderCount,
    required this.balance,
    required this.joinedAt,
  });

  factory CookUser.fromMap(Map<String, dynamic> map, String id) {
    return CookUser(
      cookId: id,
      email: map['email'] ?? '',
      businessName: map['businessName'] ?? '',
      displayName: map['displayName'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      about: map['about'] ?? '',
      imageUrl: map['imageUrl'] ?? '', // Added imageUrl
      isOnline: map['isOnline'] ?? false,
      rating: (map['rating'] ?? 0.0).toDouble(),
      orderCount: map['orderCount'] ?? 0,
      balance: (map['balance'] ?? 0.0).toDouble(),
      joinedAt: map['joinedAt'] is Timestamp
          ? (map['joinedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cookId': cookId,
      'email': email,
      'businessName': businessName,
      'displayName': displayName,
      'phone': phone,
      'address': address,
      'about': about,
      'imageUrl': imageUrl, // Added imageUrl
      'isOnline': isOnline,
      'rating': rating,
      'orderCount': orderCount,
      'balance': balance,
      'joinedAt': Timestamp.fromDate(joinedAt),
    };
  }
}

class CustomerReview {
  final String customerName;
  final int rating; // 1-5
  final DateTime date;
  final String comment;

  CustomerReview({
    required this.customerName,
    required this.rating,
    required this.date,
    required this.comment,
  });

  factory CustomerReview.fromMap(Map<String, dynamic> map) {
    return CustomerReview(
      customerName: map['customerName'] ?? 'Anonymous',
      rating: (map['rating'] as num?)?.toInt() ?? 5,
      date: map['date'] is Timestamp
          ? (map['date'] as Timestamp).toDate()
          : DateTime.now(),
      comment: map['comment'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'customerName': customerName,
      'rating': rating,
      'date': Timestamp.fromDate(date),
      'comment': comment,
    };
  }
}
