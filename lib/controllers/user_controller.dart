import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';

/// Controller for CRUD operations on the `users` Firestore collection.
class UserController {
  @visibleForTesting
  static UserControllerDelegate? testDelegate;

  static CollectionReference<Map<String, dynamic>> get _usersCollection =>
      FirebaseFirestore.instance.collection('users');

  // CRUD -> Create, Read, Update, Delete
  static Future<void> createUser({
    required String name,
    required String description,
  }) async {
    if (testDelegate != null) {
      return testDelegate!.createUser(name: name, description: description);
    }

    await _usersCollection.add({
      'name': name,
      'description': description,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  static Stream<List<UserModel>> streamUsers() {
    if (testDelegate != null) {
      return testDelegate!.streamUsers();
    }

    return _usersCollection
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map(UserModel.fromFirestore).toList(),
        );
  }

  static Future<List<UserModel>> getUsers() async {
    if (testDelegate != null) {
      return testDelegate!.getUsers();
    }

    final snapshot = await _usersCollection
        .orderBy('createdAt', descending: false)
        .get();
    return snapshot.docs.map(UserModel.fromFirestore).toList();
  }

  static Future<void> updateUser(UserModel user) async {
    if (testDelegate != null) {
      return testDelegate!.updateUser(user);
    }

    final id = user.id;
    if (id == null || id.isEmpty) {
      throw ArgumentError('User ID tidak boleh kosong saat update.');
    }

    await _usersCollection.doc(id).update({
      'name': user.name,
      'description': user.description,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> deleteUser(String id) async {
    if (testDelegate != null) {
      return testDelegate!.deleteUser(id);
    }

    await _usersCollection.doc(id).delete();
  }
}

/// Delegate interface used only in widget tests to stub Firestore calls.
@visibleForTesting
abstract class UserControllerDelegate {
  Stream<List<UserModel>> streamUsers();
  Future<List<UserModel>> getUsers();
  Future<void> createUser({required String name, required String description});
  Future<void> updateUser(UserModel user);
  Future<void> deleteUser(String id);
}
