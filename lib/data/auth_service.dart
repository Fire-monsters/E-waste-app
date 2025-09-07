import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_waste_app/data/models/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;

import '../exceptions.dart';

class AuthService {
  final auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthService({
    auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Maps a Firebase user and a Firestore document to an [EWasteUser].
  Future<EWasteUser> _mapUser(auth.User firebaseUser) async {
    try {
      final doc =
          await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists) {
        return EWasteUser.fromMap(doc.data()!);
      }
      // This case should ideally not happen if registration is successful
      // and the user document is always created.
      throw UserNotFoundException();
    } catch (e) {
      throw AuthException(
          "Failed to retrieve user data. Please try again later.");
    }
  }

  /// Stream of [EWasteUser] which will emit a new user whenever
  /// the authentication state changes.
  Stream<EWasteUser?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) {
        return null;
      }
      try {
        return await _mapUser(firebaseUser);
      } catch (e) {
        // If user exists in auth but not in firestore, something is wrong.
        // Sign them out to be safe.
        await logout();
        return null;
      }
    });
  }

  /// Creates a new user with the provided [email] and [password].
  ///
  /// Also creates a corresponding user document in Firestore in the `/users/{uid}`
  /// path.
  Future<EWasteUser> register({
    required String email,
    required String password,
    required String name,
    String role = 'user', // Default role
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw AuthException("User creation failed, please try again.");
      }

      final appUser = EWasteUser(
        uid: firebaseUser.uid,
        name: name,
        email: email,
        role: role,
      );

      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(appUser.toMap());

      return appUser;
    } on auth.FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') throw WeakPasswordException();
      if (e.code == 'email-already-in-use') throw EmailAlreadyInUseException();
      throw AuthException(e.message ?? "An unknown error occurred.");
    } catch (e) {
      throw AuthException("An unknown error occurred during registration.");
    }
  }

  /// Signs in a user with the provided [email] and [password].
  Future<EWasteUser> login({
    
    required String email, 
    required String password
    
    }) async {
    
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
          email: email, 
          password: password
          );
      final firebaseUser = userCredential.user;
      
      if (firebaseUser == null) throw UserNotFoundException();
      return await _mapUser(firebaseUser);
    } on auth.FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') throw UserNotFoundException();
      if (e.code == 'wrong-password') throw WrongPasswordException();
      throw AuthException(e.message ?? "An unknown error occurred.");
    } catch (e) {
      throw AuthException("An unknown error occurred during login.");
    }
  }

  Future<void> updateUserProfile(String name, String email) async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) throw UserNotFoundException();

    try {
      // Update email in Firebase Auth
      await firebaseUser.verifyBeforeUpdateEmail(email);

      // Update name and email in Firestore
      await _firestore.collection('users').doc(firebaseUser.uid).update({
        'name': name,
        'email': email,
      });
    } on auth.FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? "An unknown error occurred.");
    } catch (e) {
      throw AuthException("An unknown error occurred during profile update.");
    }
  }

  /// Signs out the current user.
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  Future<void> updateUserRole(
    String userId, 
    String role) async {
      await _firestore.collection('users').doc(userId).update({'role': role});
}
}

