import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class NewVerifyScreen extends StatefulWidget {
  const NewVerifyScreen({super.key});

  @override
  State<NewVerifyScreen> createState() => _NewVerifyScreenState();
}

class _NewVerifyScreenState extends State<NewVerifyScreen> {
  final Color primaryGreen = const Color(0xFF00A844);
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
      debugPrint('Verification user load error: $e');
    }
  }

  Future<void> _updateStatus(dynamic id, String newStatus) async {
    try {
      await supabase.from('trees').update({'status': newStatus}).eq('id', id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Tree ${newStatus == 'verified' ? 'Verified' : 'Rejected'} Successfully!",
            ),
            backgroundColor: newStatus == 'verified'
                ? Colors.green
                : Colors.red,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error updating status: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Error updating status. Please try again."),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          // --- Custom Header ---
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
                      "New Verify",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      "Pending plantation verifications",
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('trees')
                  .stream(primaryKey: ['id'])
                  .eq('status', 'pending')
                  .order('created_at'), 
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }

                final pendingTrees = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: pendingTrees.length,
                  itemBuilder: (context, index) {
                    final tree = pendingTrees[index];
                    return _buildVerifyCard(tree['id'], tree);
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
          Icon(Icons.done_all_rounded, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 10),
          const Text(
            "No pending requests found!",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyCard(dynamic id, Map<String, dynamic> tree) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tree['tree_type'] ?? "Unknown Tree", 
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF002B49),
                ),
              ),
              _buildBadge(
                "Pending",
                const Color(0xFFFEF9C3),
                const Color(0xFF854D0E),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child:
                tree['image_url'] !=
                    null 
                ? Image.network(
                    tree['image_url'],
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      height: 160,
                      color: Colors.grey[100],
                      child: const Icon(Icons.broken_image),
                    ),
                  )
                : Container(
                    height: 160,
                    color: Colors.grey[100],
                    child: const Icon(Icons.image, size: 40),
                  ),
          ),
          const SizedBox(height: 15),
          _buildInfoRow(
            Icons.person_outline,
            _userNames[tree['user_id']?.toString()] ??
                tree['user_name']?.toString() ??
                "Anonymous",
          ),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.location_on_outlined, tree['location'] ?? "N/A"),
          const SizedBox(height: 8),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            _formatDate(tree['created_at'] ?? tree['date']),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _updateStatus(id, 'verified'),
                  icon: const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: Colors.white,
                  ),
                  label: const Text(
                    "Verify",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _updateStatus(id, 'rejected'),
                  icon: const Icon(
                    Icons.cancel_outlined,
                    size: 18,
                    color: Colors.red,
                  ),
                  label: const Text(
                    "Reject",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFFCCCC)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'N/A';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(value.toString()));
    } catch (_) {
      return value.toString();
    }
  }

  Widget _buildBadge(String text, Color bg, Color textCol) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textCol,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: primaryGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
