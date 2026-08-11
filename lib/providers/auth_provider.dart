import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/config/app_config.dart';
import '../models/app_user.dart';

class AuthProvider with ChangeNotifier {
  // Getters en lugar de campos: así Firebase solo se toca si realmente se
  // usa, evitando un crash al arrancar en modo de prueba local (donde
  // Firebase.initializeApp nunca se llama).
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  // Usuario de prueba precargado para el modo local.
  final Map<String, String> _localPasswords = {
    'test@test.com': '123456',
  };
  final Map<String, AppUser> _localUsers = {
    'test@test.com': const AppUser(
      uid: 'local-test-uid',
      email: 'test@test.com',
      displayName: 'Usuario de Prueba',
    ),
  };

  AppUser? _user;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    if (AppConfig.useLocalTestMode) return;

    _user = _mapFirebaseUser(_auth.currentUser);
    _auth.authStateChanges().listen((User? user) {
      _user = _mapFirebaseUser(user);
      notifyListeners();
    });
  }

  AppUser? _mapFirebaseUser(User? user) {
    if (user == null) return null;
    return AppUser(uid: user.uid, email: user.email ?? '', displayName: user.displayName);
  }

  Future<bool> register(String email, String password, String name) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (AppConfig.useLocalTestMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      if (_localUsers.containsKey(email)) {
        _isLoading = false;
        _errorMessage = 'Ya existe una cuenta de prueba con ese correo.';
        notifyListeners();
        return false;
      }
      final newUser = AppUser(uid: 'local-${_localUsers.length + 1}', email: email, displayName: name);
      _localUsers[email] = newUser;
      _localPasswords[email] = password;
      _user = newUser;
      _isLoading = false;
      notifyListeners();
      return true;
    }

    try {
      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await result.user?.updateDisplayName(name);

      await _firestore.collection('users').doc(result.user?.uid).set({
        'name': name,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      _user = _mapFirebaseUser(result.user);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (AppConfig.useLocalTestMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      final storedPassword = _localPasswords[email];
      if (storedPassword == null || storedPassword != password) {
        _isLoading = false;
        _errorMessage = 'Credenciales inválidas. Usuario de prueba: test@test.com / 123456';
        notifyListeners();
        return false;
      }
      _user = _localUsers[email];
      _isLoading = false;
      notifyListeners();
      return true;
    }

    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _user = _mapFirebaseUser(_auth.currentUser);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    if (AppConfig.useLocalTestMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      _isLoading = false;
      notifyListeners();
      return true;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    if (AppConfig.useLocalTestMode) {
      _user = null;
      notifyListeners();
      return;
    }

    await _auth.signOut();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile(String name) async {
    if (AppConfig.useLocalTestMode) {
      if (_user == null) return;
      _user = _user!.copyWith(displayName: name);
      _localUsers[_user!.email] = _user!;
      notifyListeners();
      return;
    }

    try {
      await _auth.currentUser?.updateDisplayName(name);
      await _firestore.collection('users').doc(_user?.uid).update({
        'name': name,
      });
      _user = _mapFirebaseUser(_auth.currentUser);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
