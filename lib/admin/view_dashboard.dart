import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewDashboardScreen extends StatefulWidget {
  const ViewDashboardScreen({super.key});

  @override
  State<ViewDashboardScreen> createState() => _ViewDashboardScreenState();
}

class _ViewDashboardScreenState extends State<ViewDashboardScreen> {
  final supabase = Supabase.instance.client;
  bool _isLoading = true;

  // Dashboard values
  int totalTrees = 0;
  int totalContributors = 0;
  int totalRegions = 0;
  double successRate = 0.0;

  // Impact metrics
  double co2Sequestration = 0.0;
  double oxygenProduction = 0.0;
  double areaCovered = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    try {
      setState(() => _isLoading = true);

      // Fetch trees
      final List<dynamic> treesData = await supabase.from('trees').select();

      int verifiedTrees = 0;
      Set<String> uniqueUsers = {};
      Set<String> regions = {};

      for (final tree in treesData) {
        // Verified trees
        if (tree['status'] == 'verified') {
          verifiedTrees++;
        }

        // Unique contributors
        if (tree['user_id'] != null) {
          uniqueUsers.add(tree['user_id'].toString());
        }

        // Unique regions
        if (tree['location'] != null &&
            tree['location'].toString().isNotEmpty) {
          regions.add(tree['location'].toString());
        }
      }

      // Calculations
      totalTrees = treesData.length;
      totalContributors = uniqueUsers.length;
      totalRegions = regions.length;
      successRate = totalTrees == 0 ? 0 : (verifiedTrees / totalTrees) * 100;

      // Environmental impact calculations
      co2Sequestration = verifiedTrees * 22.0; // kg/year
      oxygenProduction = verifiedTrees * 98.0; // kg/year
      areaCovered = verifiedTrees * 6.5; // sq meters

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Dashboard Error: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryGreen))
          : Column(
              children: [
                _buildHeader(context, primaryGreen),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _fetchDashboardData,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 1.1,
                          children: [
                            _buildMetricCard(
                              "$totalTrees",
                              "Total Trees",
                              Icons.park_outlined,
                              const Color(0xFFE8F5E9),
                              primaryGreen,
                            ),
                            _buildMetricCard(
                              "$totalContributors",
                              "Contributors",
                              Icons.group_outlined,
                              const Color(0xFFE0F2FE),
                              Colors.blue,
                            ),
                            _buildMetricCard(
                              "${successRate.toStringAsFixed(1)}%",
                              "Success Rate",
                              Icons.trending_up,
                              const Color(0xFFFEF3C7),
                              Colors.orange,
                            ),
                            _buildMetricCard(
                              "$totalRegions",
                              "Regions",
                              Icons.map_outlined,
                              const Color(0xFFF3E5F5),
                              Colors.purple,
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        Text(
                          "Environmental Impact",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 15),
                        _buildImpactCard(
                          "CO₂ Sequestration",
                          "${co2Sequestration.toStringAsFixed(0)} kg/year",
                          "Estimated carbon dioxide absorbed.",
                          Icons.cloud_outlined,
                          const Color(0xFFE0F2FE),
                          Colors.blue,
                        ),
                        _buildImpactCard(
                          "Oxygen Production",
                          "${oxygenProduction.toStringAsFixed(0)} kg/year",
                          "Estimated oxygen released.",
                          Icons.air,
                          const Color(0xFFF0FDF4),
                          primaryGreen,
                        ),
                        _buildImpactCard(
                          "Area Covered",
                          "${areaCovered.toStringAsFixed(0)} sq. meters",
                          "Total estimated canopy area.",
                          Icons.straighten,
                          const Color(0xFFFFF7ED),
                          Colors.deepOrange,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // ================= UI HELPERS =================

  Widget _buildHeader(BuildContext context, Color primaryGreen) {
    return Container(
      padding: const EdgeInsets.only(top: 60, bottom: 25, left: 20, right: 20),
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
                "View Dashboard",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                "Environmental impact metrics",
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String value,
    String label,
    IconData icon,
    Color bg,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildImpactCard(
    String title,
    String value,
    String desc,
    IconData icon,
    Color bg,
    Color iconColor,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: iconColor,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  desc,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
