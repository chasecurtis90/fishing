import 'dart:async';

import '../models/tournament.dart';
import 'tournament_service.dart';

/// Realistic Florida tournament sample data for Linux dev.
class LocalTournamentService extends TournamentService {
  LocalTournamentService() {
    _tournaments.addAll(_defaultSampleTournaments);
  }

  final List<Tournament> _tournaments = [];
  final StreamController<List<Tournament>> _controller =
      StreamController<List<Tournament>>.broadcast();

  static final List<Tournament> _defaultSampleTournaments = [
    Tournament(
      id: 'local-fp-kingfish-2026',
      name: 'Fort Pierce Kingfish Classic',
      posterUrl: '',
      description:
          'Treasure Coast offshore kingfish tournament launching from Fort Pierce Inlet. '
          'Teams of up to four anglers compete for daily and overall prizes on live bait and trolling divisions.',
      startDate: DateTime(2026, 7, 19),
      endDate: DateTime(2026, 7, 19),
      city: 'Fort Pierce',
      state: 'FL',
      country: 'USA',
      latitude: 27.4467,
      longitude: -80.3256,
      species: ['Kingfish', 'Cobia'],
      fishingType: 'offshore',
      entryFee: '\$350 per boat',
      payout: '\$25,000 guaranteed',
      registrationUrl: 'https://example.com/fort-pierce-kingfish/register',
      sourceUrl: 'https://example.com/fort-pierce-kingfish',
      status: TournamentStatus.upcoming,
      createdAt: DateTime(2026, 5, 1),
      updatedAt: DateTime(2026, 7, 1),
      adminSource: 'manual',
    ),
    Tournament(
      id: 'local-stuart-sailfish-2026',
      name: 'Stuart Sailfish Open',
      posterUrl: '',
      description:
          'Premier sailfish release tournament along the Treasure Coast with live bait and kite divisions.',
      startDate: DateTime(2026, 8, 5),
      endDate: DateTime(2026, 8, 6),
      city: 'Stuart',
      state: 'FL',
      country: 'USA',
      latitude: 27.1975,
      longitude: -80.2528,
      species: ['Sailfish', 'Kingfish'],
      fishingType: 'offshore',
      entryFee: '\$500 per boat',
      payout: '\$40,000 total',
      registrationUrl: 'https://example.com/stuart-sailfish/register',
      sourceUrl: 'https://example.com/stuart-sailfish',
      status: TournamentStatus.upcoming,
      createdAt: DateTime(2026, 5, 10),
      updatedAt: DateTime(2026, 7, 5),
      adminSource: 'manual',
    ),
    Tournament(
      id: 'local-vero-redfish-2026',
      name: 'Vero Beach Redfish Rodeo',
      posterUrl: '',
      description:
          'Inshore redfish and trout team event across the Indian River Lagoon with photo release scoring.',
      startDate: DateTime(2026, 8, 22),
      endDate: DateTime(2026, 8, 22),
      city: 'Vero Beach',
      state: 'FL',
      country: 'USA',
      latitude: 27.6386,
      longitude: -80.3973,
      species: ['Redfish', 'Spotted Seatrout'],
      fishingType: 'inshore',
      entryFee: '\$150 per angler',
      payout: '\$8,000 total',
      registrationUrl: 'https://example.com/vero-redfish/register',
      sourceUrl: 'https://example.com/vero-redfish',
      status: TournamentStatus.upcoming,
      createdAt: DateTime(2026, 6, 1),
      updatedAt: DateTime(2026, 7, 8),
      adminSource: 'manual',
    ),
    Tournament(
      id: 'local-orlando-bass-2026',
      name: 'Central Florida Bass Bash',
      posterUrl: '',
      description:
          'Freshwater largemouth tournament on the St. Johns chain with five-fish limit weigh-in.',
      startDate: DateTime(2026, 9, 12),
      endDate: DateTime(2026, 9, 12),
      city: 'Sanford',
      state: 'FL',
      country: 'USA',
      latitude: 28.8029,
      longitude: -81.2695,
      species: ['Largemouth Bass'],
      fishingType: 'freshwater',
      entryFee: '\$200 per boat',
      payout: '\$12,000 total',
      registrationUrl: 'https://example.com/bass-bash/register',
      sourceUrl: 'https://example.com/bass-bash',
      status: TournamentStatus.upcoming,
      createdAt: DateTime(2026, 6, 15),
      updatedAt: DateTime(2026, 7, 10),
      adminSource: 'manual',
    ),
    Tournament(
      id: 'local-miami-wahoo-2026',
      name: 'Miami Wahoo Invitational',
      posterUrl: '',
      description:
          'South Florida bluewater wahoo tournament with overnight fishing allowed in approved zones.',
      startDate: DateTime(2026, 10, 3),
      endDate: DateTime(2026, 10, 4),
      city: 'Miami',
      state: 'FL',
      country: 'USA',
      latitude: 25.7617,
      longitude: -80.1918,
      species: ['Wahoo', 'Mahi'],
      fishingType: 'offshore',
      entryFee: '\$750 per boat',
      payout: '\$60,000 total',
      registrationUrl: 'https://example.com/miami-wahoo/register',
      sourceUrl: 'https://example.com/miami-wahoo',
      status: TournamentStatus.upcoming,
      createdAt: DateTime(2026, 6, 20),
      updatedAt: DateTime(2026, 7, 12),
      adminSource: 'manual',
    ),
    Tournament(
      id: 'local-sebastian-slam-2026',
      name: 'Sebastian Inshore Slam',
      posterUrl: '',
      description:
          'Completed inshore slam targeting snook, redfish, and trout around Sebastian Inlet.',
      startDate: DateTime(2026, 6, 7),
      endDate: DateTime(2026, 6, 7),
      city: 'Sebastian',
      state: 'FL',
      country: 'USA',
      latitude: 27.8164,
      longitude: -80.4706,
      species: ['Snook', 'Redfish', 'Spotted Seatrout'],
      fishingType: 'inshore',
      entryFee: '\$125 per angler',
      payout: '\$6,500 total',
      registrationUrl: '',
      sourceUrl: 'https://example.com/sebastian-slam',
      status: TournamentStatus.completed,
      createdAt: DateTime(2026, 4, 1),
      updatedAt: DateTime(2026, 6, 8),
      winnerName: 'Capt. Mike Torres',
      winningCatch: 'Snook · Redfish · Trout slam',
      winningWeightOrLength: '28.4 lb combined',
      resultsUrl: 'https://example.com/sebastian-slam/results',
      adminSource: 'manual',
    ),
    Tournament(
      id: 'local-jax-offshore-2026',
      name: 'Jacksonville Offshore Challenge',
      posterUrl: '',
      description:
          'Completed northeast Florida offshore tournament with kingfish and cobia divisions.',
      startDate: DateTime(2026, 5, 17),
      endDate: DateTime(2026, 5, 18),
      city: 'Jacksonville',
      state: 'FL',
      country: 'USA',
      latitude: 30.3322,
      longitude: -81.6557,
      species: ['Kingfish', 'Cobia'],
      fishingType: 'offshore',
      entryFee: '\$400 per boat',
      payout: '\$18,000 total',
      registrationUrl: '',
      sourceUrl: 'https://example.com/jax-offshore',
      status: TournamentStatus.completed,
      createdAt: DateTime(2026, 3, 1),
      updatedAt: DateTime(2026, 5, 19),
      adminSource: 'manual',
    ),
  ];

