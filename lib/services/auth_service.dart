import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mendapatkan state user saat ini
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Mengambil Data Pengguna dari Firestore
  Future<Map<String, dynamic>?> getUserData() async {
    if (currentUser == null) return null;
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(currentUser!.uid).get();
      if (doc.exists) return doc.data() as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error getting user data: $e');
    }
    return null;
  }

  // Mapping Error Firebase ke Bahasa Indonesia
  String _mapFirebaseError(FirebaseAuthException e) {
    debugPrint('🔥 FIREBASE ERROR CODE: \${e.code}'); // Debugging exactly as requested
    switch (e.code) {
      case 'user-not-found':
        return 'Pengguna tidak ditemukan. Silakan daftar.';
      case 'wrong-password':
        return 'Password salah. Silakan coba lagi.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 8 karakter.';
      case 'operation-not-allowed':
        return 'Operasi tidak diizinkan. Hubungi dukungan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return 'Terjadi kesalahan tidak terduga: ${e.message}';
    }
  }

  // Fungsi Masuk (Sign In)
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseError(e));
    } catch (e) {
      throw Exception('Gagal masuk: $e');
    }
  }

  // Fungsi Daftar (Sign Up)
  Future<UserCredential> signUpWithEmailAndPassword({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Simpan data pengguna tambahan ke Firestore
      if (result.user != null) {
        await _firestore.collection('users').doc(result.user!.uid).set({
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
          'role': 'farmer', // Default role
        });
      }

      return result;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapFirebaseError(e));
    } catch (e) {
      throw Exception('Gagal membuat akun: $e');
    }
  }

  // Fungsi Keluar (Sign Out)
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Gagal keluar: $e');
    }
  }
}
