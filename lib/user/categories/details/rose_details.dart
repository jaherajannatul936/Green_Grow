import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RoseDetailsScreen extends StatelessWidget {
  const RoseDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);
    const Color bgGrey = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bgGrey,
      body: Column(
        children: [
          // --- Header Section (Matching image_311163.png) ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 60,
              bottom: 25,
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
                      "Rose",
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      "Flowering Plants",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // --- Scrollable Content ---
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Main Image Card ---
                  ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Image.network(
                      "https://images.unsplash.com/photo-1518709268805-4e9042af9f23?q=80&w=3084&auto=format&fit=crop",
                      height: 250,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // --- Description Card ---
                  _buildSectionCard(
                    title: "Description",
                    content:
                        "Roses are among the most popular and widely cultivated flowering plants. Known for their beautiful blooms and fragrant scent, they come in various colors and varieties. Ideal for gardens and ornamental purposes.",
                  ),
                  const SizedBox(height: 20),

                  // --- Growth & Care Information Card ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Growth & Care Information",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF002B49),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _buildCareRow(
                          icon: Icons.opacity,
                          iconColor: Colors.blue,
                          bgColor: Colors.blue.withValues(alpha: 0.1),
                          title: "Watering",
                          subtitle: "2-3 times per week",
                        ),
                        _buildCareRow(
                          icon: Icons.wb_sunny_outlined,
                          iconColor: Colors.orange,
                          bgColor: Colors.orange.withValues(alpha: 0.1),
                          title: "Sunlight",
                          subtitle: "6-8 hours of direct sunlight",
                        ),
                        _buildCareRow(
                          icon: Icons.eco_outlined,
                          iconColor: Colors.green,
                          bgColor: Colors.green.withValues(alpha: 0.1),
                          title: "Soil Type",
                          subtitle: "Well-drained, loamy soil with pH 6.0-6.5",
                        ),
                        _buildCareRow(
                          icon: Icons.thermostat,
                          iconColor: Colors.deepOrangeAccent,
                          bgColor: Colors.deepOrangeAccent.withValues(alpha: 0.1),
                          title: "Temperature",
                          subtitle: "15-25°C (59-77°F)",
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- Growth Tips Card (Matching image_311185.png) ---
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FAF4), // Light green tint
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text("💡", style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 10),
                            Text(
                              "Growth Tips",
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF006D2C),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        _buildTipItem(
                          "Prune regularly to encourage new growth",
                        ),
                        _buildTipItem(
                          "Apply organic fertilizer monthly during growing season",
                        ),
                        _buildTipItem(
                          "Monitor for pests like aphids and treat promptly",
                        ),
                        _buildTipItem("Mulch around base to retain moisture"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // --- Add to My Plants Button ---
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () {
                        // Action for Add to My Plants
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        "Add to My Plants",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper for Description Section
  Widget _buildSectionCard({required String title, required String content}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF002B49),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // Helper for Care Info Row
  Widget _buildCareRow({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper for Growth Tips List
  Widget _buildTipItem(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: Color(0xFF00A844)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF004D23),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
