import 'dart:async';

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocalAuthUser {
  const LocalAuthUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  final String uid;
  final String email;
  final String displayName;
}

class AuthService {
  AuthService._internal();

  static final AuthService _instance = AuthService._internal();

  factory AuthService() => _instance;

  final StreamController<LocalAuthUser?> _authController =
      StreamController<LocalAuthUser?>.broadcast();

  LocalAuthUser? _currentUser;

  Stream<LocalAuthUser?> authStateChanges() async* {
    yield _currentUser;
    yield* _authController.stream;
  }

  LocalAuthUser? get currentUser => _currentUser;

  bool get isSignedIn => _currentUser != null;

  Future<LocalAuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedEmail.isEmpty) {
      throw const AuthFailure('Email енгізіңіз.');
    }
    if (!trimmedEmail.contains('@')) {
      throw const AuthFailure('Email форматы дұрыс емес.');
    }
    if (trimmedPassword.isEmpty) {
      throw const AuthFailure('Құпиясөзді енгізіңіз.');
    }

    final nameFromEmail = trimmedEmail.split('@').first;

    _currentUser = LocalAuthUser(
      uid: 'local_${trimmedEmail.hashCode}',
      email: trimmedEmail,
      displayName: nameFromEmail,
    );

    _authController.add(_currentUser);
    return _currentUser!;
  }

  Future<LocalAuthUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final trimmedPassword = password.trim();

    if (trimmedName.isEmpty) {
      throw const AuthFailure('Аты-жөніңізді енгізіңіз.');
    }
    if (trimmedEmail.isEmpty) {
      throw const AuthFailure('Email енгізіңіз.');
    }
    if (!trimmedEmail.contains('@')) {
      throw const AuthFailure('Email форматы дұрыс емес.');
    }
    if (trimmedPassword.length < 6) {
      throw const AuthFailure('Құпиясөз кемі 6 таңба болуы керек.');
    }

    _currentUser = LocalAuthUser(
      uid: 'local_${DateTime.now().millisecondsSinceEpoch}',
      email: trimmedEmail,
      displayName: trimmedName,
    );

    _authController.add(_currentUser);
    return _currentUser!;
  }

  Future<void> signOut() async {
    _currentUser = null;
    _authController.add(null);
  }

  void dispose() {
    _authController.close();
  }
}