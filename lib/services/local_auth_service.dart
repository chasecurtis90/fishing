import '../models/user_profile.dart';
import 'auth_service.dart';

class _RegisteredUser {
  const _RegisteredUser({required this.password, required this.profile});

  final String password;
  final UserProfile profile;
}

class AdminUserEntry {
  const AdminUserEntry({required this.userId, required this.profile});

  final String userId;
  final UserProfile profile;
}

/// In-memory auth stub for platforms without Firebase (e.g. local Linux dev).
class LocalAuthService extends AuthService {
  LocalAuthService() {
    _users['admin@ktt.com'] = _RegisteredUser(
      password: 'admin123',
      profile: UserProfile.v1(
        name: 'KTT Admin',
        email: 'admin@ktt.com',
        isAdmin: true,
      ),
    );
  }

  UserProfile? _currentUser;
  bool _premiumPreview = false;
  final Map<String, _RegisteredUser> _users = {};

  @override
  UserProfile? get currentUser => _currentUser;

  @override
  bool get premiumPreviewEnabled => _premiumPreview;

  @override
  bool get supportsPremiumPreview => true;

  @override
  Future<void> setPremiumPreview(bool enabled) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    _premiumPreview = enabled;
  }

  @override
  String? get currentUserId {
    final email = _currentUser?.email;
    if (email == null) return null;
    return 'local-${email.trim().toLowerCase()}';
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final key = email.trim().toLowerCase();
    final registered = _users[key];
    if (registered == null) {
      throw AuthException('No account found with this email.');
    }
    if (registered.password != password) {
      throw AuthException('Wrong password. Please try again.');
    }

    _currentUser = registered.profile;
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
    await Future<void>.delayed(const Duration(milliseconds: 600));

    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      throw AuthException('Email already in use. Try signing in instead.');
    }

    if (password.length < 6) {
      throw AuthException(
        'Password is too weak. Use at least 6 characters.',
      );
    }

    final profile = UserProfile.fromOnboarding(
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

    _users[key] = _RegisteredUser(password: password, profile: profile);
    _currentUser = profile;
  }

  @override
  Future<bool> restoreSession() async => false;

  @override
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
  }

  /// Resolves a local user id (`local-{email}`) to a stored profile.
  UserProfile? getProfileByUserId(String userId) {
    if (!userId.startsWith('local-')) return null;
    final email = userId.substring('local-'.length);
    return _users[email]?.profile;
  }

  List<AdminUserEntry> get allUsers => _users.entries
      .map(
        (entry) => AdminUserEntry(
          userId: 'local-${entry.key}',
          profile: entry.value.profile,
        ),
      )
      .toList();

  Future<void> updateUserProfileById({
    required String userId,
    bool? isPremium,
    bool? isAdmin,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!userId.startsWith('local-')) {
      throw AuthException('Invalid local user id.');
    }
    final email = userId.substring('local-'.length);
    final registered = _users[email];
    if (registered == null) {
      throw AuthException('User not found.');
    }

    final updated = registered.profile.copyWith(
      premium: isPremium ?? registered.profile.premium,
      isAdmin: isAdmin ?? registered.profile.isAdmin,
    );
    _users[email] = _RegisteredUser(
      password: registered.password,
      profile: updated,
    );
    if (_currentUser?.email.trim().toLowerCase() == email) {
      _currentUser = updated;
    }
  }

  int get registeredUserCount => _users.length;

  int get premiumUserCount =>
      _users.values.where((user) => user.profile.isPremium).length;

  @override
  Future<UserProfile> saveUserProfile(UserProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final key = profile.email.trim().toLowerCase();
    final registered = _users[key];
    if (registered == null) {
      throw AuthException('Unable to save settings for this account.');
    }

    _users[key] = _RegisteredUser(
      password: registered.password,
      profile: profile,
    );
    _currentUser = profile;
    return profile;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final email = _currentUser?.email;
    if (email == null) {
      throw AuthException('You must be signed in to change your password.');
    }
    if (newPassword.length < 6) {
      throw AuthException('Password must be at least 6 characters.');
    }

    final key = email.trim().toLowerCase();
    final registered = _users[key];
    if (registered == null) {
      throw AuthException('Account not found.');
    }
    if (registered.password != currentPassword) {
      throw AuthException('Current password is incorrect.');
    }

    _users[key] = _RegisteredUser(password: newPassword, profile: registered.profile);
  }

  @override
  Future<void> deleteAccount() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final email = _currentUser?.email;
    if (email == null) {
      throw AuthException('No signed-in account to delete.');
    }

    final key = email.trim().toLowerCase();
    _users.remove(key);
    _currentUser = null;
  }
}
