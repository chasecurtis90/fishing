import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';
import 'auth_service.dart';

class FirebaseAuthService extends AuthService {
  FirebaseAuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _auth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  static const _usersCollection = 'users';

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserProfile? _currentUser;

  @override
  UserProfile? get currentUser => _currentUser;

  @override
  String? get currentUserId => _auth.currentUser?.uid;

  @override
  bool get premiumPreviewEnabled => false;

  @override
  bool get supportsPremiumPreview => false;

  @override
  Future<void> setPremiumPreview(bool enabled) async {}

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) {
        throw AuthException('Sign in failed. Please try again.');
      }

      final profile = await _loadProfile(uid);
      if (profile == null) {
        await _auth.signOut();
        throw AuthException(
          'Profile not found for this account. Please complete registration.',
        );
      }

      _currentUser = profile;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForAuthError(error));
    } on FirebaseException catch (error) {
      throw AuthException(error.message ?? 'Unable to load your profile.');
    }
  }

  @override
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
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) {
        throw AuthException('Registration failed. Please try again.');
      }

      await credential.user?.updateDisplayName(name);

      await _firestore.collection(_usersCollection).doc(uid).set(
            UserProfile.toFirestoreDataFromOnboarding(
              uid: uid,
              email: email.trim(),
              displayName: name,
              county: county,
              city: city,
              state: state,
              latitude: latitude,
              longitude: longitude,
              searchRadius: searchRadius,
              fishingType: fishingType,
              targetSpecies: targetSpecies,
            ),
          );

      _currentUser = UserProfile.fromOnboarding(
        name: name,
        email: email.trim(),
        county: county,
        city: city,
        state: state,
        latitude: latitude,
        longitude: longitude,
        searchRadius: searchRadius,
        fishingType: fishingType,
        targetSpecies: targetSpecies,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForAuthError(error));
    } on FirebaseException catch (error) {
      throw AuthException(error.message ?? 'Unable to save your profile.');
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
  }

  @override
  Future<bool> restoreSession() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return false;

    try {
      final profile = await _loadProfile(firebaseUser.uid);
      if (profile == null) {
        await _auth.signOut();
        return false;
      }
      _currentUser = profile;
      return true;
    } on FirebaseException {
      await _auth.signOut();
      return false;
    }
  }

  Future<UserProfile?> _loadProfile(String uid) async {
    final snapshot =
        await _firestore.collection(_usersCollection).doc(uid).get();

    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }

    return UserProfile.fromMap(data);
  }

  @override
  Future<UserProfile> saveUserProfile(UserProfile profile) async {
    final uid = currentUserId;
    if (uid == null) {
      throw AuthException('You must be signed in to save settings.');
    }

    try {
      await _firestore.collection(_usersCollection).doc(uid).set(
            profile.toFirestoreSettingsMap(),
            SetOptions(merge: true),
          );

      if (_auth.currentUser != null && profile.name != _auth.currentUser!.displayName) {
        await _auth.currentUser!.updateDisplayName(profile.name);
      }

      _currentUser = profile;
      return profile;
    } on FirebaseException catch (error) {
      throw AuthException(error.message ?? 'Unable to save your settings.');
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw AuthException('You must be signed in to change your password.');
    }
    if (newPassword.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }

    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForAuthError(error));
    }
  }

  @override
  Future<void> deleteAccount() async {
    final uid = currentUserId;
    final user = _auth.currentUser;
    if (uid == null || user == null) {
      throw AuthException('No signed-in account to delete.');
    }

    try {
      await _firestore.collection(_usersCollection).doc(uid).delete();
      await user.delete();
      _currentUser = null;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageForAuthError(error));
    } on FirebaseException catch (error) {
      throw AuthException(error.message ?? 'Unable to delete your account.');
    }
  }

  String _messageForAuthError(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'Please enter a valid email address.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' => 'No account found with this email.',
      'wrong-password' => 'Wrong password. Please try again.',
      'invalid-credential' => 'Wrong password. Please try again.',
      'email-already-in-use' => 'Email already in use. Try signing in instead.',
      'weak-password' =>
        'Password is too weak. Use at least 6 characters.',
      'too-many-requests' => 'Too many attempts. Try again later.',
      'network-request-failed' =>
        'Network error. Check your connection and try again.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
}
