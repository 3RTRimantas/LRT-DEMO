import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

/// Firebase integracijos: Cloud Firestore (NoSQL debesų duomenų bazė)
/// ir Firebase Analytics įvykiai.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Skaitymo sesijos dokumentas rašomas į NoSQL kolekciją `readingSessions`.
  Future<void> logReadingSession({
    required String articleId,
    required String userId,
    required int secondsRead,
  }) async {
    await _db.collection('readingSessions').add({
      'articleId': articleId,
      'userId': userId,
      'secondsRead': secondsRead,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _analytics.logEvent(
      name: 'reading_session',
      parameters: {'article_id': articleId, 'seconds': secondsRead},
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchLatestArticles() =>
      _db.collection('articles').orderBy('createdAt', descending: true).limit(50).snapshots();
}
