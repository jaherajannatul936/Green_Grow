import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GrowthUpdateScreen extends StatefulWidget {
  const GrowthUpdateScreen({super.key});

  @override
  State<GrowthUpdateScreen> createState() => _GrowthUpdateScreenState();
}

class _GrowthUpdateScreenState extends State<GrowthUpdateScreen> {
  final supabase = Supabase.instance.client;

  Future<void> _showAddUpdateDialog() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      _showMessage('Please sign in to add a growth update.');
      return;
    }

    late final List<Map<String, dynamic>> trees;
    try {
      final rows = await supabase
          .from('trees')
          .select('id,tree_type')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      trees = rows.cast<Map<String, dynamic>>();
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not load your trees: $error');
      return;
    }
    if (!mounted) return;

    final notesController = TextEditingController();
    DateTime selectedDate = DateTime.now();
    String? selectedTreeId;
    XFile? selectedImage;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Add growth update'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String?>(
                  initialValue: selectedTreeId,
                  decoration: const InputDecoration(
                    labelText: 'Tree (optional)',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('No tree selected'),
                    ),
                    ...trees.map(
                      (tree) => DropdownMenuItem<String?>(
                        value: tree['id'].toString(),
                        child: Text(tree['tree_type']?.toString() ?? 'Tree'),
                      ),
                    ),
                  ],
                  onChanged: isSaving
                      ? null
                      : (value) => setDialogState(() => selectedTreeId = value),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final date = await showDatePicker(
                            context: dialogContext,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (date != null) {
                            setDialogState(() => selectedDate = date);
                          }
                        },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    '${selectedDate.year.toString().padLeft(4, '0')}-'
                    '${selectedDate.month.toString().padLeft(2, '0')}-'
                    '${selectedDate.day.toString().padLeft(2, '0')}',
                  ),
                ),
                TextField(
                  controller: notesController,
                  minLines: 2,
                  maxLines: 4,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final image = await ImagePicker().pickImage(
                            source: ImageSource.gallery,
                            maxWidth: 1200,
                            imageQuality: 80,
                          );
                          if (image != null) {
                            setDialogState(() => selectedImage = image);
                          }
                        },
                  icon: const Icon(Icons.add_a_photo),
                  label: Text(selectedImage?.name ?? 'Add photo (optional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      setDialogState(() => isSaving = true);
                      try {
                        await _createUpdate(
                          userId: user.id,
                          date: selectedDate,
                          treeId: selectedTreeId,
                          notes: notesController.text.trim(),
                          image: selectedImage,
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext);
                        }
                        if (mounted) _showMessage('Growth update saved.');
                      } catch (error) {
                        debugPrint('Growth update submission failed: $error');
                        if (dialogContext.mounted) {
                          setDialogState(() => isSaving = false);
                        }
                        if (mounted) {
                          _showMessage('Could not save growth update: $error');
                        }
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
    notesController.dispose();
  }

  Future<void> _createUpdate({
    required String userId,
    required DateTime date,
    required String? treeId,
    required String notes,
    required XFile? image,
  }) async {
    String? imagePath;
    if (image != null) {
      final extension = image.name.contains('.')
          ? image.name.split('.').last.toLowerCase()
          : 'jpg';
      imagePath = '$userId/${DateTime.now().millisecondsSinceEpoch}.$extension';
      await supabase.storage
          .from('growth_updates')
          .uploadBinary(
            imagePath,
            await image.readAsBytes(),
            fileOptions: FileOptions(
              contentType: image.mimeType ?? 'image/jpeg',
              upsert: false,
            ),
          );
    }

    await supabase.from('growth_updates').insert({
      'user_id': userId,
      'tree_id': treeId,
      'date':
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}',
      'notes': notes.isEmpty ? null : notes,
      'image_path': imagePath,
      'status': 'pending',
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = supabase.auth.currentUser;

    if (currentUser == null) {
      return const Scaffold(body: Center(child: Text("User not logged in")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A844),
        title: const Text("Growth Updates"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddUpdateDialog,
        backgroundColor: const Color(0xFF00A844),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add update'),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('growth_updates')
            .stream(primaryKey: ['id'])
            .eq('user_id', currentUser.id)
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00A844)),
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Failed to load growth updates"));
          }

          final updates = snapshot.data ?? [];

          if (updates.isEmpty) {
            return Center(
              child: Text(
                "No growth updates yet 🌱",
                style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: updates.length,
            itemBuilder: (context, index) {
              return GrowthUpdateCard(data: updates[index]);
            },
          );
        },
      ),
    );
  }
}

// Update Card

class GrowthUpdateCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const GrowthUpdateCard({super.key, required this.data});

  @override
  State<GrowthUpdateCard> createState() => _GrowthUpdateCardState();
}

class _GrowthUpdateCardState extends State<GrowthUpdateCard> {
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final supabase = Supabase.instance.client;
      final path = widget.data['image_path'];

      if (path == null || path.isEmpty) return;

      final url = await supabase.storage
          .from('growth_updates')
          .createSignedUrl(path, 60 * 60);

      if (mounted) setState(() => imageUrl = url);
    } catch (e) {
      debugPrint("Image load error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGE
          if (imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

          const SizedBox(height: 12),

          // DATE
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 16,
                color: Color(0xFF00A844),
              ),
              const SizedBox(width: 6),
              Text(
                data['date'] ?? '',
                style: GoogleFonts.poppins(fontSize: 13),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // NOTES
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              data['notes'] ?? '',
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ),

          const SizedBox(height: 12),

          // STATUS
          Align(
            alignment: Alignment.centerRight,
            child: Chip(
              label: Text(
                (data['status'] ?? 'pending').toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: _statusColor(data['status']),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'verified':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
