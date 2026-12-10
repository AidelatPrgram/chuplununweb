import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/customer_profile.dart';
import '../services/customer_service.dart';

enum CustomerAuthStatus { checking, signedOut, profileRequired, ready, error }

class CustomerAuthProvider extends ChangeNotifier {
  CustomerAuthProvider({
    required CustomerService service,
    required this.firebaseAvailable,
  }) : _service = service;

  final CustomerService _service;
  final bool firebaseAvailable;
  StreamSubscription<User?>? _subscription;

  CustomerAuthStatus status = CustomerAuthStatus.checking;
  CustomerProfile? profile;
  String? errorMessage;
  User? get user => _service.currentUser;
  bool get isRegistered => status == CustomerAuthStatus.ready && profile != null;

  Future<void> initialize() async {
    if (!firebaseAvailable) {
      status = CustomerAuthStatus.signedOut;
      notifyListeners();
      return;
    }
    await _loadUser(_service.currentUser);
    _subscription = _service.authStateChanges().listen(
      _loadUser,
      onError: (Object error) {
        status = CustomerAuthStatus.error;
        errorMessage = 'No se pudo verificar la cuenta de cliente.';
        notifyListeners();
      },
    );
  }

  Future<void> signInWithGoogle() async {
    status = CustomerAuthStatus.checking;
    errorMessage = null;
    notifyListeners();
    try {
      final credential = await _service.signInWithGoogle();
      await _loadUser(credential.user);
    } on FirebaseAuthException catch (error) {
      status = CustomerAuthStatus.signedOut;
      errorMessage = switch (error.code) {
        'popup-closed-by-user' => 'Se cerró la ventana de Google. Inténtalo de nuevo.',
        'popup-blocked' =>
          'El navegador bloqueó la ventana de Google. Permite las ventanas emergentes para continuar.',
        'unauthorized-domain' =>
          'Este dominio no está autorizado para iniciar sesión. Revisa los dominios permitidos en Firebase Authentication.',
        'operation-not-allowed' =>
          'El inicio con Google aún no está activado en Firebase Authentication.',
        _ => error.message ?? 'No se pudo iniciar sesión con Google.',
      };
    } on FirebaseException catch (error) {
      status = CustomerAuthStatus.error;
      errorMessage = 'No se pudo consultar el perfil (${error.code}).';
    } on UnsupportedError catch (error) {
      status = CustomerAuthStatus.error;
      errorMessage = error.message;
    }
    notifyListeners();
  }

  Future<void> saveProfile({
    required String name,
    required String whatsapp,
  }) async {
    status = CustomerAuthStatus.checking;
    errorMessage = null;
    notifyListeners();
    try {
      profile = await _service.saveProfile(name: name, whatsapp: whatsapp);
      status = CustomerAuthStatus.ready;
    } on FirebaseException catch (error) {
      status = CustomerAuthStatus.error;
      errorMessage =
          'No se pudo guardar tu perfil (${error.code}). Revisa los permisos de web_customers.';
    } on ArgumentError catch (error) {
      status = CustomerAuthStatus.profileRequired;
      errorMessage = error.message?.toString();
    } on StateError catch (error) {
      status = CustomerAuthStatus.error;
      errorMessage = error.message;
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    profile = null;
    status = CustomerAuthStatus.signedOut;
    errorMessage = null;
    notifyListeners();
  }

  Future<void> _loadUser(User? user) async {
    if (user == null) {
      profile = null;
      status = CustomerAuthStatus.signedOut;
      errorMessage = null;
      notifyListeners();
      return;
    }
    profile = null;
    status = CustomerAuthStatus.checking;
    errorMessage = null;
    notifyListeners();
    try {
      profile = await _service.fetchProfile(user.uid);
      status = profile == null
          ? CustomerAuthStatus.profileRequired
          : CustomerAuthStatus.ready;
    } on FirebaseException catch (error) {
      status = CustomerAuthStatus.error;
      errorMessage =
          'No se pudo consultar tu perfil (${error.code}). Revisa los permisos de web_customers.';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
