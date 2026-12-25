import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:modul13/controllers/user_controller.dart';
import 'package:modul13/models/user_model.dart';
import 'package:modul13/views/home_page.dart';

class FakeUserDelegate implements UserControllerDelegate {
  final List<UserModel> _items = [];
  final StreamController<List<UserModel>> _streamController =
      StreamController<List<UserModel>>.broadcast();
  int _nextId = 1;

  void _emit() {
    _streamController.add(List<UserModel>.unmodifiable(_items));
  }

  @override
  Stream<List<UserModel>> streamUsers() async* {
    yield List<UserModel>.unmodifiable(_items);
    yield* _streamController.stream;
  }

  @override
  Future<List<UserModel>> getUsers() async {
    return List<UserModel>.unmodifiable(_items);
  }

  @override
  Future<void> createUser({
    required String name,
    required String description,
  }) async {
    _items.add(
      UserModel(
        id: 'doc_${_nextId++}',
        name: name,
        description: description,
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    _emit();
  }

  @override
  Future<void> updateUser(UserModel user) async {
    final index = _items.indexWhere((u) => u.id == user.id);
    if (index == -1) return;
    final old = _items[index];
    _items[index] = UserModel(
      id: old.id,
      name: user.name,
      description: user.description,
      createdAt: old.createdAt,
      updatedAt: DateTime.now().toIso8601String(),
    );
    _emit();
  }

  @override
  Future<void> deleteUser(String id) async {
    _items.removeWhere((u) => u.id == id);
    _emit();
  }

  void dispose() {
    _streamController.close();
  }
}

void main() {
  testWidgets('CRUD flow on HomePage works for add, edit, and delete', (
    WidgetTester tester,
  ) async {
    final fakeDelegate = FakeUserDelegate();
    UserController.testDelegate = fakeDelegate;
    addTearDown(() {
      UserController.testDelegate = null;
      fakeDelegate.dispose();
    });

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    // Empty state
    expect(find.text('Belum ada data 😔'), findsOneWidget);

    // Add user via FAB
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('Add User'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'name 1');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'desc 1',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('name 1'), findsOneWidget);
    expect(find.text('desc 1'), findsOneWidget);

    // Edit user
    await tester.tap(find.byIcon(Icons.edit));
    await tester.pumpAndSettle();
    expect(find.text('Edit User'), findsOneWidget);
    expect(find.text('name 1'), findsWidgets);
    expect(find.text('desc 1'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'name 1 EDITED',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'desc 1 EDITED',
    );
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();

    expect(find.text('name 1 EDITED'), findsOneWidget);
    expect(find.text('desc 1 EDITED'), findsOneWidget);

    // Delete user with confirmation dialog
    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();
    expect(find.text('Hapus data?'), findsOneWidget);
    expect(find.text('Apakah kamu yakin ingin melanjutkan?'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Data user berhasil dihapus'), findsOneWidget);
    expect(find.text('Belum ada data 😔'), findsOneWidget);
  });
}
