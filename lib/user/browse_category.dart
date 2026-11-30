import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:green_grow/user/categories/cacti_succulents.dart';
import 'package:green_grow/user/categories/edible_plants.dart';
import 'package:green_grow/user/categories/flowering_plants.dart';
import 'package:green_grow/user/categories/fruit_trees.dart';
import 'package:green_grow/user/categories/ground_plants.dart';
import 'package:green_grow/user/categories/herbs_medicinal.dart';
import 'package:green_grow/user/categories/shrubs_category.dart';
import 'package:green_grow/user/categories/trees_category.dart';
import 'package:green_grow/user/categories/vegetables_crops.dart';

class BrowseCategoryScreen extends StatelessWidget {
  const BrowseCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);
    const Color iconBoxBg = Color(0xFFE8F5E9); 
    const Color scaffoldBg = Color(0xFFF8F9FA);

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: Column(
        children: [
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
                      "Browse by Category",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.only(left: 60, top: 5),
                  child: Text(
                    "Explore different plant types",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(20),
              crossAxisCount: 2,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              childAspectRatio: 0.85,
              children: [
                _buildCategoryCard(
                  context,
                  icon: Icons.local_florist_outlined,
                  title: "Flowering Plants",
                  subtitle: "Rose, Hibiscus,\nMarigold, Jasmine",
                  iconBoxBg: iconBoxBg,
                  destination: const FloweringPlantsScreen(), // Navigate korbe
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.apple_outlined,
                  title: "Fruit Trees",
                  subtitle: "Mango, Jackfruit, Litchi,\nGuava",
                  iconBoxBg: iconBoxBg,
                  destination: const FruitTreesScreen(),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.grass_outlined,
                  title: "Vegetables & Crops",
                  subtitle: "Rice, Tomato, Eggplant,\nChili",
                  iconBoxBg: iconBoxBg,
                  destination: const VegetablesCropsScreen(),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.eco_outlined,
                  title: "Herbs & Medicinal Plants",
                  subtitle: "Tulsi, Neem, Aloe Vera",
                  iconBoxBg: iconBoxBg,
                  destination: const HerbsMedicinalScreen(),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.park_outlined,
                  title: "Trees",
                  subtitle: "Forest, Shade & Fruit\nTrees",
                  iconBoxBg: iconBoxBg,
                  destination: const TreesCategoryScreen(),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.wb_sunny_outlined,
                  title: "Shrubs",
                  subtitle: "Decorative & Bush\nPlants",
                  iconBoxBg: iconBoxBg,
                  destination: const ShrubsCategoryScreen(),
                ),
                _buildCategoryCard(
                  context, 
                  icon: Icons.eco_outlined, 
                  title: "Grround Plants", 
                  subtitle: "Pumpkin, Gourd Varieties", 
                  iconBoxBg: iconBoxBg,
                  destination: const GroundPlantsScreen(),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.psychology_alt_outlined,
                  title: "Cacti & Succulents",
                  subtitle: "Indoor & Low-Water\nPlants",
                  iconBoxBg: iconBoxBg,
                  destination: const CactiSucculentsScreen(),
                ),
                _buildCategoryCard(
                  context,
                  icon: Icons.eco_outlined, 
                  title: "Edible Plants", 
                  subtitle: "Leafy Greens & Food Plants", 
                  iconBoxBg: iconBoxBg,
                  destination: const EdiblePlantsScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconBoxBg,
    Widget? destination, 
  }) {
    return GestureDetector(
      onTap: () {
        if (destination != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("$title screen is coming soon!")),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03), // Fixed deprecation
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon Container
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconBoxBg,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: const Color(0xFF00A844), size: 30),
            ),
            const SizedBox(height: 12),
            // Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF002B49),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // Subtitle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}