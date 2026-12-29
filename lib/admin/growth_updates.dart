import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class GrowthUpdatesScreen extends StatefulWidget {
  const GrowthUpdatesScreen({super.key});

  @override
  State<GrowthUpdatesScreen> createState() => _GrowthUpdatesScreenState();
}

class _GrowthUpdatesScreenState extends State<GrowthUpdatesScreen> {
  final supabase = Supabase.instance.client;
  Map<String, String> _userNames = {};

  @override
  void initState() {
    super.initState();
    _loadUserNames();
  }

  Future<void> _loadUserNames() async {
    try {
      final users = await supabase.from('users').select('id,name,email');
      final names = <String, String>{};
      for (final user in users) {
        final id = user['id']?.toString();
        if (id == null) continue;
        final name = user['name']?.toString().trim();
        final email = user['email']?.toString().trim();
        names[id] = name?.isNotEmpty == true
            ? name!
            : (email?.isNotEmpty == true ? email! : 'Unknown User');
      }
      if (mounted) setState(() => _userNames = names);
    } catch (e) {
      debugPrint('Growth update user load error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A844),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text("Growth Updates"),
            Text(
              "User submitted growth records",
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('growth_updates')
            .stream(primaryKey: ['id'])
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00A844)),
            );
          }

          if (snapshot.hasError) {
            return const Center(child: Text("Error loading growth updates"));
          }

          final updates = snapshot.data ?? [];

          if (updates.isEmpty) {
            return const Center(child: Text("No growth updates found"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: updates.length,
            itemBuilder: (context, index) {
              final userId = updates[index]['user_id']?.toString();
              return GrowthUpdateCard(
                data: updates[index],
                userName: userId == null
                    ? 'Unknown User'
                    : (_userNames[userId] ?? 'Loading user...'),
              );
            },
          );
        },
      ),
    );
  }
}

// ================= CARD =================

class GrowthUpdateCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final String userName;
  const GrowthUpdateCard({
    super.key,
    required this.data,
    required this.userName,
  });

  @override
  State<GrowthUpdateCard> createState() => _GrowthUpdateCardState();
}

class _GrowthUpdateCardState extends State<GrowthUpdateCard> {
  String? imageUrl;
  bool loadingImage = true;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final supabase = Supabase.instance.client;
      final path = widget.data['image_path'];

      if (path == null || path.toString().isEmpty) {
        loadingImage = false;
        return;
      }

      final signedUrl = await supabase.storage
          .from('growth_updates')
          .createSignedUrl(path, 60 * 60);

      if (mounted) {
        setState(() {
          imageUrl = signedUrl;
          loadingImage = false;
        });
      }
    } catch (e) {
      debugPrint("Image load error: $e");
      loadingImage = false;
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
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGE
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: loadingImage
                ? const Center(child: CircularProgressIndicator())
                : imageUrl == null
                ? const Center(child: Icon(Icons.image_not_supported))
                : ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(imageUrl!, fit: BoxFit.cover),
                  ),
          ),

          const SizedBox(height: 12),

          // USER ID
          Row(
            children: [
              const Icon(Icons.person, size: 18, color: Colors.green),
              const SizedBox(width: 6),
              Text(
                widget.userName,
                style: GoogleFonts.poppins(fontSize: 13),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // DATE
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.green),
              const SizedBox(width: 6),
              Text(
                data['date']?.toString() ?? "No date",
                style: GoogleFonts.poppins(fontSize: 13),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // NOTES
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              data['notes']?.toString() ?? "No notes",
              style: GoogleFonts.poppins(fontSize: 14),
            ),
          ),

          const SizedBox(height: 10),

          // STATUS
          Align(
            alignment: Alignment.centerRight,
            child: Chip(
              label: Text(
                (data['status'] ?? 'pending').toString().toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: _statusColor(
                (data['status'] ?? 'pending').toString(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'verified':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
