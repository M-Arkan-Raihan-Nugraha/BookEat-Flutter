import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class AuthRepository {
  final _auth = FirebaseService.auth;
  final _db = FirebaseService.db;

  /// Sign up dengan email & password, buat dokumen profil di Firestore
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = credential.user!.uid;
      final now = DateTime.now().toIso8601String();

      final profile = {
        'id': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'locale': 'id',
        'avatar_url': null,
        'created_at': now,
      };

      await _db.collection('profiles').doc(uid).set(profile);

      return UserModel.fromJson(profile);
    } on FirebaseAuthException catch (e) {
      throw Exception(_translateFirebaseError(e));
    }
  }

  /// Sign in dengan email & password
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await getProfile(credential.user!.uid);
    } on FirebaseAuthException catch (e) {
      throw Exception(_translateFirebaseError(e));
    }
  }

  /// Lupa kata sandi
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw Exception(_translateFirebaseError(e));
    }
  }

  /// Sign in dengan Google
  Future<UserModel> signInWithGoogle() async {
    try {
      final clientId = dotenv.env['WEB_CLIENT_ID'];
      final googleSignIn = GoogleSignIn(
        clientId: kIsWeb ? clientId : null,
      );
      final googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        throw Exception('Login dibatalkan');
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user!;

      // Cek apakah profil sudah ada
      try {
        return await getProfile(user.uid);
      } catch (_) {
        // Jika belum ada, buat profil baru dengan role default customer
        final now = DateTime.now().toIso8601String();
        final profile = {
          'id': user.uid,
          'name': user.displayName ?? 'Pengguna',
          'email': user.email ?? '',
          'phone': user.phoneNumber ?? '',
          'role': 'customer',
          'locale': 'id',
          'avatar_url': user.photoURL,
          'created_at': now,
        };

        await _db.collection('profiles').doc(user.uid).set(profile);
        return UserModel.fromJson(profile);
      }
    } on FirebaseAuthException catch (e) {
      throw Exception(_translateFirebaseError(e));
    } catch (e) {
      if (e.toString().contains('dibatalkan')) rethrow;
      throw Exception('Gagal login dengan Google: $e');
    }
  }

  /// Get profil dari Firestore
  Future<UserModel> getProfile(String userId) async {
    final doc = await _db.collection('profiles').doc(userId).get();
    if (!doc.exists) throw Exception('Profil tidak ditemukan.');
    return UserModel.fromJson({'id': doc.id, ...doc.data()!});
  }

  /// Update profil
  Future<UserModel> updateProfile(UserModel user) async {
    await _db.collection('profiles').doc(user.id).update({
      'name': user.name,
      'phone': user.phone,
      'avatar_url': user.avatarUrl,
      'locale': user.locale,
    });
    return user;
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Cek user yang sedang login
  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await getProfile(user.uid);
    } catch (_) {
      return null;
    }
  }

  /// Stream auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Terjemahan error Firebase → pesan ramah ──────────────────────────────
  String _translateFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan login.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Tunggu beberapa menit lalu coba lagi.';
      case 'network-request-failed':
        return 'Koneksi gagal. Periksa internet Anda.';
      default:
        return e.message ?? 'Terjadi kesalahan. Coba lagi.';
    }
  }
}
