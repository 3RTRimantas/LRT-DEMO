import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

/// Firebase integracijos: Cloud Firestore (NoSQL debesų duomenų bazė)
/// ir Firebase Analytics įvykiai.
///
/// Demo režimu (be Firebase konfigūracijos) priemonės tampa neaktyvios:
/// metodai nešauna į debesį ir nesukelia klaidų.
class FirestoreService {
  FirestoreService() {
    try {
      _db = FirebaseFirestore.instance;
      _analytics = FirebaseAnalytics.instance;
    } catch (_) {
      _db = null;
      _analytics = null;
    }
  }

  FirebaseFirestore? _db;
  FirebaseAnalytics? _analytics;

  bool get available => _db != null;

  /// Skaitymo sesijos dokumentas rašomas į NoSQL kolekciją `readingSessions`.
  Future<void> logReadingSession({
    required String articleId,
    required String userId,
    required int secondsRead,
  }) async {
    final db = _db;
    if (db == null) return;

    await db.collection('readingSessions').add({
      'articleId': articleId,
      'userId': userId,
      'secondsRead': secondsRead,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _analytics?.logEvent(
      name: 'reading_session',
      parameters: {'article_id': articleId, 'seconds': secondsRead},
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchLatestArticles() {
    final db = _db;
    if (db == null) return Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    return db.collection('articles').orderBy('createdAt', descending: true).limit(50).snapshots();
  }
}
