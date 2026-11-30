import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;
  List<dynamic> leaderboardUsers = [];

  String myRank = "-";
  int myTreeCount = 0;

  @override
  void initState() {
    super.initState();
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    try {
      final currentUserId = supabase.auth.currentUser!.id;

      final List<dynamic> data = await supabase.rpc('get_leaderboard');

      int rank = 1;

      for (final user in data) {
        if (user['user_id'] == currentUserId) {
          myRank = rank.toString();
          myTreeCount = (user['tree_count'] as num).toInt(); 
          user['isMe'] = true;
        } else {
          user['isMe'] = false;
        }
        rank++;
      }

      setState(() {
        leaderboardUsers = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Leaderboard error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);
    const Color bg = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bg,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryGreen))
          : Column(
              children: [
                _header(primaryGreen),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: leaderboardUsers.isEmpty
                        ? const Center(child: Text("No data found"))
                        : ListView.builder(
                            itemCount: leaderboardUsers.length,
                            itemBuilder: (context, index) {
                              final u = leaderboardUsers[index];
                              return _tile(
                                rank: index + 1,
                                name: u['name'],
                                count: (u['tree_count'] as num)
                                    .toInt(), 
                                isMe: u['isMe'] == true,
                                green: primaryGreen,
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
    );
  }

  // UI

  Widget _header(Color green) {
    return Container(
      padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
      decoration: BoxDecoration(
        color: green,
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
                "Leaderboard",
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Color(0xFF00A844), size: 32),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("You", style: TextStyle(color: Colors.white)),
                      Text(
                        "Rank: #$myRank",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    const Icon(Icons.park, color: Colors.white),
                    Text(
                      "$myTreeCount Trees",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile({
    required int rank,
    required String name,
    required int count,
    required bool isMe,
    required Color green,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFFE8F5E9) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isMe ? Border.all(color: green) : null,
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          Text("#$rank", style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name + (isMe ? " (Me)" : ""),
              style: GoogleFonts.poppins(
                fontWeight: isMe ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
          const Icon(Icons.park, size: 18, color: Colors.green),
          const SizedBox(width: 5),
          Text(
            "$count",
            style: TextStyle(fontWeight: FontWeight.bold, color: green),
          ),
        ],
      ),
    );
  }
}
