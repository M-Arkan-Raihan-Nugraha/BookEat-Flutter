import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  // Singleton instances
  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get db => FirebaseFirestore.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;

  static String? get currentUserId => auth.currentUser?.uid;
  static bool get isAuthenticated => auth.currentUser != null;

  /// Koleksi utama Firestore
  static CollectionReference get profiles => db.collection('profiles');
  static CollectionReference get restaurants => db.collection('restaurants');
  static CollectionReference get reservations => db.collection('reservations');
  static CollectionReference get reviews => db.collection('reviews');
  static CollectionReference get payments => db.collection('payments');
}
