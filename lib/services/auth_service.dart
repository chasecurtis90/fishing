import '../models/user_profile.dart';

/// Thrown when auth fails (unknown email, wrong password, etc.).
class AuthException implements Exception {
  AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Shared auth contract for Firebase and local stub implementations.
abstract class AuthService {
  UserProfile? get currentUser;

  String? get currentUserId;

  bool get isLoggedIn => currentUser != null;

  /// True when the user has premium access via profile or dev preview.
  bool get hasPremiumAccess =>
      premiumPreviewEnabled || (currentUser?.isPremium ?? false);

  /// Linux-only developer preview of premium features.
  bool get premiumPreviewEnabled;

  bool get supportsPremiumPreview;

  Future<void> setPremiumPreview(bool enabled);

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String county,
    required String city,
    required String state,
    required double latitude,
    required double longitude,
    required double searchRadius,
    required FishingType fishingType,
    required List<String> targetSpecies,
  });

  Future<void> signOut();

  /// Restores a persisted auth session when supported (Firebase).
  Future<bool> restoreSession();

  /// Saves profile fields and preferences to Firestore / local store.
  Future<UserProfile> saveUserProfile(UserProfile profile);

  /// Updates the account password (Firebase) or local stub password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Permanently deletes the signed-in account.
  Future<void> deleteAccount();
}
