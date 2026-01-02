import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/logger.dart';

part 'firestore_service.g.dart';

/// Firestore Service - Enterprise-grade database operations
/// Implements Netflix-style offline-first with real-time sync
class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance {
    // Enable offline persistence
    _firestore.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
  }

  // ═══════════════════════════════════════════════════════════
  // USER OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Get user document reference
  DocumentReference<Map<String, dynamic>> userDoc(String userId) {
    return _firestore.collection('users').doc(userId);
  }

  /// Create or update user profile
  Future<void> setUserProfile({
    required String userId,
    required Map<String, dynamic> userData,
    bool merge = true,
  }) async {
    try {
      await userDoc(userId).set({
        ...userData,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!merge) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: merge));
      AppLogger.info('User profile updated: $userId');
    } catch (e) {
      AppLogger.error('Failed to set user profile', error: e);
      rethrow;
    }
  }

  /// Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await userDoc(userId).get();
      return doc.data();
    } catch (e) {
      AppLogger.error('Failed to get user profile', error: e);
      rethrow;
    }
  }

  /// Listen to user profile changes (real-time)
  Stream<Map<String, dynamic>?> watchUserProfile(String userId) {
    return userDoc(userId).snapshots().map((snapshot) => snapshot.data());
  }

  /// Delete user profile
  Future<void> deleteUserProfile(String userId) async {
    try {
      await userDoc(userId).delete();
      AppLogger.info('User profile deleted: $userId');
    } catch (e) {
      AppLogger.error('Failed to delete user profile', error: e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // GENERIC CRUD OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Create document with auto-generated ID
  Future<String> create({required String collection, required Map<String, dynamic> data}) async {
    try {
      final docRef = await _firestore.collection(collection).add({
        ...data,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      AppLogger.info('Document created: $collection/${docRef.id}');
      return docRef.id;
    } catch (e) {
      AppLogger.error('Failed to create document', error: e);
      rethrow;
    }
  }

  /// Set document with specific ID
  Future<void> set({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
    bool merge = false,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).set({
        ...data,
        if (!merge) 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: merge));
      AppLogger.info('Document set: $collection/$docId');
    } catch (e) {
      AppLogger.error('Failed to set document', error: e);
      rethrow;
    }
  }

  /// Update document
  Future<void> update({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      AppLogger.info('Document updated: $collection/$docId');
    } catch (e) {
      AppLogger.error('Failed to update document', error: e);
      rethrow;
    }
  }

  /// Delete document
  Future<void> delete({required String collection, required String docId}) async {
    try {
      await _firestore.collection(collection).doc(docId).delete();
      AppLogger.info('Document deleted: $collection/$docId');
    } catch (e) {
      AppLogger.error('Failed to delete document', error: e);
      rethrow;
    }
  }

  /// Get single document
  Future<Map<String, dynamic>?> getDoc({required String collection, required String docId}) async {
    try {
      final doc = await _firestore.collection(collection).doc(docId).get();
      return doc.data();
    } catch (e) {
      AppLogger.error('Failed to get document', error: e);
      rethrow;
    }
  }

  /// Watch single document (real-time)
  Stream<Map<String, dynamic>?> watchDoc({required String collection, required String docId}) {
    return _firestore
        .collection(collection)
        .doc(docId)
        .snapshots()
        .map((snapshot) => snapshot.data());
  }

  // ═══════════════════════════════════════════════════════════
  // QUERY OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Get all documents from collection
  Future<List<Map<String, dynamic>>> getCollection({
    required String collection,
    int? limit,
    String? orderBy,
    bool descending = false,
  }) async {
    try {
      Query query = _firestore.collection(collection);

      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      AppLogger.error('Failed to get collection', error: e);
      rethrow;
    }
  }

  /// Watch collection (real-time)
  Stream<List<Map<String, dynamic>>> watchCollection({
    required String collection,
    int? limit,
    String? orderBy,
    bool descending = false,
  }) {
    Query query = _firestore.collection(collection);

    if (orderBy != null) {
      query = query.orderBy(orderBy, descending: descending);
    }

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  /// Query with filters
  Future<List<Map<String, dynamic>>> query({
    required String collection,
    required String field,
    required dynamic value,
    String operator = '==',
    int? limit,
    String? orderBy,
    bool descending = false,
  }) async {
    try {
      Query query = _firestore.collection(collection);

      // Apply filter
      switch (operator) {
        case '==':
          query = query.where(field, isEqualTo: value);
          break;
        case '!=':
          query = query.where(field, isNotEqualTo: value);
          break;
        case '>':
          query = query.where(field, isGreaterThan: value);
          break;
        case '>=':
          query = query.where(field, isGreaterThanOrEqualTo: value);
          break;
        case '<':
          query = query.where(field, isLessThan: value);
          break;
        case '<=':
          query = query.where(field, isLessThanOrEqualTo: value);
          break;
        case 'array-contains':
          query = query.where(field, arrayContains: value);
          break;
        case 'in':
          query = query.where(field, whereIn: value as List);
          break;
      }

      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      AppLogger.error('Failed to query collection', error: e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // BATCH OPERATIONS
  // ═══════════════════════════════════════════════════════════

  /// Perform batch write (up to 500 operations)
  Future<void> batch(List<Future<void> Function(WriteBatch)> operations) async {
    try {
      final batch = _firestore.batch();

      for (final operation in operations) {
        await operation(batch);
      }

      await batch.commit();
      AppLogger.info('Batch operation completed: ${operations.length} operations');
    } catch (e) {
      AppLogger.error('Batch operation failed', error: e);
      rethrow;
    }
  }

  /// Perform transaction
  Future<T> transaction<T>(Future<T> Function(Transaction) updateFunction) async {
    try {
      return await _firestore.runTransaction(updateFunction);
    } catch (e) {
      AppLogger.error('Transaction failed', error: e);
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════
  // PAGINATION
  // ═══════════════════════════════════════════════════════════

  /// Get paginated results
  Future<({List<Map<String, dynamic>> docs, DocumentSnapshot? lastDoc})> getPaginated({
    required String collection,
    required int pageSize,
    DocumentSnapshot? startAfter,
    String? orderBy,
    bool descending = false,
  }) async {
    try {
      Query query = _firestore.collection(collection);

      if (orderBy != null) {
        query = query.orderBy(orderBy, descending: descending);
      }

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(pageSize);

      final snapshot = await query.get();
      final docs = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return (docs: docs, lastDoc: lastDoc);
    } catch (e) {
      AppLogger.error('Failed to get paginated results', error: e);
      rethrow;
    }
  }
}

/// Provider for FirestoreService
@Riverpod(keepAlive: true)
FirestoreService firestoreService(Ref ref) {
  return FirestoreService();
}
