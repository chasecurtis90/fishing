import 'user_profile.dart';

/// Public-facing profile data shown when tapping a feed author.
class PublicUserProfile {
  const PublicUserProfile({
    required this.userId,
    required this.displayName,
    required this.homeWaters,
    required this.favoriteSpecies,
    required this.totalCatchesPosted,
    required this.joinDate,
    this.isPremium = false,
    this.photoUrl,
  });

  final String userId;
  final String displayName;
  final String homeWaters;
  final List<String> favoriteSpecies;
  final int totalCatchesPosted;
  final DateTime joinDate;
  final bool isPremium;
  final String? photoUrl;

  factory PublicUserProfile.fromUserProfile({
    required String userId,
    required UserProfile profile,
    required int totalCatchesPosted,
    String? photoUrl,
  }) {
    return PublicUserProfile(
      userId: userId,
      displayName: profile.name,
      homeWaters: profile.homeWaters,
      favoriteSpecies: profile.targetSpecies,
      totalCatchesPosted: totalCatchesPosted,
      joinDate: profile.createdAt,
      isPremium: profile.isPremium,
      photoUrl: photoUrl,
    );
  }

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  static String formatJoinDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return 'Joined ${months[date.month - 1]} ${date.year}';
  }
}
