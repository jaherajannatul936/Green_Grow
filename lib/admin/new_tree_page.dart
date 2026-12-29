import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class NewTreePage extends StatefulWidget {
  const NewTreePage({super.key});

  @override
  State<NewTreePage> createState() => _NewTreePageState();
}

class _NewTreePageState extends State<NewTreePage> {
  final Color primaryGreen = const Color(0xFF00A844);

  // Supabase Stream
  final _treeStream = Supabase.instance.client
      .from('trees')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false);
  Map<String, String> _userNames = {};

  @override
  void initState() {
    super.initState();
    _loadUserNames();
  }

  Future<void> _loadUserNames() async {
    try {
      final users = await Supabase.instance.client
          .from('users')
          .select('id,name,email');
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
      debugPrint('New tree user load error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          // --- Header Section ---
          Container(
            padding: const EdgeInsets.only(
              top: 60,
              bottom: 25,
              left: 20,
              right: 20,
            ),
            decoration: BoxDecoration(
              color: primaryGreen,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "New Trees",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      "Recently added plantations",
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // --- Tree List Section ---
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _treeStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(color: primaryGreen),
                  );
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                final trees = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  itemCount: trees.length,
                  itemBuilder: (context, index) {
                    final tree = trees[index];

                    String formattedDate = "No Date";
                    if (tree['created_at'] != null) {
                      DateTime dt = DateTime.parse(tree['created_at']);
                      formattedDate = DateFormat('dd MMM yyyy').format(dt);
                    }

                    return _buildTreeCard(
                      treeName: tree['tree_type'] ?? "Unknown Tree",
                      userName:
                          _userNames[tree['user_id']?.toString()] ??
                          tree['user_name'] ??
                          "Unknown User",
                      location: tree['location'] ?? "Not Provided",
                      date: formattedDate,
                      imageUrl: tree['image_url'],
                      status: tree['status']?.toString() ?? 'pending',
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.eco_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          Text(
            "No trees added yet",
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildTreeCard({
    required String treeName,
    required String userName,
    required String location,
    required String date,
    String? imageUrl,
    required String status,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            // fixed: withOpacity changed to withValues for newer Flutter versions
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tree Image
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _imagePlaceholder(),
                  )
                : _imagePlaceholder(),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  // Fixed: Changed from MainAxisAlignment.bold to spaceBetween
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      treeName,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF002B49),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        // Fixed: withOpacity changed to withValues
                        color: _statusColor(status).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: TextStyle(
                          color: _statusColor(status),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildInfoRow(Icons.person_outline, "Planted by: $userName"),
                _buildInfoRow(Icons.location_on_outlined, location),
                _buildInfoRow(Icons.calendar_month_outlined, date),
              ],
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

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[700]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 180,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 50,
        color: Colors.grey,
      ),
    );
  }
}
