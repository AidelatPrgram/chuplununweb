import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../services/admin_service.dart';

enum AdminAuthStatus {
  checking,
  signedOut,
  unauthorized,
  authorized,
  unavailable,
  error,
}

class AdminAuthProvider extends ChangeNotifier {
  AdminAuthProvider({
    required AdminService service,
    required this.firebaseAvailable,
  }) : _service = service;

  final AdminService _service;
  final bool firebaseAvailable;
  StreamSubscription<User?>? _subscription;
  AdminAuthStatus status = AdminAuthStatus.checking;
  String? errorMessage;
  String? get email => _service.currentUser?.email;
  bool get isAuthorized => status == AdminAuthStatus.authorized;

  Future<void> initialize() async {
    if (!firebaseAvailable) {
      status = AdminAuthStatus.unavailable;
      errorMessage = 'Firebase no está disponible en este momento.';
      return;
    }
    final user = _service.currentUser;
    if (user == null) {
      status = AdminAuthStatus.signedOut;
    } else {
      await _verify(user);
    }
    _subscription = FirebaseAuth.instance.authStateChanges().listen(
      (user) => _onAuthChanged(user),
      onError: (Object error) {
        status = AdminAuthStatus.error;
        errorMessage = 'No se pudo verificar la sesión administrativa.';
        notifyListeners();
      },
    );
  }

  Future<void> signIn(String email, String password) async {
    errorMessage = null;
    status = AdminAuthStatus.checking;
    notifyListeners();
    try {
      final credential = await _service.signIn(email, password);
      final user = credential.user;
      if (user == null) {
        status = AdminAuthStatus.error;
        errorMessage = 'Firebase Auth no devolvió un usuario válido.';
        notifyListeners();
        return;
      }
      await _verify(user);
      if (status == AdminAuthStatus.unauthorized) {
        await _service.signOut();
      }
    } on FirebaseAuthException catch (error) {
      status = AdminAuthStatus.signedOut;
      errorMessage = switch (error.code) {
        'invalid-credential' || 'wrong-password' || 'user-not-found' =>
          'El correo o la contraseña no son correctos.',
        'operation-not-allowed' =>
          'El inicio con correo y contraseña no está activado en Firebase Authentication.',
        'too-many-requests' =>
          'Hubo demasiados intentos. Espera un momento y vuelve a intentarlo.',
        'user-disabled' => 'Esta cuenta está deshabilitada en Firebase Auth.',
        _ => error.message ?? 'No se pudo iniciar sesión.',
      };
    } on FirebaseException catch (error) {
      status = AdminAuthStatus.error;
      errorMessage =
          'No se pudo validar el acceso administrativo (${error.code}).';
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    if (firebaseAvailable) await _service.signOut();
    status = AdminAuthStatus.signedOut;
    errorMessage = null;
    notifyListeners();
  }

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      status = AdminAuthStatus.signedOut;
      notifyListeners();
      return;
    }
    await _verify(user);
    notifyListeners();
  }

  Future<void> _verify(User user) async {
    status = AdminAuthStatus.checking;
    try {
      final authorized = await _service.isAuthorized(user.uid);
      status = authorized
          ? AdminAuthStatus.authorized
          : AdminAuthStatus.unauthorized;
      if (!authorized) {
        errorMessage = 'Esta cuenta no está autorizada como administradora.';
      } else {
        errorMessage = null;
      }
    } on FirebaseException catch (error) {
      status = AdminAuthStatus.error;
      errorMessage =
          'No se pudo validar web_admins (${error.code}). Revisa los permisos.';
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
