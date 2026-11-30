import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HerbsMedicinalScreen extends StatelessWidget {
  const HerbsMedicinalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);
    const Color bgGrey = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: bgGrey,
      body: Column(
        children: [
          // --- Header Section (Matching image_236ea1.png) ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
            decoration: const BoxDecoration(
              color: primaryGreen,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Text(
                      "Herbs & Medicinal Plants",
                      style: GoogleFonts.poppins(
                        fontSize: 22, // Space rakhar jonno font halka choto kora hoyeche
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 60, top: 5),
                  child: Text(
                    "Explore plants in this category",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          // --- Herbs & Medicinal Plants List ---
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              children: [
                _buildPlantCard(
                  context,
                  name: "Tulsi (Holy Basil)",
                  description: "Sacred plant with medicinal properties",
                  imageUrl: "https://images.unsplash.com/photo-1615485290382-441e4d049cb5?q=80&w=1000&auto=format&fit=crop",
                ),
                _buildPlantCard(
                  context,
                  name: "Neem",
                  description: "Powerful medicinal tree with many uses",
                  imageUrl: "https://images.unsplash.com/photo-1596434442750-f38b813f06af?q=80&w=1000&auto=format&fit=crop",
                ),
                _buildPlantCard(
                  context,
                  name: "Aloe Vera",
                  description: "Succulent with healing properties",
                  imageUrl: "https://images.unsplash.com/photo-1596547609652-9cf5d8d76921?q=80&w=1000&auto=format&fit=crop",
                ),
                _buildPlantCard(
                  context,
                  name: "Mint",
                  description: "Aromatic herb for culinary and medicinal use",
                  imageUrl: "https://images.unsplash.com/photo-1628556270448-4d4e4148e1b1?q=80&w=1000&auto=format&fit=crop",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper: Plant Card Widget (Matching Design) ---
  Widget _buildPlantCard(
    BuildContext context, {
    required String name,
    required String description,
    required String imageUrl,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(12),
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
      child: Row(
        children: [
          // Image Section
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              imageUrl,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 100,
                height: 100,
                color: const Color(0xFFF2F2F2),
                child: Icon(Icons.image_outlined, color: Colors.grey[400], size: 40),
              ),
            ),
          ),
          const SizedBox(width: 15),
          // Text & Button Section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF002B49),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                // Full Width View Details Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00A844),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      "View Details",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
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