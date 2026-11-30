import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GrowthUpdateScreen extends StatefulWidget {
  const GrowthUpdateScreen({super.key});

  @override
  State<GrowthUpdateScreen> createState() => _GrowthUpdateScreenState();
}

class _GrowthUpdateScreenState extends State<GrowthUpdateScreen> {
  final supabase = Supabase.instance.client;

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
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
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
