import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/tournament.dart';
import 'tournament_service.dart';

class FirebaseTournamentService extends TournamentService {
  FirebaseTournamentService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const _collection = 'tournaments';

  final FirebaseFirestore _firestore;

  @override
  Stream<List<Tournament>> watchTournaments() {
    return _firestore
        .collection(_collection)
        .orderBy('startDate')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Tournament.fromFirestore(
                  id: doc.id,
                  data: doc.data(),
                ),
              )
              .toList(),
        );
  }

  @override
  Future<List<Tournament>> getTournaments() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .orderBy('startDate')
          .get();

      return snapshot.docs
          .map(
            (doc) => Tournament.fromFirestore(
              id: doc.id,
              data: doc.data(),
            ),
          )
          .toList();
    } on FirebaseException catch (error) {
      throw TournamentServiceException(
        error.message ?? 'Unable to load tournaments.',
      );
    }
  }

  @override
  Future<Tournament> createTournament(Tournament draft) async {
    try {
      final docRef = await _firestore.collection(_collection).add(
            draft.toAdminFirestoreMap(),
          );
      return draft.copyWith(
        id: docRef.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } on FirebaseException catch (error) {
      throw TournamentServiceException(
        error.message ?? 'Unable to create tournament.',
      );
    }
  }

  @override
  Future<Tournament> updateTournament(Tournament tournament) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(tournament.id)
          .update(tournament.toAdminUpdateMap());
      return tournament.copyWith(updatedAt: DateTime.now());
    } on FirebaseException catch (error) {
      throw TournamentServiceException(
        error.message ?? 'Unable to update tournament.',
      );
    }
  }

  @override
  Future<void> deleteTournament(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } on FirebaseException catch (error) {
      throw TournamentServiceException(
        error.message ?? 'Unable to delete tournament.',
      );
    }
  }

  @override
  Future<Tournament> markTournamentComplete(String id) async {
    try {
      final docRef = _firestore.collection(_collection).doc(id);
      await docRef.update({
        'status': TournamentStatus.completed.label,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      final snapshot = await docRef.get();
      return Tournament.fromFirestore(
        id: snapshot.id,
        data: snapshot.data() ?? {},
      );
    } on FirebaseException catch (error) {
      throw TournamentServiceException(
        error.message ?? 'Unable to mark tournament complete.',
      );
    }
  }
}