  int get totalCount => _tournaments.length;

  int get activeCount =>
      _tournaments.where((t) => t.status == TournamentStatus.upcoming).length;

  void resetToSampleData() {
    _tournaments
      ..clear()
      ..addAll(_defaultSampleTournaments.map((t) => t.copyWith()));
    _emit();
  }

  void clearAll() {
    _tournaments.clear();
    _emit();
  }

  void seedSampleDataIfEmpty() {
    if (_tournaments.isNotEmpty) return;
    resetToSampleData();
  }

  @override
  Stream<List<Tournament>> watchTournaments() {
    Future<void>.microtask(_emit);
    return _controller.stream;
  }

  @override
  Future<List<Tournament>> getTournaments() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return List<Tournament>.from(_tournaments);
  }

  @override
  Future<Tournament> createTournament(Tournament draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final tournament = draft.copyWith(
      id: 'local-tournament-${DateTime.now().microsecondsSinceEpoch}',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _tournaments.add(tournament);
    _tournaments.sort((a, b) => a.startDate.compareTo(b.startDate));
    _emit();
    return tournament;
  }

  @override
  Future<Tournament> updateTournament(Tournament tournament) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final index = _tournaments.indexWhere((item) => item.id == tournament.id);
    if (index == -1) {
      throw TournamentServiceException('Tournament not found.');
    }
    final updated = tournament.copyWith(updatedAt: DateTime.now());
    _tournaments[index] = updated;
    _tournaments.sort((a, b) => a.startDate.compareTo(b.startDate));
    _emit();
    return updated;
  }

  @override
  Future<void> deleteTournament(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _tournaments.removeWhere((item) => item.id == id);
    _emit();
  }

  @override
  Future<Tournament> markTournamentComplete(String id) async {
    final index = _tournaments.indexWhere((item) => item.id == id);
    if (index == -1) {
      throw TournamentServiceException('Tournament not found.');
    }
    final updated = _tournaments[index].copyWith(
      status: TournamentStatus.completed,
      updatedAt: DateTime.now(),
    );
    _tournaments[index] = updated;
    _emit();
    return updated;
  }

  void _emit() {
    if (_controller.isClosed) return;
    _controller.add(List<Tournament>.from(_tournaments));
  }

  void dispose() {
    _controller.close();
  }
}
