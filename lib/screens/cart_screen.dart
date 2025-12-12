import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:furniture/app_routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen>
    with SingleTickerProviderStateMixin {
  bool? _isCartEmptyCached; // Cached cart emptiness state
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.forward();
    _loadCachedCartState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Load cached cart emptiness state from shared_preferences
  Future<void> _loadCachedCartState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isCartEmptyCached = prefs.getBool('cart_empty') ?? true;
    });
    print('CartScreen: Loaded cached cart state: $_isCartEmptyCached');
  }

  // Update cached cart emptiness state
  Future<void> _updateCachedCartState(bool isEmpty) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('cart_empty', isEmpty);
    print('CartScreen: Updated cached cart state: $isEmpty');
  }

  double getTotalAmount(List<QueryDocumentSnapshot> docs) {
    return docs.fold(0, (sum, doc) {
      final item = doc.data() as Map<String, dynamic>;
      final price = double.parse(item['price'].replaceAll(r'$', ''));
      final quantity = (item['quantity'] as num).toDouble();
      return sum + (price * quantity);
    });
  }

  Future<void> removeFromCart(String docId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('cart')
            .doc(docId)
            .delete();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Item removed from cart',
              style: GoogleFonts.roboto(fontSize: 16, color: Colors.white),
            ),
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.green,
            elevation: 6,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error removing item: $e',
              style: GoogleFonts.roboto(fontSize: 16, color: Colors.white),
            ),
            duration: const Duration(seconds: 5),
            backgroundColor: Colors.red,
            elevation: 6,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  void goToPayment(bool isCartEmpty) {
    if (isCartEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cart is empty',
            style: GoogleFonts.roboto(fontSize: 16, color: Colors.white),
          ),
          duration: const Duration(seconds: 5),
          backgroundColor: Colors.blue,
          elevation: 6,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }
    Navigator.pushNamed(context, AppRoutes.payment);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final padding = screenWidth * 0.04;
    final fontScale = isTablet ? 1.2 : 1.0;

    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5E8C7), // Light brownish
        appBar: AppBar(
          title: Text(
            'My Cart',
            style: GoogleFonts.roboto(
              fontSize: 20 * fontScale,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.deepPurple,
          elevation: 4,
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Please log in to view your cart',
                  style: GoogleFonts.roboto(
                    fontSize: 16 * fontScale,
                    color: const Color(0xFF4A4A4A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: padding),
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
                      width: isTablet ? 300 : 200,
                      height: isTablet ? 50 : 45,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A1B9A), Color(0xFFAB47BC)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.zero,
                          textStyle: GoogleFonts.roboto(
                            fontSize: 16 * fontScale,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.login,
                          );
                        },
                        child: Text(
                          'Go to Login',
                          style: GoogleFonts.roboto(
                            color: Colors.white,
                            fontSize: 16 * fontScale,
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
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5E8C7), // Light brownish
      appBar: AppBar(
        title: Text(
          'My Cart',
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
          padding: EdgeInsets.all(padding * 2),
          child: StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .collection('cart')
                    .snapshots()
                    .distinct(),
            builder: (context, snapshot) {
              print(
                'CartScreen: StreamBuilder snapshot: ${snapshot.connectionState}, hasData: ${snapshot.hasData}',
              );

              // While waiting, show cached state or loading indicator
              if (snapshot.connectionState == ConnectionState.waiting) {
                if (_isCartEmptyCached != null && _isCartEmptyCached!) {
                  return Center(
                    child: Text(
                      'Your cart is empty',
                      style: GoogleFonts.roboto(
                        fontSize: 16 * fontScale,
                        color: const Color(0xFF4A4A4A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFFD4A373)),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error: ${snapshot.error}',
                    style: GoogleFonts.roboto(
                      fontSize: 16 * fontScale,
                      color: const Color(0xFF4A4A4A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }

              final cartItems = snapshot.data?.docs ?? [];
              final isCartEmpty = cartItems.isEmpty;

              // Update cached state
              _updateCachedCartState(isCartEmpty);

              if (isCartEmpty) {
                return Center(
                  child: Text(
                    'Your cart is empty',
                    style: GoogleFonts.roboto(
                      fontSize: 16 * fontScale,
                      color: const Color(0xFF4A4A4A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }

              final totalAmount = getTotalAmount(cartItems);

              return FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          final item =
                              cartItems[index].data() as Map<String, dynamic>;
                          return Card(
                            margin: EdgeInsets.symmetric(vertical: padding / 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: Color(0xFFD4A373),
                                width: 1.5,
                              ),
                            ),
                            elevation: 4,
                            color: Colors.white,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white,
                                    Colors.grey[100]!.withOpacity(0.5),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Image.asset(
                                  item['image'],
                                  width: isTablet ? 80 : 60,
                                  height: isTablet ? 80 : 60,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) => Icon(
                                        Icons.error,
                                        size: 30 * fontScale,
                                        color: const Color(0xFFD4A373),
                                      ),
                                ),
                                title: Text(
                                  item['name'],
                                  style: GoogleFonts.roboto(
                                    fontSize: 16 * fontScale,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF4A4A4A),
                                  ),
                                ),
                                subtitle: Text(
                                  '${item['price']} x ${item['quantity']}',
                                  style: GoogleFonts.roboto(
                                    fontSize: 14 * fontScale,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                trailing: GestureDetector(
                                  onTapDown: (_) {
                                    setState(() {
                                      _controller.reset();
                                      _controller.forward();
                                    });
                                  },
                                  child: ScaleTransition(
                                    scale: _scaleAnimation,
                                    child: IconButton(
                                      icon: Icon(
                                        Icons.delete,
                                        size: 24 * fontScale,
                                        color: const Color(0xFFD4A373),
                                      ),
                                      onPressed:
                                          () => removeFromCart(
                                            cartItems[index].id,
                                          ),
                                    ),
                                  ),
                                ),
                                contentPadding: EdgeInsets.all(padding),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Divider(
                      color: const Color(0xFFD4A373),
                      height: padding * 2,
                      thickness: 1.5,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total: \$${totalAmount.toStringAsFixed(2)}',
                          style: GoogleFonts.roboto(
                            fontSize: 18 * fontScale,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF4A4A4A),
                          ),
                        ),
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
                              width: isTablet ? 220 : 180,
                              height: isTablet ? 50 : 45,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF6A1B9A),
                                    Color(0xFFAB47BC),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: EdgeInsets.zero,
                                  textStyle: GoogleFonts.roboto(
                                    fontSize: 16 * fontScale,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => goToPayment(cartItems.isEmpty),
                                child: Text(
                                  'Proceed to Pay',
                                  style: GoogleFonts.roboto(
                                    color: Colors.white,
                                    fontSize: 16 * fontScale,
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
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
