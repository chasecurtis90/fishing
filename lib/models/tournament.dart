import 'package:cloud_firestore/cloud_firestore.dart';

enum TournamentStatus {
  upcoming,
  completed;

  String get label => switch (this) {
        TournamentStatus.upcoming => 'upcoming',
        TournamentStatus.completed => 'completed',
      };

  static TournamentStatus fromString(String? value) {
    return TournamentStatus.values.firstWhere(
      (status) => status.label == value,
      orElse: () => TournamentStatus.upcoming,
    );
  }
}

class Tournament {
  const Tournament({
    required this.id,
    required this.name,
    required this.posterUrl,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.city,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.species,
    required this.fishingType,
    required this.entryFee,
    required this.payout,
    required this.registrationUrl,
    required this.sourceUrl,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.winnerName,
    this.winningCatch,
    this.winningWeightOrLength,
    this.resultsUrl,
    this.adminSource = 'manual',
  });

  final String id;
  final String name;
  final String posterUrl;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final List<String> species;
  final String fishingType;
  final String entryFee;
  final String payout;
  final String registrationUrl;
  final String sourceUrl;
  final TournamentStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? winnerName;
  final String? winningCatch;
  final String? winningWeightOrLength;
  final String? resultsUrl;

  /// Admin-ready source tag for future ingestion pipelines.
  final String adminSource;

  String get locationLabel {
    if (state.isEmpty) return city;
    return '$city, $state';
  }

  String get fullLocationLabel {
    if (country.isEmpty) return locationLabel;
    return '$locationLabel · $country';
  }

  bool get hasResults =>
      winnerName != null &&
      winnerName!.isNotEmpty &&
      (resultsUrl != null && resultsUrl!.isNotEmpty);

  Tournament copyWith({
    String? id,
    String? name,
    String? posterUrl,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    String? city,
    String? state,
    String? country,
    double? latitude,
    double? longitude,
    List<String>? species,
    String? fishingType,
    String? entryFee,
    String? payout,
    String? registrationUrl,
    String? sourceUrl,
    TournamentStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? winnerName,
    String? winningCatch,
    String? winningWeightOrLength,
    String? resultsUrl,
    String? adminSource,
  }) {
    return Tournament(
      id: id ?? this.id,
      name: name ?? this.name,
      posterUrl: posterUrl ?? this.posterUrl,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      species: species ?? this.species,
      fishingType: fishingType ?? this.fishingType,
      entryFee: entryFee ?? this.entryFee,
      payout: payout ?? this.payout,
      registrationUrl: registrationUrl ?? this.registrationUrl,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      winnerName: winnerName ?? this.winnerName,
      winningCatch: winningCatch ?? this.winningCatch,
      winningWeightOrLength:
          winningWeightOrLength ?? this.winningWeightOrLength,
      resultsUrl: resultsUrl ?? this.resultsUrl,
      adminSource: adminSource ?? this.adminSource,
    );
  }

  /// Partial update map for admin edits (preserves createdAt).
  Map<String, dynamic> toAdminUpdateMap() {
    return {
      'name': name,
      'posterUrl': posterUrl,
      'description': description,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'city': city,
      'state': state,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'species': species,
      'fishingType': fishingType,
      'entryFee': entryFee,
      'payout': payout,
      'registrationUrl': registrationUrl,
      'sourceUrl': sourceUrl,
      'status': status.label,
      'updatedAt': FieldValue.serverTimestamp(),
      'winnerName': winnerName,
      'winningCatch': winningCatch,
      'winningWeightOrLength': winningWeightOrLength,
      'resultsUrl': resultsUrl,
      'adminSource': adminSource,
    };
  }

  factory Tournament.fromFirestore({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return Tournament(
      id: id,
      name: data['name'] as String? ?? '',
      posterUrl: data['posterUrl'] as String? ?? '',
      description: data['description'] as String? ?? '',
      startDate: _parseDate(data['startDate']),
      endDate: _parseDate(data['endDate']),
      city: data['city'] as String? ?? '',
      state: data['state'] as String? ?? '',
      country: data['country'] as String? ?? 'USA',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      species: _parseStringList(data['species']),
      fishingType: data['fishingType'] as String? ?? 'both',
      entryFee: data['entryFee'] as String? ?? '',
      payout: data['payout'] as String? ?? '',
      registrationUrl: data['registrationUrl'] as String? ?? '',
      sourceUrl: data['sourceUrl'] as String? ?? '',
      status: TournamentStatus.fromString(data['status'] as String?),
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
      winnerName: data['winnerName'] as String?,
      winningCatch: data['winningCatch'] as String?,
      winningWeightOrLength: data['winningWeightOrLength'] as String?,
      resultsUrl: data['resultsUrl'] as String?,
      adminSource: data['adminSource'] as String? ?? 'manual',
    );
  }

  /// Admin-ready Firestore write shape for future tournament management.
  Map<String, dynamic> toAdminFirestoreMap() {
    return {
      'name': name,
      'posterUrl': posterUrl,
      'description': description,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'city': city,
      'state': state,
      'country': country,
      'latitude': latitude,
      'longitude': longitude,
      'species': species,
      'fishingType': fishingType,
      'entryFee': entryFee,
      'payout': payout,
      'registrationUrl': registrationUrl,
      'sourceUrl': sourceUrl,
      'status': status.label,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'winnerName': winnerName,
      'winningCatch': winningCatch,
      'winningWeightOrLength': winningWeightOrLength,
      'resultsUrl': resultsUrl,
      'adminSource': adminSource,
    };
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    if (value is String && value.isNotEmpty) {
      return value.split(',').map((item) => item.trim()).toList();
    }
    return const [];
  }

  static DateTime _parseDate(dynamic value) {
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

  static String formatDateRange(DateTime start, DateTime end) {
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
    final sameDay =
        start.year == end.year && start.month == end.month && start.day == end.day;
    if (sameDay) {
      return '${months[start.month - 1]} ${start.day}, ${start.year}';
    }
    if (start.year == end.year && start.month == end.month) {
      return '${months[start.month - 1]} ${start.day}–${end.day}, ${start.year}';
    }
    return '${months[start.month - 1]} ${start.day}, ${start.year} – '
        '${months[end.month - 1]} ${end.day}, ${end.year}';
  }
}
