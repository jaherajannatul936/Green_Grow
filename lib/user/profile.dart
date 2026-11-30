import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:green_grow/screens/login.dart';
import 'package:green_grow/user/edit_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final supabase = Supabase.instance.client;
  User? currentUser;

  final Color primaryGreen = const Color(0xFF00A844);
  final Color lightBgColor = const Color(0xFFF8F9FA);
  final Color titleBlue = const Color(0xFF002B49);

  int treesPlanted = 0;
  int treesVerified = 0;
  int growthUpdates = 0;
  bool isStatsLoading = true;

  @override
  void initState() {
    super.initState();
    currentUser = supabase.auth.currentUser;
    _fetchStats();
  }

  Future<void> _fetchStats() async {
    if (currentUser == null) return;

    try {
      final trees = await supabase
          .from('trees')
          .select()
          .eq('user_id', currentUser!.id);

      final growth = await supabase
          .from('growth_updates')
          .select()
          .eq('user_id', currentUser!.id);

      setState(() {
        treesPlanted = trees.length;
        treesVerified = trees.where((t) => t['status'] == 'verified').length;
        growthUpdates = growth.length;
        isStatsLoading = false;
      });
    } catch (e) {
      debugPrint("Stats error: $e");
      isStatsLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    String memberSince = "Unknown";
    if (currentUser?.createdAt != null) {
      memberSince = DateFormat(
        'MMMM yyyy',
      ).format(DateTime.parse(currentUser!.createdAt));
    }

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('profiles')
          .stream(primaryKey: ['id'])
          .eq('id', currentUser?.id ?? ''),
      builder: (context, snapshot) {
        String displayName = "Green User";
        String? base64Image;

        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final profile = snapshot.data!.first;
          displayName = profile['full_name'] ?? "Green User";
          base64Image = profile['avatar_url'] ?? profile['profile_image'];
        }

        return Scaffold(
          backgroundColor: lightBgColor,
          body: RefreshIndicator(
            onRefresh: _fetchStats,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(displayName, base64Image, memberSince),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionTitle("My Contributions"),
                        _statsCard(),
                        const SizedBox(height: 25),
                        _sectionTitle("Settings"),
                        _settingsCard(),
                        const SizedBox(height: 30),
                        _logoutButton(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // UI

  Widget _buildHeader(String name, String? image, String date) {
    return Container(
      padding: const EdgeInsets.only(top: 60, bottom: 40),
      decoration: BoxDecoration(
        color: primaryGreen,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              Text(
                "Profile",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          CircleAvatar(
            radius: 55,
            backgroundColor: Colors.white,
            child: CircleAvatar(
              radius: 52,
              backgroundColor: Colors.grey[200],
              backgroundImage: image != null && image.isNotEmpty
                  ? MemoryImage(base64Decode(image))
                  : null,
              child: image == null || image.isEmpty
                  ? const Icon(Icons.person, size: 60)
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            currentUser?.email ?? "",
            style: const TextStyle(color: Colors.white70),
          ),
          Text(
            "Member since $date",
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _statsCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: _cardDecoration(),
      child: isStatsLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _statRow(Icons.park, "Trees Planted", treesPlanted),
                const Divider(),
                _statRow(Icons.check_circle, "Trees Verified", treesVerified),
                const Divider(),
                _statRow(Icons.edit_note, "Growth Updates", growthUpdates),
              ],
            ),
    );
  }

  Widget _settingsCard() {
    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text("Edit Profile"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton.icon(
        onPressed: () async {
          await supabase.auth.signOut();
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false,
            );
          }
        },
        icon: const Icon(Icons.logout, color: Colors.red),
        label: const Text(
          "Logout",
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _statRow(IconData icon, String label, int value) {
    return Row(
      children: [
        Icon(icon, color: primaryGreen),
        const SizedBox(width: 15),
        Text(label),
        const Spacer(),
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: primaryGreen,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: titleBlue,
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
      ],
    );
  }
}
