import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GraftingGuidelineScreen extends StatelessWidget {
  const GraftingGuidelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Column(
        children: [
          //  Custom Header 
          Container(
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
                      "Grafting Guideline",
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      "Comprehensive guide for successful grafting",
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Agricultural Learning Banner 
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Agricultural Learning",
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Master the technique of grafting to propagate and improve your plants with professional methods.",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                // What is Grafting Section
                _buildInfoCard(
                  icon: Icons.menu_book_rounded,
                  title: "What is Grafting?",
                  content:
                      "Grafting is a horticultural technique where tissues of plants are joined so as to continue their growth together. The upper part (scion) is joined with the lower part (rootstock) to create a single plant with desirable characteristics from both.",
                  color: primaryGreen,
                ),

                const SizedBox(height: 20),

                // Best Time / Season Section 
                _buildInfoCard(
                  icon: Icons.wb_sunny_outlined,
                  title: "Best Time / Season",
                  content:
                      "Late winter or early spring is the ideal time for most grafting. This is when the rootstock is just starting to wake up from dormancy (sap starts flowing), but the scion buds are still dormant.",
                  color: Colors.orange,
                ),

                const SizedBox(height: 20),

                //  Suitable Tree Types Section 
                _buildMethodsCard(
                  title: "Suitable Tree Types",
                  icon: Icons.park_outlined,
                  items: [
                    {
                      "title": "Fruit Trees:",
                      "desc": "Mango, Apple, Citrus, Pear, Peach, Plum.",
                    },
                    {
                      "title": "Nut Trees:",
                      "desc": "Walnut, Pecan, Almond, Chestnut.",
                    },
                    {
                      "title": "Ornamental:",
                      "desc": "Roses, Camellias, Hibiscus, Japanese Maples.",
                    },
                    {
                      "title": "Vines:",
                      "desc": "Grapes and some varieties of Ivy.",
                    },
                  ],
                ),

                const SizedBox(height: 20),

                //Grafting Methods Section
                _buildMethodsCard(
                  title: "Grafting Methods",
                  icon: Icons.architecture_rounded,
                  items: [
                    {
                      "title": "Whip and Tongue:",
                      "desc":
                          "Best for joining stems of equal diameter (very strong bond).",
                    },
                    {
                      "title": "Cleft Graft:",
                      "desc":
                          "Commonly used when the rootstock is much larger than the scion.",
                    },
                    {
                      "title": "Budding (T-Bud):",
                      "desc":
                          "Inserting a single bud under the bark of the rootstock.",
                    },
                    {
                      "title": "Side-Veneer Graft:",
                      "desc": "Used for many potted plants and evergreens.",
                    },
                  ],
                ),

                const SizedBox(height: 25),

                // Tools Required Section 
                Text(
                  "🛠️ Tools Required",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 12),
                _buildToolsGrid(),

                const SizedBox(height: 25),

                // Safety First Section 
                _buildInfoCard(
                  icon: Icons.gpp_maybe_outlined,
                  title: "⚠️ Safety First",
                  content:
                      "• Always cut away from your body to avoid injury.\n• Keep tools razor-sharp; dull blades require more force and are more dangerous.\n• Use a first-aid kit nearby.\n• Sterilize blades with alcohol between every graft to prevent spreading diseases.",
                  color: Colors.redAccent,
                ),

                const SizedBox(height: 20),

                //  Risk Factors Section 
                _buildMethodsCard(
                  title: "Risk Factors",
                  icon: Icons.warning_amber_rounded,
                  items: [
                    {
                      "title": "Graft Incompatibility:",
                      "desc": "Scion and rootstock fail to fuse properly.",
                    },
                    {
                      "title": "Pathogen Entry:",
                      "desc":
                          "Fungi or bacteria entering through the open cut.",
                    },
                    {
                      "title": "Environmental Stress:",
                      "desc":
                          "Extreme heat drying out the graft union before it heals.",
                    },
                  ],
                ),

                const SizedBox(height: 25),

                //  Visual Representation 
                Text(
                  "Visual Representation",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    image: const DecorationImage(
                      image: NetworkImage(
                        'https://images.unsplash.com/photo-1599684532035-f7381062f3f7?q=80&w=2070',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //  Standard Info Card 
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 15),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF002B49),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            content,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  //  Methods/List Card 
  Widget _buildMethodsCard({
    required String title,
    required IconData icon,
    required List<Map<String, String>> items,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: const Color(0xFF00A844), size: 24),
              ),
              const SizedBox(width: 15),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF002B49),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(Icons.circle, size: 6, color: Colors.green),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 13,
                          height: 1.4,
                        ),
                        children: [
                          TextSpan(
                            text: "${item['title']} ",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: item['desc']),
                        ],
                      ),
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

  // --- Helper: Tools Grid ---
  Widget _buildToolsGrid() {
    final tools = [
      {'name': 'Grafting Knife', 'icon': Icons.colorize},
      {'name': 'Grafting Tape', 'icon': Icons.strikethrough_s},
      {'name': 'Pruning Shears', 'icon': Icons.content_cut},
      {'name': 'Sterilizer', 'icon': Icons.clean_hands_outlined},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.5,
      ),
      itemCount: tools.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 5,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                tools[index]['icon'] as IconData,
                color: const Color(0xFF00A844),
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(
                tools[index]['name'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
