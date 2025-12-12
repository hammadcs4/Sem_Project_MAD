import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:furniture/services/firebase_service.dart';

class FurnitureCategoryScreen extends StatefulWidget {
  final String category;

  const FurnitureCategoryScreen({super.key, required this.category});

  @override
  _FurnitureCategoryScreenState createState() =>
      _FurnitureCategoryScreenState();
}

class _FurnitureCategoryScreenState extends State<FurnitureCategoryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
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

    final List<Map<String, String>> items = _getFurnitureItems(widget.category);

    return Scaffold(
      backgroundColor: const Color(0xFFF5E8C7), // Light brownish
      appBar: AppBar(
        title: Text(
          widget.category,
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
          child:
              items.isEmpty
                  ? Center(
                    child: Text(
                      'No items found for ${widget.category}',
                      style: GoogleFonts.roboto(
                        fontSize: 16 * fontScale,
                        color: const Color(0xFF4A4A4A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                  : Builder(
                    builder: (BuildContext gridContext) {
                      return GridView.builder(
                        itemCount: items.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          childAspectRatio: 3 / 4,
                          crossAxisSpacing: padding / 2,
                          mainAxisSpacing: padding / 2,
                        ),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return GestureDetector(
                            onTap: () {
                              // Add detail screen navigation later
                            },
                            child: Card(
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                                side: const BorderSide(
                                  color: Color(0xFFD4A373),
                                  width: 1,
                                ),
                              ),
                              color: Colors.white,
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(15),
                                              ),
                                          child: Image.asset(
                                            item['image']!,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: isTablet ? 200 : 150,
                                          ),
                                        ),
                                        Positioned(
                                          right: padding / 2,
                                          top: padding / 2,
                                          child: Container(
                                            padding: EdgeInsets.all(
                                              padding / 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(
                                                0.6,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.2),
                                                  blurRadius: 4,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Icon(
                                              Icons.favorite_border,
                                              color: Colors.white,
                                              size: 18 * fontScale,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: padding / 2,
                                      vertical: padding / 2,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name']!,
                                          style: GoogleFonts.roboto(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14 * fontScale,
                                            color: const Color(0xFF4A4A4A),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: padding / 4),
                                        Text(
                                          '\$${item['price']!}',
                                          style: GoogleFonts.roboto(
                                            color: Colors.grey[600],
                                            fontSize: 12 * fontScale,
                                          ),
                                        ),
                                        SizedBox(height: padding / 2),
                                        GestureDetector(
                                          onTapDown: (_) {
                                            setState(() {
                                              _controller.reset();
                                              _controller.forward();
                                            });
                                          },
                                          child: ScaleTransition(
                                            scale: _scaleAnimation,
                                            child: Container(
                                              width: double.infinity,
                                              height: isTablet ? 40 : 35,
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
                                                    await _firebaseService
                                                        .addToCart({
                                                          'name':
                                                              item['name']
                                                                  as String,
                                                          'price':
                                                              '\$${item['price']}',
                                                          'image':
                                                              item['image']
                                                                  as String,
                                                          'quantity': 1,
                                                        });
                                                    print(
                                                      'FurnitureCategoryScreen: Showing SnackBar for ${item['name']}',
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
                                                      'FurnitureCategoryScreen: Error adding to cart: $e',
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
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
        ),
      ),
    );
  }

  List<Map<String, String>> _getFurnitureItems(String category) {
    switch (category.toLowerCase()) {
      case 'sofas':
        return [
          {
            'name': 'Modern Sofa',
            'price': '300',
            'image': 'assets/images/ms.jpeg',
          },
          {
            'name': 'Classic Sofa',
            'price': '250',
            'image': 'assets/images/cs.jpeg',
          },
          {
            'name': 'Sectional Sofa',
            'price': '350',
            'image': 'assets/images/sectional.jpeg',
          },
          {
            'name': 'Chesterfield Sofa',
            'price': '400',
            'image': 'assets/images/chester.jpeg',
          },
          {
            'name': 'Futon Sofa',
            'price': '200',
            'image': 'assets/images/futon.jpeg',
          },
          {
            'name': 'Loveseat',
            'price': '280',
            'image': 'assets/images/loveseat.jpeg',
          },
        ];
      case 'beds':
        return [
          {
            'name': 'Queen Bed',
            'price': '500',
            'image': 'assets/images/qb.jpeg',
          },
          {
            'name': 'King Bed',
            'price': '600',
            'image': 'assets/images/kb.jpeg',
          },
          {
            'name': 'Bunk Bed',
            'price': '350',
            'image': 'assets/images/bunk.jpeg',
          },
          {
            'name': 'Platform Bed',
            'price': '450',
            'image': 'assets/images/platform.jpeg',
          },
          {
            'name': 'Canopy Bed',
            'price': '550',
            'image': 'assets/images/canopy.jpeg',
          },
          {
            'name': 'Sleigh Bed',
            'price': '400',
            'image': 'assets/images/sleigh.jpeg',
          },
        ];
      case 'chairs':
        return [
          {
            'name': 'Office Chair',
            'price': '120',
            'image': 'assets/images/oc.jpeg',
          },
          {
            'name': 'Gaming Chair',
            'price': '150',
            'image': 'assets/images/gc.jpeg',
          },
          {
            'name': 'Recliner',
            'price': '180',
            'image': 'assets/images/recliner.jpeg',
          },
          {
            'name': 'Accent Chair',
            'price': '100',
            'image': 'assets/images/accent.jpeg',
          },
          {
            'name': 'Bar Stool',
            'price': '90',
            'image': 'assets/images/barstool.jpeg',
          },
          {
            'name': 'Wingback Chair',
            'price': '140',
            'image': 'assets/images/wingback.jpeg',
          },
        ];
      case 'tables':
        return [
          {
            'name': 'Dining Table',
            'price': '450',
            'image': 'assets/images/dt.jpeg',
          },
          {
            'name': 'Coffee Table',
            'price': '180',
            'image': 'assets/images/ct.jpeg',
          },
          {
            'name': 'Side Table',
            'price': '120',
            'image': 'assets/images/side.jpeg',
          },
          {
            'name': 'Console Table',
            'price': '200',
            'image': 'assets/images/console.jpeg',
          },
          {
            'name': 'Study Desk',
            'price': '250',
            'image': 'assets/images/studydesk.jpeg',
          },
          {
            'name': 'Folding Table',
            'price': '100',
            'image': 'assets/images/fold.jpeg',
          },
        ];
      case 'lamps':
        return [
          {
            'name': 'LED Lamp',
            'price': '80',
            'image': 'assets/images/ledlampog.jpeg',
          },
          {
            'name': 'Desk Lamp',
            'price': '50',
            'image': 'assets/images/tablelamp.jpeg',
          },
          {
            'name': 'Floor Lamp',
            'price': '90',
            'image': 'assets/images/floor.jpeg',
          },
          {
            'name': 'Table Lamp',
            'price': '60',
            'image': 'assets/images/tablelamp.jpeg',
          },
          {
            'name': 'Pendant Light',
            'price': '100',
            'image': 'assets/images/pendant.jpeg',
          },
          {
            'name': 'Wall Sconce',
            'price': '70',
            'image': 'assets/images/wall.jpeg',
          },
        ];
      default:
        return [];
    }
  }
}
