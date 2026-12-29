import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TotalContributionScreen extends StatefulWidget {
  const TotalContributionScreen({super.key});

  @override
  State<TotalContributionScreen> createState() =>
      _TotalContributionScreenState();
}

class _TotalContributionScreenState extends State<TotalContributionScreen> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;

  int totalContributions = 0;
  int totalContributors = 0;

  List<Map<String, dynamic>> contributors = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final results = await Future.wait([
        supabase.from('contributions').select('user_id,amount'),
        supabase.from('users').select('id,name,email'),
      ]);
      final List<dynamic> contributions = results[0] as List<dynamic>;
      final List<dynamic> users = results[1] as List<dynamic>;
      final userNames = <String, String>{};
      for (final user in users) {
        final id = user['id']?.toString();
        if (id == null) continue;
        final name = user['name']?.toString().trim();
        final email = user['email']?.toString().trim();
        userNames[id] = name?.isNotEmpty == true
            ? name!
            : (email?.isNotEmpty == true ? email! : 'Unknown User');
      }

      final Map<String, Map<String, int>> userStats = {};
      var contributionTotal = 0;
      for (final contribution in contributions) {
        final userId = contribution['user_id']?.toString();
        if (userId == null || userId.isEmpty) continue;
        final amount = (contribution['amount'] as num?)?.toInt() ?? 0;
        contributionTotal += amount;
        userStats.putIfAbsent(userId, () => {'amount': 0, 'records': 0});
        userStats[userId]!['amount'] = userStats[userId]!['amount']! + amount;
        userStats[userId]!['records'] = userStats[userId]!['records']! + 1;
      }

      final List<Map<String, dynamic>> rankedList = [];
      userStats.forEach((userId, stats) {
        rankedList.add({
          'userId': userId,
          'name': userNames[userId] ?? 'Unknown User',
          'amount': stats['amount'],
          'records': stats['records'],
        });
      });
      rankedList.sort((a, b) => b['amount'].compareTo(a['amount']));

      if (mounted) {
        setState(() {
          totalContributions = contributionTotal;
          totalContributors = rankedList.length;
          contributors = rankedList;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("TotalContribution Error: $e");
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryGreen))
          : Column(
              children: [
                _buildHeader(context, primaryGreen),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadData,
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Row(
                          children: [
                            _buildSummaryCard(
                              totalContributions.toString(),
                              "Total Contributions",
                              Icons.volunteer_activism,
                              primaryGreen,
                            ),
                            const SizedBox(width: 15),
                            _buildSummaryCard(
                              totalContributors.toString(),
                              "Contributors",
                              Icons.people,
                              Colors.blue,
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        Text(
                          "Top Contributors",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        contributors.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.only(top: 40),
                                  child: Text("No contributors found"),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: contributors.length,
                                itemBuilder: (context, index) {
                                  return _buildContributorCard(
                                    contributors[index],
                                    index + 1,
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // UI

  Widget _buildHeader(BuildContext context, Color color) {
    return Container(
      padding: const EdgeInsets.only(top: 60, bottom: 25, left: 15, right: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Text(
            "Total Contribution",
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

  Widget _buildSummaryCard(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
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
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContributorCard(Map<String, dynamic> data, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF00A844),
                child: Text(
                  "#$rank",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  data['name'],
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _statBox("Amount", data['amount'], Colors.green),
              _statBox("Records", data['records'], Colors.blue),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statBox(String label, int value, Color color) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value.toString(),
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }
}
