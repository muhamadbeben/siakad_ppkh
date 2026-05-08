import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  // CRUD Generic
  static Future<String> addDocument(String collection, Map<String, dynamic> data) async {
    final ref = await _db.collection(collection).add(data);
    return ref.id;
  }

  static Future<void> setDocument(String collection, String id, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(id).set(data);
  }

  static Future<void> updateDocument(String collection, String id, Map<String, dynamic> data) async {
    await _db.collection(collection).doc(id).update(data);
  }

  static Future<void> deleteDocument(String collection, String id) async {
    await _db.collection(collection).doc(id).delete();
  }

  static Future<DocumentSnapshot> getDocument(String collection, String id) async {
    return await _db.collection(collection).doc(id).get();
  }

  static Stream<QuerySnapshot> getCollection(
    String collection, {
    List<List<dynamic>>? whereConditions,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query query = _db.collection(collection);

    if (whereConditions != null) {
      for (final condition in whereConditions) {
        if (condition.length == 3) {
          query = query.where(condition[0] as String, isEqualTo: condition[2]);
        }
      }
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots();
  }

  static Future<QuerySnapshot> getCollectionOnce(
    String collection, {
    Map<String, dynamic>? whereEqual,
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    Query query = _db.collection(collection);

    if (whereEqual != null) {
      whereEqual.forEach((field, value) {
        query = query.where(field, isEqualTo: value);
      });
    }

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return await query.get();
  }

  // Batch write
  static Future<void> batchWrite(List<Map<String, dynamic>> operations) async {
    final batch = _db.batch();
    for (final op in operations) {
      final ref = _db.collection(op['collection']).doc(op['id']);
      if (op['type'] == 'set') {
        batch.set(ref, op['data']);
      } else if (op['type'] == 'update') {
        batch.update(ref, op['data']);
      } else if (op['type'] == 'delete') {
        batch.delete(ref);
      }
    }
    await batch.commit();
  }

  // Count documents
  static Future<int> countDocuments(String collection, {Map<String, dynamic>? whereEqual}) async {
    Query query = _db.collection(collection);
    if (whereEqual != null) {
      whereEqual.forEach((field, value) {
        query = query.where(field, isEqualTo: value);
      });
    }
    final snap = await query.count().get();
    return snap.count ?? 0;
  }
}
