import '../models/public_user_profile.dart';

/// Loads public user profiles from the `users` collection.
abstract class UserProfileService {
  Future<PublicUserProfile?> fetchPublicProfile(String userId);

  Stream<PublicUserProfile?> watchPublicProfile(String userId);
}

class UserProfileException implements Exception {
  UserProfileException(this.message);

  final String message;

  @override
  String toString() => message;
}
