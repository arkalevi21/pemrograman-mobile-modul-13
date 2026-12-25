import 'package:material_ui/material_ui.dart';

import '../controllers/user_controller.dart';
import '../models/user_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const Color _primaryBlue = Color(0xFF436895);
  static const Color _background = Color(0xFFF6F7FB);

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _deleteUser(String id) async {
    try {
      await UserController.deleteUser(id);
      if (mounted) {
        _showSnackBar('Data user berhasil dihapus');
      }
    } catch (error) {
      if (mounted) {
        _showSnackBar('Gagal menghapus data: $error');
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Column(
          children: [
            Text('Modul 13 - Firebase'),
            Text(
              'Aryasatya Kalevi F.K. - 103082400051',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: UserController.streamUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Terjadi kesalahan saat memuat data:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            );
          }

          final listUser = snapshot.data ?? [];
          if (listUser.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada data 😔',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: listUser.length,
            itemBuilder: (context, index) {
              final userModel = listUser[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFE7EEF6),
                    child: Icon(Icons.person, color: _primaryBlue),
                  ),
                  title: Text(
                    userModel.name ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    userModel.description ?? '',
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ActionIconButton(
                        icon: Icons.edit,
                        tooltip: 'Edit',
                        iconColor: const Color(0xFFEF8C00),
                        backgroundColor: const Color(0xFFFFF3E0),
                        onPressed: () => _openFormModal(data: userModel),
                      ),
                      const SizedBox(width: 8),
                      _ActionIconButton(
                        icon: Icons.delete,
                        tooltip: 'Delete',
                        iconColor: const Color(0xFFE53935),
                        backgroundColor: const Color(0xFFFFEBEE),
                        onPressed: () =>
                            _openDeleteDialog(userId: userModel.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openFormModal(),
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _openFormModal({UserModel? data}) {
    final formKey = GlobalKey<FormState>();

    if (data != null) {
      _nameController.text = data.name ?? '';
      _descriptionController.text = data.description ?? '';
    } else {
      _nameController.clear();
      _descriptionController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            final isEditing = data != null;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            isEditing ? 'Edit User' : 'Add User',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: 'Name',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Name tidak boleh kosong'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _descriptionController,
                            decoration: InputDecoration(
                              labelText: 'Description',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Description tidak boleh kosong'
                                : null,
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: _primaryBlue,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            onPressed: isSaving
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate()) {
                                      return;
                                    }

                                    setModalState(() => isSaving = true);
                                    try {
                                      if (data != null) {
                                        data.name = _nameController.text.trim();
                                        data.description =
                                            _descriptionController.text.trim();
                                        await UserController.updateUser(data);
                                      } else {
                                        await UserController.createUser(
                                          name: _nameController.text.trim(),
                                          description: _descriptionController
                                              .text
                                              .trim(),
                                        );
                                      }

                                      if (!sheetContext.mounted) return;
                                      Navigator.of(sheetContext).pop();
                                      _showSnackBar(
                                        isEditing
                                            ? 'Data user berhasil diperbarui'
                                            : 'Data user berhasil ditambahkan',
                                      );
                                    } catch (error) {
                                      if (context.mounted) {
                                        setModalState(() => isSaving = false);
                                      }
                                      if (mounted) {
                                        _showSnackBar(
                                          'Gagal menyimpan data: $error',
                                        );
                                      }
                                    }
                                  },
                            child: isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(isEditing ? 'Update' : 'Save'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openDeleteDialog({String? userId}) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus data?',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          content: const Text('Apakah kamu yakin ingin melanjutkan?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                'Batal',
                style: TextStyle(color: _primaryBlue),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (userId != null) {
                  _deleteUser(userId);
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }
}

class _ActionIconButton extends StatelessWidget {
  const _ActionIconButton({
    required this.icon,
    required this.tooltip,
    required this.iconColor,
    required this.backgroundColor,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: iconColor),
        constraints: const BoxConstraints.tightFor(width: 34, height: 34),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
