import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  AdminService({required this.firebaseAvailable});

  final bool firebaseAvailable;

  FirebaseAuth get _auth {
    if (!firebaseAvailable) {
      throw StateError('Firebase no está disponible.');
    }
    return FirebaseAuth.instance;
  }

  FirebaseFirestore get _firestore {
    if (!firebaseAvailable) {
      throw StateError('Firebase no está disponible.');
    }
    return FirebaseFirestore.instance;
  }

  User? get currentUser =>
      firebaseAvailable ? FirebaseAuth.instance.currentUser : null;

  Future<bool> isAuthorized(String uid) async {
    final document = await _firestore.collection('web_admins').doc(uid).get();
    final data = document.data();
    return document.exists &&
        data?['active'] == true &&
        data?['role'] == 'superadmin';
  }

  Future<UserCredential> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();
}
