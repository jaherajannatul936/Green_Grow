import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final supabase = Supabase.instance.client;
  User? user;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  XFile? _pickedFile;
  Uint8List? _pickedBytes;
  String? _avatarUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    user = supabase.auth.currentUser;
    _emailController.text = user?.email ?? "";
    _loadProfile();
  }

  //  LOAD PROFILE

  Future<void> _loadProfile() async {
    if (user == null) return;

    try {
      final data = await supabase
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', user!.id)
          .single();

      if (!mounted) return;

      setState(() {
        _nameController.text = data['full_name'] ?? "";
        _avatarUrl = data['avatar_url'];
      });
    } catch (e) {
      debugPrint("Load profile error: $e");
    }
  }

  // IMAGE PICK

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1000,
    );

    if (image != null && mounted) {
      final bytes = await image.readAsBytes();
      setState(() {
        _pickedFile = image;
        _pickedBytes = bytes;
      });
    }
  }

  // IMAGE UPLOAD

  Future<String> _uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();
    final path = '${user!.id}/avatar.jpg';

    await supabase.storage
        .from('user_assets')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );

    final url = supabase.storage.from('user_assets').getPublicUrl(path);
    return "$url?t=${DateTime.now().millisecondsSinceEpoch}";
  }

  //  UPDATE PROFILE

  Future<void> _updateProfile() async {
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      String? imageUrl = _avatarUrl;

      if (_pickedFile != null) imageUrl = await _uploadImage(_pickedFile!);

      await supabase.from('profiles').upsert({
        'id': user!.id,
        'full_name': _nameController.text.trim(),
        'avatar_url': imageUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });
      final name = _nameController.text.trim();
      if (name.isNotEmpty) {
        await supabase.from('users').update({'name': name}).eq('id', user!.id);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // UI

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF00A844);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Profile",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            GestureDetector(
              onTap: _pickImage,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _pickedFile != null
                        ? (kIsWeb
                              ? MemoryImage(_pickedBytes!)
                              : FileImage(File(_pickedFile!.path)))
                        : (_avatarUrl != null && _avatarUrl!.isNotEmpty
                                  ? NetworkImage(_avatarUrl!)
                                  : null)
                              as ImageProvider?,
                    child:
                        (_pickedFile == null &&
                            (_avatarUrl == null || _avatarUrl!.isEmpty))
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            _buildField("Full Name", _nameController, Icons.person),
            const SizedBox(height: 20),
            _buildField("Email", _emailController, Icons.email, enabled: false),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Save Changes",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF00A844)),
        filled: !enabled,
        fillColor: enabled ? null : Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}
