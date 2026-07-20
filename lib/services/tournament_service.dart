import '../models/tournament.dart';

class TournamentServiceException implements Exception {
  TournamentServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class TournamentService {
  Stream<List<Tournament>> watchTournaments();

  Future<List<Tournament>> getTournaments();

  Future<Tournament> createTournament(Tournament draft);

  Future<Tournament> updateTournament(Tournament tournament);

  Future<void> deleteTournament(String id);

  Future<Tournament> markTournamentComplete(String id);
}
