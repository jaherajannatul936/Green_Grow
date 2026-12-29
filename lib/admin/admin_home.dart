import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_grow/admin/new_verify.dart';
import 'package:green_grow/admin/growth_updates.dart';
import 'package:green_grow/admin/new_tree_page.dart';
import 'package:green_grow/admin/overall_statistics.dart';
import 'package:green_grow/admin/total_contribution.dart';
import 'package:green_grow/admin/view_dashboard.dart';
import 'package:green_grow/admin/user_management.dart';
import 'package:green_grow/admin/botanist_questions.dart';
import 'package:green_grow/screens/login.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  final supabase = Supabase.instance.client;
  bool _isLoading = true;
  String _adminName = 'Administrator';
  int _pendingVerifications = 0;
  int _growthUpdates = 0;
  int _totalTrees = 0;
  int _contributors = 0;
  int _regions = 0;
  int _totalUsers = 0;
  int _pendingQuestions = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final results = await Future.wait([
        supabase.from('users').select('id,name,role'),
        supabase.from('trees').select('status,user_id,location'),
        supabase.from('growth_updates').select('status'),
        supabase.from('botanist_questions').select('status'),
      ]);
      final users = results[0] as List<dynamic>;
      final trees = results[1] as List<dynamic>;
      final growthUpdates = results[2] as List<dynamic>;
      final questions = results[3] as List<dynamic>;
      final currentUserId = supabase.auth.currentUser?.id;
      final currentUser = users
          .cast<Map<String, dynamic>>()
          .where((user) => user['id'] == currentUserId)
          .firstOrNull;
      final contributorIds = trees
          .map((tree) => tree['user_id']?.toString())
          .whereType<String>()
          .toSet();
      final regions = trees
          .map((tree) => tree['location']?.toString().trim())
          .where((location) => location != null && location.isNotEmpty)
          .toSet();

      if (!mounted) return;
      setState(() {
        _adminName = currentUser?['name']?.toString().trim().isNotEmpty == true
            ? currentUser!['name'].toString()
            : 'Administrator';
        _pendingVerifications = trees
            .where((tree) => tree['status'] == 'pending')
            .length;
        _growthUpdates = growthUpdates
            .where((update) => update['status'] == 'pending')
            .length;
        _totalTrees = trees.length;
        _contributors = contributorIds.length;
        _regions = regions.length;
        _totalUsers = users.length;
        _pendingQuestions = questions
            .where((question) => question['status'] == 'pending')
            .length;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Admin dashboard load error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);
    const Color iconBgColor = Color(0xFFE8F5E9);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          // --- Custom AppBar Section ---
          Container(
            padding: const EdgeInsets.only(
              top: 60,
              bottom: 30,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Colors.white24,
                      child: Icon(Icons.shield_outlined, color: Colors.white),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Admin Panel",
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          _isLoading ? 'Loading administrator...' : _adminName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                // Logout Button
                ElevatedButton(
                  onPressed: _logout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white24,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          //  Admin Tools Section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Admin Tools",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.95,
                      children: [
                        _buildAdminCard(
                          context,
                          icon: Icons.check_circle_outline,
                          title: "New Verify",
                          subtitle: "$_pendingVerifications pending",
                          count: _pendingVerifications,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NewVerifyScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdminCard(
                          context,
                          icon: Icons.manage_accounts_outlined,
                          title: "User Management",
                          subtitle: "$_totalUsers accounts",
                          count: _totalUsers,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const UserManagementScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdminCard(
                          context,
                          icon: Icons.trending_up,
                          title: "Growth Updates",
                          subtitle: "$_growthUpdates pending",
                          count: _growthUpdates,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const GrowthUpdatesScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdminCard(
                          context,
                          icon: Icons.question_answer_outlined,
                          title: "Botanist Questions",
                          subtitle: "$_pendingQuestions pending",
                          count: _pendingQuestions,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BotanistQuestionsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdminCard(
                          context,
                          icon: Icons.park_outlined,
                          title: "New Tree",
                          subtitle: "$_totalTrees total trees",
                          count: _totalTrees,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NewTreePage(),
                              ),
                            );
                          },
                        ),
                        _buildAdminCard(
                          context,
                          icon: Icons.person_add_alt_1_outlined,
                          title: "Total Contribution",
                          subtitle: "$_contributors contributors",
                          count: _contributors,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const TotalContributionScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdminCard(
                          context,
                          icon: Icons.grid_view_outlined,
                          title: "View Dashboard",
                          subtitle: "$_regions regions",
                          count: _regions,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ViewDashboardScreen(),
                              ),
                            );
                          },
                        ),
                        _buildAdminCard(
                          context,
                          icon: Icons.bar_chart_rounded,
                          title: "Overall Statistics",
                          subtitle: "$_totalUsers users",
                          count: _totalUsers,
                          iconColor: primaryGreen,
                          bgColor: iconBgColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const OverallStatisticsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widget (Updated with InkWell for click effect) ---
  Widget _buildAdminCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color bgColor,
    int? count,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03), // Error fixed
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icon, color: iconColor, size: 30),
                ),
                const SizedBox(height: 15),
                if (count != null)
                  Text(
                    count.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: iconColor,
                    ),
                  ),
                if (count != null) const SizedBox(height: 4),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF002B49),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
