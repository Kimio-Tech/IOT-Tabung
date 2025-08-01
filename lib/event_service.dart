import 'package:cloud_firestore/cloud_firestore.dart';

class EventService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a "full" event when tabung is detected as full
  Future<void> recordFullEvent({
    required String tabungId,
    required String userId,
    required double level,
  }) async {
    await _firestore.collection('events').add({
      'tabungId': tabungId,
      'userId': userId,
      'type': 'full',
      'timestamp': FieldValue.serverTimestamp(),
      'level': level,
      'details': 'Tabung has reached ${level.toStringAsFixed(1)}% of capacity',
    });
  }

  /// Create a "shaken" event when tabung is shaken
  Future<void> recordShakenEvent({
    required String tabungId,
    required String userId,
    required String intensity, // 'Low', 'Medium', 'High'
  }) async {
    await _firestore.collection('events').add({
      'tabungId': tabungId,
      'userId': userId,
      'type': 'shaken',
      'timestamp': FieldValue.serverTimestamp(),
      'intensity': intensity,
      'details': 'Tabung was shaken with $intensity intensity',
    });
  }

  /// Get all events for a specific tabung
  Stream<QuerySnapshot> getTabungEvents(String tabungId) {
    return _firestore
        .collection('events')
        .where('tabungId', isEqualTo: tabungId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Get all events of a specific type for a specific tabung
  Stream<QuerySnapshot> getTabungEventsByType(String tabungId, String type) {
    return _firestore
        .collection('events')
        .where('tabungId', isEqualTo: tabungId)
        .where('type', isEqualTo: type)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Get all events for a user
  Stream<QuerySnapshot> getUserEvents(String userId) {
    return _firestore
        .collection('events')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
