class FishingLocation {
  const FishingLocation({
    required this.city,
    required this.county,
    required this.state,
    required this.latitude,
    required this.longitude,
  });

  final String city;
  final String county;
  final String state;
  final double latitude;
  final double longitude;

  String get displayLabel => '$city, $state';

  String get subtitle => '$county County';

  String get searchText =>
      '$city $county $state'.toLowerCase();

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return searchText.contains(normalized);
  }
}
