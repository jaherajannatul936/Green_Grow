import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class OverallStatisticsScreen extends StatefulWidget {
  const OverallStatisticsScreen({super.key});

  @override
  State<OverallStatisticsScreen> createState() => _OverallStatisticsScreenState();
}

class _OverallStatisticsScreenState extends State<OverallStatisticsScreen> {
  static const Color primaryGreen = Color(0xFF00A844);
  static const Color scaffoldBg = Color(0xFFF8F9FA);
  static const Color titleBlue = Color(0xFF002B49);

  final supabase = Supabase.instance.client;

  int totalUsers = 0;
  int totalPlantations = 0;
  int newThisWeek = 0;
  int verifiedTrees = 0;
  int pendingTrees = 0;
  int rejectedTrees = 0;
  int dau = 0, wau = 0, mau = 0;

  Map<String, int> monthlyData = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAllStats();
  }

  Future<void> _fetchAllStats() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final now = DateTime.now().toUtc();
      final startOfToday = DateTime(now.year, now.month, now.day).toIso8601String();
      final startOfWeek = now.subtract(const Duration(days: 7)).toIso8601String();
      final startOfMonth = now.subtract(const Duration(days: 30)).toIso8601String();

      final treesResponse = await supabase.from('trees').select();
      final usersResponse = await supabase.from('users').select();

      final List<dynamic> trees = treesResponse;
      final List<dynamic> users = usersResponse;

      // Trees 
      int vCount = 0, pCount = 0, rCount = 0, weekCount = 0;
      for (var tree in trees) {
        String status = tree['status'] ?? 'pending';
        if (status == 'verified') {
          vCount++;
        } else if (status == 'rejected') {
          rCount++;
        } else {
          pCount++;
        }

        DateTime createdAt = DateTime.parse(tree['created_at']);
        if (createdAt.isAfter(DateTime.parse(startOfWeek))) {
          weekCount++;
        }
      }

      // Users registered in each period
      int dCount = 0, wCount = 0, mCount = 0;
      for (var user in users) {
        if (user['created_at'] != null) {
          DateTime createdDate = DateTime.parse(user['created_at']);
          if (createdDate.isAfter(DateTime.parse(startOfToday))) {
            dCount++;
          }
          if (createdDate.isAfter(DateTime.parse(startOfWeek))) {
            wCount++;
          }
          if (createdDate.isAfter(DateTime.parse(startOfMonth))) {
            mCount++;
          }
        }
      }

      if (mounted) {
        setState(() {
          totalUsers = users.length;
          totalPlantations = trees.length;
          verifiedTrees = vCount;
          pendingTrees = pCount;
          rejectedTrees = rCount;
          newThisWeek = weekCount;
          dau = dCount;
          wau = wCount;
          mau = mCount;
          monthlyData = _calculateMonthlyTrend(trees);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error Fetching Stats: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  Map<String, int> _calculateMonthlyTrend(List<dynamic> docs) {
    Map<String, int> trend = {};
    for (int i = 5; i >= 0; i--) {
      String monthName = DateFormat('MMM').format(DateTime.now().subtract(Duration(days: i * 30)));
      trend[monthName] = 0;
    }

    for (var doc in docs) {
      if (doc['created_at'] != null) {
        String month = DateFormat('MMM').format(DateTime.parse(doc['created_at']));
        if (trend.containsKey(month)) {
          trend[month] = trend[month]! + 1;
        }
      }
    }
    return trend;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryGreen))
          : RefreshIndicator(
              onRefresh: _fetchAllStats,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle("General Overview"),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 15,
                            mainAxisSpacing: 15,
                            childAspectRatio: 1.3,
                            children: [
                              _buildStatCard("Total Users", totalUsers.toString(), Icons.people, Colors.blue),
                              _buildStatCard("Total Trees", totalPlantations.toString(), Icons.park, primaryGreen),
                              _buildStatCard("New (Week)", newThisWeek.toString(), Icons.trending_up, Colors.orange),
                              _buildStatCard("New Today", dau.toString(), Icons.bolt, Colors.purple),
                            ],
                          ),
                          const SizedBox(height: 25),
                          _buildSectionTitle("Tree Verification Status"),
                          _buildStatusBreakdown(),
                          const SizedBox(height: 25),
                          _buildSectionTitle("New User Registrations"),
                          _buildEngagementStats(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
      decoration: const BoxDecoration(
        color: primaryGreen,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 10),
          Text(
            "Overall Statistics",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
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

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(title, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildStatusBreakdown() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _buildStatusBar("Verified", verifiedTrees, totalPlantations, Colors.green),
          const SizedBox(height: 15),
          _buildStatusBar("Pending", pendingTrees, totalPlantations, Colors.orange),
          const SizedBox(height: 15),
          _buildStatusBar("Rejected", rejectedTrees, totalPlantations, Colors.red),
        ],
      ),
    );
  }

  Widget _buildStatusBar(String label, int count, int total, Color color) {
    double percentage = total == 0 ? 0 : count / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.poppins(fontSize: 14)),
            Text(count.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 5),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: color.withValues(alpha: 0.1),
          color: color,
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }

  Widget _buildEngagementStats() {
    return Row(
      children: [
        _buildEngagementItem("Today", dau, "New users"),
        _buildEngagementItem("7 Days", wau, "New users"),
        _buildEngagementItem("30 Days", mau, "New users"),
      ],
    );
  }

  Widget _buildEngagementItem(String label, int value, String period) {
    return Expanded(
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Text(value.toString(), style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: primaryGreen)),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text(period, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}