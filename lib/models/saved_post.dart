import 'package:cloud_firestore/cloud_firestore.dart';

/// A bookmarked feed post (`saved_posts` collection).
class SavedPost {
  const SavedPost({
    required this.id,
    required this.userId,
    required this.postId,
    required this.savedAt,
  });

  final String id;
  final String userId;
  final String postId;
  final DateTime savedAt;

  Map<String, dynamic> toFirestoreMap() {
    return {
      'userId': userId,
      'postId': postId,
      'savedAt': FieldValue.serverTimestamp(),
    };
  }

  factory SavedPost.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return SavedPost(
      id: id,
      userId: data['userId'] as String? ?? '',
      postId: data['postId'] as String? ?? '',
      savedAt: _parseSavedAt(data['savedAt']),
    );
  }

  static DateTime _parseSavedAt(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
