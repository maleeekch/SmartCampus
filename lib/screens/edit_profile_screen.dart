import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/user_model.dart';
import '../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final UserModel _user = context.read<AuthProvider>().user!;
  late final _first = TextEditingController(text: _user.firstName);
  late final _last = TextEditingController(text: _user.lastName);
  late final _program = TextEditingController(text: _user.program);
  late StudyLevel _level = _user.level;
  String? _photo;

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _program.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      imageQuality: 80,
    );
    if (file == null) return;
    final data = base64Encode(await file.readAsBytes());
    if (mounted) setState(() => _photo = data);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await context.read<AuthProvider>().updateProfile(
      _user.copyWith(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        program: _program.text.trim(),
        level: _level,
      ),
      photo: _photo,
    );
    if (mounted) Navigator.pop(context);
  }

  Widget _field(TextEditingController controller, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
          (v ?? '').trim().isEmpty ? 'Champ obligatoire' : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final photo = _photo ?? context.read<AuthProvider>().photo;
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier le profil')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: CircleAvatar(
                radius: 48,
                backgroundImage: photo == null
                    ? null
                    : MemoryImage(base64Decode(photo)),
                child: photo == null ? Text(_user.initials) : null,
              ),
            ),
            TextButton(
              onPressed: _pickPhoto,
              child: const Text('Choisir une photo'),
            ),
            _field(_first, 'Prénom'),
            _field(_last, 'Nom'),
            _field(_program, 'Filière'),
            DropdownButtonFormField<StudyLevel>(
              initialValue: _level,
              decoration: const InputDecoration(labelText: 'Niveau'),
              items: [
                for (final level in StudyLevel.values)
                  DropdownMenuItem(value: level, child: Text(level.label)),
              ],
              onChanged: (v) => _level = v ?? _level,
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: const Text('Enregistrer')),
          ],
        ),
      ),
    );
  }
}
