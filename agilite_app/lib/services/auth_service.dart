// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Stream para que a UI possa reagir a mudanças de login/logout em tempo real.
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Obtém o token de ID do usuário atual. Este token será enviado para a nossa API Python.
  Future<String?> getIdToken() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    return await user.getIdToken();
  }

  // Método de Login com e-mail e senha.
  Future<String?> signIn({required String email, required String password}) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(email: email, password: password);
      return "Sucesso";
    } on FirebaseAuthException catch (e) {
      // Retorna uma mensagem de erro mais amigável.
      return e.message;
    }
  }

  // Método de Cadastro com e-mail e senha.
  Future<String?> signUp({required String email, required String password}) async {
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(email: email, password: password);
      return "Sucesso";
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // Método de Logout.
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}