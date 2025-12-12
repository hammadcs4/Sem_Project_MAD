import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:furniture/screens/furniture_category_screen.dart';
import 'package:furniture/services/firebase_service.dart';
import 'package:furniture/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final List<String> categories = [
    'Sofas',
    'Beds',
    'Chairs',
    'Lamps',
    'Tables',
  ];

  final List<Map<String, dynamic>> recommendedItems = [
    {
      'name': 'Modern Sofa',
      'price': '\$300',
      'image': 'assets/images/ms2.jpeg',
    },
    {'name': 'Queen Bed', 'price': '\$500', 'image': 'assets/images/qb.jpeg'},
    {
      'name': 'Office Chair',
      'price': '\$120',
      'image': 'assets/images/oc.jpeg',
    },
    {
      'name': 'LED Lamp',
      'price': '\$80',
      'image': 'assets/images/ledlampog.jpeg',
    },
    {
      'name': 'Coffee Table',
      'price': '\$180',
      'image': 'assets/images/ct.jpeg',
    },
    {'name': 'Desk Lamp', 'price': '\$50', 'image': 'assets/images/ledl.jpeg'},
  ];

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    print(
      'HomeScreen: Current user: ${_firebaseService.getCurrentUser()?.uid}',
    );
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final padding = screenWidth * 0.04;
    final fontScale = isTablet ? 1.2 : 1.0;
    final crossAxisCount =
        screenWidth > 800
            ? 4
            : screenWidth > 600
            ? 3
            : 2;

    return Scaffold(
      backgroundColor: const Color(0xFFF5E8C7), // Light brownish
      drawer: _buildDrawer(context, fontScale, padding),
      appBar: AppBar(
        title: Text(
          'HF Furniture Store',
          style: GoogleFonts.roboto(
            fontSize: 20 * fontScale,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.deepPurple,
        elevation: 4,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: padding),
                Center(
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/hf.jpeg',
                        width: isTablet ? 300 : 200,
                        height: isTablet ? 300 : 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: padding * 1.5),
                Text(
                  'Welcome to HF Furnitures, your premier destination for stylish and affordable home furnishings since 2010. We specialize in crafting high-quality furniture that blends modern design with timeless elegance, ensuring every piece transforms your living space into a haven of comfort and beauty...',
                  style: GoogleFonts.lora(
                    fontSize: 16 * fontScale,
                    color: const Color(0xFF4A4A4A),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: padding),
                Divider(
                  color: const Color(0xFFD4A373),
                  thickness: 1.5,
                  indent: padding,
                  endIndent: padding,
                ),
                SizedBox(height: padding),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SizedBox(
                    height: isTablet ? 60 : 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder:
                          (context, index) => Padding(
                            padding: EdgeInsets.only(right: padding / 2),
                            child: GestureDetector(
                              onTapDown: (_) {
                                setState(() {
                                  _controller.reset();
                                  _controller.forward();
                                });
                              },
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (_) => FurnitureCategoryScreen(
                                          category: categories[index],
                                        ),
                                  ),
                                );
                              },
                              child: ScaleTransition(
                                scale: Tween<double>(
                                  begin: 0.95,
                                  end: 0.95,
                                ).animate(
                                  CurvedAnimation(
                                    parent: _controller,
                                    curve: Curves.easeInOut,
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color.fromARGB(
                                          255,
                                          190,
                                          138,
                                          40,
                                        ), // Lighter purple start
                                        Color(
                                          0xFFE1BEE7,
                                        ), // Very light purple end
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 6,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                    border: const Border(
                                      left: BorderSide(
                                        color: Color(0xFFD4A373),
                                        width: 1.5,
                                      ),
                                      right: BorderSide(
                                        color: Color(0xFFD4A373),
                                        width: 1.5,
                                      ),
                                      top: BorderSide(
                                        color: Color(0xFFD4A373),
                                        width: 1.5,
                                      ),
                                      bottom: BorderSide(
                                        color: Color(0xFFD4A373),
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: padding,
                                      vertical: padding / 3,
                                    ),
                                    child: Text(
                                      categories[index],
                                      style: GoogleFonts.roboto(
                                        fontSize: 14 * fontScale,
                                        color: const Color(0xFF4A4A4A),
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    ),
                  ),
                ),
                SizedBox(height: padding * 2),
                Divider(
                  color: const Color(0xFFD4A373),
                  thickness: 1.5,
                  indent: padding,
                  endIndent: padding,
                ),
                SizedBox(height: padding),
                Text(
                  'Recommended for You',
                  style: GoogleFonts.roboto(
                    fontSize: 26 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF4A4A4A),
                  ),
                ),
                SizedBox(height: padding),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Builder(
                    builder: (BuildContext gridContext) {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recommendedItems.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 2 / 3,
                          crossAxisSpacing: padding / 2,
                          mainAxisSpacing: padding / 2,
                        ),
                        itemBuilder: (context, index) {
                          final item = recommendedItems[index];
                          return Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: Color(0xFFD4A373),
                                width: 1,
                              ),
                            ),
                            color: Colors.white,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12),
                                  ),
                                  child: Image.asset(
                                    item['image'],
                                    height: isTablet ? 160 : 120,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: padding / 2,
                                      vertical: padding / 4,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name'],
                                          style: GoogleFonts.roboto(
                                            fontSize: 14 * fontScale,
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF4A4A4A),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: padding / 8),
                                        Text(
                                          item['price'],
                                          style: GoogleFonts.roboto(
                                            fontSize: 12 * fontScale,
                                            color: Colors.grey[600],
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: padding / 4),
                                        GestureDetector(
                                          onTapDown: (_) {
                                            setState(() {
                                              _controller.reset();
                                              _controller.forward();
                                            });
                                          },
                                          child: ScaleTransition(
                                            scale: Tween<double>(
                                              begin: 1.0,
                                              end: 0.95,
                                            ).animate(
                                              CurvedAnimation(
                                                parent: _controller,
                                                curve: Curves.easeInOut,
                                              ),
                                            ),
                                            child: Container(
                                              width: double.infinity,
                                              height: isTablet ? 36 : 28,
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFF6A1B9A),
                                                    Color(0xFFAB47BC),
                                                  ],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withOpacity(0.2),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  shadowColor:
                                                      Colors.transparent,
                                                  padding: EdgeInsets.zero,
                                                  textStyle: GoogleFonts.roboto(
                                                    fontSize: 12 * fontScale,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: 0.5,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                  ),
                                                ),
                                                onPressed: () async {
                                                  try {
                                                    print(
                                                      'HomeScreen: Adding ${item['name']} to cart',
                                                    );
                                                    await _firebaseService
                                                        .addToCart({
                                                          'name':
                                                              item['name']
                                                                  as String,
                                                          'price':
                                                              item['price']
                                                                  as String,
                                                          'image':
                                                              item['image']
                                                                  as String,
                                                          'quantity': 1,
                                                        });
                                                    print(
                                                      'HomeScreen: Showing SnackBar for ${item['name']}',
                                                    );
                                                    ScaffoldMessenger.of(
                                                      gridContext,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          "${item['name']} added to cart",
                                                          style:
                                                              GoogleFonts.roboto(
                                                                fontSize:
                                                                    16 *
                                                                    fontScale,
                                                                color:
                                                                    Colors
                                                                        .white,
                                                              ),
                                                        ),
                                                        duration:
                                                            const Duration(
                                                              seconds: 5,
                                                            ),
                                                        backgroundColor:
                                                            Theme.of(
                                                              context,
                                                            ).primaryColor,
                                                        elevation: 6,
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                        ),
                                                      ),
                                                    );
                                                  } catch (e) {
                                                    print(
                                                      'HomeScreen: Error adding to cart: $e',
                                                    );
                                                    ScaffoldMessenger.of(
                                                      gridContext,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          "Error adding to cart: $e",
                                                          style:
                                                              GoogleFonts.roboto(
                                                                fontSize:
                                                                    16 *
                                                                    fontScale,
                                                                color:
                                                                    Colors
                                                                        .white,
                                                              ),
                                                        ),
                                                        duration:
                                                            const Duration(
                                                              seconds: 5,
                                                            ),
                                                        backgroundColor:
                                                            Colors.red,
                                                        elevation: 6,
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                },
                                                child: Text(
                                                  'Add to Cart',
                                                  style: GoogleFonts.roboto(
                                                    color: Colors.white,
                                                    fontSize: 12 * fontScale,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                              ),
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
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context, double fontScale, double padding) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple,
                  Color(0xFFD4A373), // Light brown
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundImage: AssetImage('assets/images/hf.jpeg'),
                ),
                SizedBox(height: padding / 2),
                Text(
                  "Welcome!",
                  style: GoogleFonts.roboto(
                    color: Colors.white,
                    fontSize: 18 * fontScale,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.home,
            title: "Home",
            fontScale: fontScale,
            onTap: () {
              Navigator.pushReplacementNamed(context, '/home');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.shopping_cart,
            title: "My Cart",
            fontScale: fontScale,
            onTap: () {
              Navigator.pushNamed(context, '/cart');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.person,
            title: "Profile",
            fontScale: fontScale,
            onTap: () {
              Navigator.pushNamed(context, '/profile');
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.logout,
            title: "Logout",
            fontScale: fontScale,
            onTap: () {
              _showLogoutDialog(context, fontScale, padding);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required double fontScale,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      hoverColor: Colors.transparent,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.withOpacity(0.1),
              Colors.deepPurple.withOpacity(0.05),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          leading: Icon(icon, color: Colors.deepPurple, size: 24 * fontScale),
          title: Text(
            title,
            style: GoogleFonts.roboto(
              fontSize: 16 * fontScale,
              color: const Color(0xFF4A4A4A),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        ),
      ),
    );
  }

  void _showLogoutDialog(
    BuildContext context,
    double fontScale,
    double padding,
  ) {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: const Color(0xFFF5E8C7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 8,
            title: Text(
              "Log out",
              style: GoogleFonts.roboto(
                fontSize: 18 * fontScale,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF4A4A4A),
              ),
            ),
            content: Text(
              "Do you really want to log out?",
              style: GoogleFonts.lora(
                fontSize: 16 * fontScale,
                color: const Color(0xFF4A4A4A),
              ),
            ),
            actions: [
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFB0BEC5), // Cool gray start
                      Color(0xFF78909C), // Darker gray end
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(
                      horizontal: padding,
                      vertical: padding / 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Cancel",
                    style: GoogleFonts.roboto(
                      fontSize: 14 * fontScale,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF6A1B9A), // Deep purple start
                      Color(0xFFAB47BC), // Lighter purple end
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.symmetric(
                      horizontal: padding,
                      vertical: padding / 2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    textStyle: GoogleFonts.roboto(
                      fontSize: 14 * fontScale,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  child: Text(
                    "Logout",
                    style: GoogleFonts.roboto(
                      fontSize: 14 * fontScale,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () async {
                    Navigator.pop(context);
                    await _firebaseService.logoutUser();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Logged out successfully",
                          style: GoogleFonts.roboto(
                            fontSize: 16 * fontScale,
                            color: Colors.white,
                          ),
                        ),
                        duration: const Duration(seconds: 5),
                        backgroundColor: Theme.of(context).primaryColor,
                        elevation: 6,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                    Navigator.pushReplacementNamed(context, AppRoutes.login);
                  },
                ),
              ),
            ],
          ),
    );
  }
}
