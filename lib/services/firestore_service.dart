import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the current user's document reference
  DocumentReference? get _userDoc {
    final user = _auth.currentUser;
    if (user != null) {
      return _firestore.collection('users').doc(user.uid);
    }
    return null;
  }

  // Save or update the user's counter value
  Future<void> saveCounterValue(int counter) async {
    try {
      final userDoc = _userDoc;
      if (userDoc != null) {
        await userDoc.set({
          'counter': counter,
          'email': _auth.currentUser?.email ?? '',
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (e) {
      throw Exception('Failed to save counter: ${e.toString()}');
    }
  }

  // Get the user's counter value
  Future<int> getCounterValue() async {
    try {
      final userDoc = _userDoc;
      if (userDoc != null) {
        final docSnapshot = await userDoc.get();
        if (docSnapshot.exists) {
          final data = docSnapshot.data() as Map<String, dynamic>?;
          return data?['counter'] ?? 0;
        }
      }
      return 0; // Default value if no document exists
    } catch (e) {
      throw Exception('Failed to get counter: ${e.toString()}');
    }
  }

  // Create initial user document when they first sign up
  Future<void> createUserDocument(String email) async {
    try {
      final userDoc = _userDoc;
      if (userDoc != null) {
        // Check if document already exists
        final docSnapshot = await userDoc.get();
        if (!docSnapshot.exists) {
          await userDoc.set({
            'counter': 0,
            'email': email,
            'createdAt': FieldValue.serverTimestamp(),
            'lastUpdated': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      throw Exception('Failed to create user document: ${e.toString()}');
    }
  }

  // Stream to listen to counter changes in real-time (optional)
  Stream<int>? getCounterStream() {
    final userDoc = _userDoc;
    if (userDoc != null) {
      return userDoc.snapshots().map((snapshot) {
        if (snapshot.exists) {
          final data = snapshot.data() as Map<String, dynamic>?;
          return data?['counter'] ?? 0;
        }
        return 0;
      });
    }
    return null;
  }
}
