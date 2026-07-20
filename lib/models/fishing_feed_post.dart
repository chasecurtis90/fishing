import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_profile.dart';

enum FeedFishingType {
  inshore,
  offshore,
  freshwater;

  String get label => switch (this) {
        FeedFishingType.inshore => 'Inshore',
        FeedFishingType.offshore => 'Offshore',
        FeedFishingType.freshwater => 'Freshwater',
      };

  static FeedFishingType fromString(String value) {
    return FeedFishingType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => FeedFishingType.inshore,
    );
  }
}

class FishingFeedPost {
  const FishingFeedPost({
    required this.id,
    required this.userId,
    required this.userName,
    required this.species,
    required this.bait,
    required this.generalLocation,
    required this.fishingType,
    required this.notes,
    required this.imageUrls,
    required this.createdAt,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByUserIds = const [],
    this.isHidden = false,
    this.isDeleted = false,
    this.reportCount = 0,
  });

  final String id;
  final String userId;
  final String userName;
  final String species;
  final String bait;
  final String generalLocation;
  final FeedFishingType fishingType;
  final String notes;
  final List<String> imageUrls;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
  final List<String> likedByUserIds;
  final bool isHidden;
  final bool isDeleted;
  final int reportCount;

  bool get isVisibleInFeed => !isHidden && !isDeleted;

  bool get needsModeration => reportCount > 0 || isHidden;

  /// Legacy single-image accessor — first URL in [imageUrls].
  String get imageUrl => imageUrls.isNotEmpty ? imageUrls.first : '';

  bool isLikedBy(String userId) => likedByUserIds.contains(userId);

  FishingFeedPost copyWith({
    int? likeCount,
    int? commentCount,
    List<String>? likedByUserIds,
    bool? isHidden,
    bool? isDeleted,
    int? reportCount,
  }) {
    return FishingFeedPost(
      id: id,
      userId: userId,
      userName: userName,
      species: species,
      bait: bait,
      generalLocation: generalLocation,
      fishingType: fishingType,
      notes: notes,
      imageUrls: imageUrls,
      createdAt: createdAt,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedByUserIds: likedByUserIds ?? this.likedByUserIds,
      isHidden: isHidden ?? this.isHidden,
      isDeleted: isDeleted ?? this.isDeleted,
      reportCount: reportCount ?? this.reportCount,
    );
  }

  static const freshwaterSpecies = [
    'Largemouth Bass',
    'Peacock Bass',
    'Bluegill',
    'Crappie',
    'Catfish',
    'Striped Bass',
  ];

  static List<String> get speciesOptions => [
        ...FishingType.inshoreSpecies,
        ...FishingType.offshoreSpecies,
        ...freshwaterSpecies,
      ];

  Map<String, dynamic> toFirestoreMap() {
    return {
      'userId': userId,
      'userName': userName,
      'species': species,
      'bait': bait,
      'generalLocation': generalLocation,
      'fishingType': fishingType.name,
      'notes': notes,
      'imageUrls': imageUrls,
      if (imageUrls.isNotEmpty) 'imageUrl': imageUrls.first,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'likedByUserIds': likedByUserIds,
      'isHidden': isHidden,
      'isDeleted': isDeleted,
      'reportCount': reportCount,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory FishingFeedPost.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return FishingFeedPost(
      id: id,
      userId: data['userId'] as String? ?? '',
      userName: data['userName'] as String? ?? '',
      species: data['species'] as String? ?? '',
      bait: data['bait'] as String? ?? '',
      generalLocation: data['generalLocation'] as String? ?? '',
      fishingType: FeedFishingType.fromString(
        data['fishingType'] as String? ?? FeedFishingType.inshore.name,
      ),
      notes: data['notes'] as String? ?? '',
      imageUrls: _parseImageUrls(data),
      createdAt: _parseCreatedAt(data['createdAt']),
      likeCount: (data['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (data['commentCount'] as num?)?.toInt() ?? 0,
      likedByUserIds: List<String>.from(
        data['likedByUserIds'] as List<dynamic>? ?? const [],
      ),
      isHidden: data['isHidden'] as bool? ?? false,
      isDeleted: data['isDeleted'] as bool? ?? false,
      reportCount: (data['reportCount'] as num?)?.toInt() ?? 0,
    );
  }

  static List<String> _parseImageUrls(Map<String, dynamic> data) {
    final urls = data['imageUrls'];
    if (urls is List) {
      return urls.map((value) => value.toString()).where((u) => u.isNotEmpty).toList();
    }
    final legacy = data['imageUrl'] as String? ?? '';
    if (legacy.isNotEmpty) {
      return [legacy];
    }
    return const [];
  }

  static DateTime _parseCreatedAt(dynamic value) {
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

  static String formatTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) {
      return 'Just now';
    }
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }
    if (difference.inDays == 1) {
      return 'Yesterday';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }
    return '${dateTime.month}/${dateTime.day}/${dateTime.year}';
  }
}
