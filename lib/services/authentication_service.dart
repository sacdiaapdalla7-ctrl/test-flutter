import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models.dart';

abstract class AuthenticationRepository {
  Future<BeautyUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<BeautyUser> signIn({required String email, required String password});

  Future<void> signOut();

  Future<BeautyUser?> restoreSession();
}

class AuthenticationService implements AuthenticationRepository {
  AuthenticationService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  Future<BeautyUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'The account could not be created. Please try again.',
      );
    }

    final trimmedName = name.trim();
    await user.updateDisplayName(trimmedName);
    await _firestore.collection('userProfiles').doc(user.uid).set({
      'uid': user.uid,
      'name': trimmedName,
      'email': email,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });

    return BeautyUser(
      uid: user.uid,
      name: trimmedName,
      email: email,
      role: DashboardRole.customer,
    );
  }

  @override
  Future<BeautyUser> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'The account could not be loaded. Please try again.',
      );
    }

    final profileRef = _firestore.collection('userProfiles').doc(user.uid);
    final profile = await profileRef.get();
    if (!profile.exists) {
      final fallbackName = user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : email.split('@').first;
      await profileRef.set({
        'uid': user.uid,
        'name': fallbackName,
        'email': email,
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return BeautyUser(
        uid: user.uid,
        name: fallbackName,
        email: email,
        role: DashboardRole.customer,
      );
    }

    final data = profile.data() ?? const <String, dynamic>{};
    final name = (data['name'] as String?)?.trim();
    final role = switch (data['role']) {
      'staff' => DashboardRole.staff,
      'admin' => DashboardRole.admin,
      _ => DashboardRole.customer,
    };
    return BeautyUser(
      uid: user.uid,
      name: name == null || name.isEmpty
          ? (user.displayName ?? email.split('@').first)
          : name,
      email: email,
      role: role,
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<BeautyUser?> restoreSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final email = user.email;
    if (email == null || email.isEmpty) return null;
    final profileRef = _firestore.collection('userProfiles').doc(user.uid);
    final profile = await profileRef.get();
    if (!profile.exists) {
      final name = user.displayName?.trim().isNotEmpty == true
          ? user.displayName!.trim()
          : email.split('@').first;
      await profileRef.set({
        'uid': user.uid,
        'name': name,
        'email': email,
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return BeautyUser(
        uid: user.uid,
        name: name,
        email: email,
        role: DashboardRole.customer,
      );
    }

    final data = profile.data() ?? const <String, dynamic>{};
    final name = (data['name'] as String?)?.trim();
    return BeautyUser(
      uid: user.uid,
      name: name == null || name.isEmpty
          ? (user.displayName ?? email.split('@').first)
          : name,
      email: email,
      role: switch (data['role']) {
        'staff' => DashboardRole.staff,
        'admin' => DashboardRole.admin,
        _ => DashboardRole.customer,
      },
    );
  }
}
