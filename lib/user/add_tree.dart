import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddTreeScreen extends StatefulWidget {
  const AddTreeScreen({super.key});

  @override
  State<AddTreeScreen> createState() => _AddTreeScreenState();
}

class _AddTreeScreenState extends State<AddTreeScreen> {
  final supabase = Supabase.instance.client;

  final TextEditingController _treeTypeController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  XFile? _pickedFile;
  Uint8List? _webImage;
  bool _isLoading = false;

  // IMAGE PICK

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 80,
    );

    if (image != null) {
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        setState(() {
          _pickedFile = image;
          _webImage = bytes;
        });
      } else {
        setState(() {
          _pickedFile = image;
        });
      }
    }
  }

  //  IMAGE UPLOAD

  Future<String> _uploadImage(XFile image) async {
    final session = supabase.auth.currentSession;
    final user = supabase.auth.currentUser;
    if (session == null || user == null) {
      throw AuthException('Your login session has expired.');
    }

    const allowedExtensions = {
      'jpg',
      'jpeg',
      'png',
      'webp',
      'avif',
      'heic',
      'heif',
    };
    final rawExtension = image.name.contains('.')
        ? image.name.split('.').last.toLowerCase()
        : 'jpg';
    final fileExt = allowedExtensions.contains(rawExtension)
        ? rawExtension
        : 'jpg';
    final filePath =
        '${user.id}/${DateTime.now().millisecondsSinceEpoch}.$fileExt';

    final bytes = await image.readAsBytes();

    await supabase.storage
        .from('tree_images')
        .uploadBinary(
          filePath,
          bytes,
          fileOptions: FileOptions(
            contentType: image.mimeType ?? 'image/jpeg',
            upsert: false,
          ),
        );

    return supabase.storage.from('tree_images').getPublicUrl(filePath);
  }

  //  SAVE TREE

  Future<void> _saveTree() async {
    if (_treeTypeController.text.isEmpty ||
        _locationController.text.isEmpty ||
        _dateController.text.isEmpty ||
        _pickedFile == null) {
      _showSnack("Please fill all fields & add photo", Colors.red);
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      _showSnack("User not logged in", Colors.red);
      return;
    }

    setState(() => _isLoading = true);

    try {
      await supabase.rpc('ensure_my_profile');
      final imageUrl = await _uploadImage(_pickedFile!);

      await supabase.from('trees').insert({
        'tree_type': _treeTypeController.text.trim(),
        'location': _locationController.text.trim(),
        'date': _dateController.text.trim(),
        'image_url': imageUrl,
        'status': 'pending',
        'user_id': user.id, // 🔥 REQUIRED FOR RLS
      });

      if (mounted) {
        _showSnack("Tree submitted successfully", Colors.green);
        Navigator.pop(context, true);
      }
    } on AuthException catch (e) {
      debugPrint("Session refresh error: ${e.message}");
      _showSnack("Session expired. Please log in again.", Colors.red);
    } on StorageException catch (e) {
      debugPrint("Tree image upload error: ${e.message}");
      final message = e.message.toLowerCase().contains('row-level security')
          ? "Photo upload denied. Run SUPABASE_AUTH_FIX.sql in Supabase SQL Editor."
          : "Photo upload failed: ${e.message}";
      _showSnack(message, Colors.red);
    } on PostgrestException catch (e) {
      debugPrint("Tree insert error: ${e.message} (code: ${e.code})");
      final message = e.code == '42501'
          ? "Database permission denied. Run SUPABASE_AUTH_FIX.sql in Supabase SQL Editor."
          : "Database error: ${e.message}";
      _showSnack(message, Colors.red);
    } catch (e) {
      debugPrint("Tree insert error: $e");
      _showSnack("Database error: $e", Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // UI

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF00A844);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: green,
        foregroundColor: Colors.white,
        title: Text("Add Tree", style: GoogleFonts.poppins()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _input("Tree Type", _treeTypeController),
            const SizedBox(height: 15),
            _input(
              "Plantation Date",
              _dateController,
              readOnly: true,
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                );
                if (d != null) {
                  _dateController.text = "${d.year}-${d.month}-${d.day}";
                }
              },
            ),
            const SizedBox(height: 15),
            _input("Location", _locationController),
            const SizedBox(height: 20),

            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade300),
                  color: Colors.white,
                ),
                child: _pickedFile == null
                    ? const Center(
                        child: Icon(Icons.add_a_photo, size: 40, color: green),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: kIsWeb
                            ? Image.memory(_webImage!, fit: BoxFit.cover)
                            : Image.file(
                                File(_pickedFile!.path),
                                fit: BoxFit.cover,
                              ),
                      ),
              ),
            ),

            const SizedBox(height: 35),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveTree,
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "SAVE TREE",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(
    String label,
    TextEditingController c, {
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextField(
      controller: c,
      readOnly: readOnly,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}
