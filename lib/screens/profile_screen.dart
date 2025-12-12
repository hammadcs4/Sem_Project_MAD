import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:furniture/services/firebase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  Map<String, String> _userData = {};
  bool _isFetching = false;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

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
    _controller.forward();
    _loadUserData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Load user data from FirebaseAuth and shared_preferences
  Future<void> _loadUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Initialize with FirebaseAuth data
    setState(() {
      _userData = {
        'name': user.displayName ?? 'N/A',
        'email': user.email ?? 'N/A',
        'phone': user.phoneNumber ?? 'N/A',
        'uid': user.uid,
      };
    });
    print('ProfileScreen: Loaded FirebaseAuth data: ${_userData['name']}');

    // Load cached data from shared_preferences
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userData['name'] = prefs.getString('user_name') ?? _userData['name']!;
      _userData['email'] = prefs.getString('user_email') ?? _userData['email']!;
      _userData['phone'] = prefs.getString('user_phone') ?? _userData['phone']!;
      _userData['uid'] = prefs.getString('user_uid') ?? _userData['uid']!;
    });
    print('ProfileScreen: Loaded cached data: ${_userData['name']}');

    // Fetch Firestore data in background
    _fetchFirestoreData(user.uid);
  }

  // Fetch Firestore data and update UI/cache
  Future<void> _fetchFirestoreData(String uid) async {
    if (_isFetching) return;
    setState(() => _isFetching = true);

    try {
      final doc = await FirebaseService().getUserData(uid);
      final firestoreData = doc.exists ? doc.data()! : {};

      final newData = {
        'name': firestoreData['name'] ?? _userData['name']!,
        'email': firestoreData['email'] ?? _userData['email']!,
        'phone': firestoreData['phone'] ?? _userData['phone']!,
        'uid': firestoreData['uid'] ?? _userData['uid']!,
      };

      // Update UI if data changed
      if (newData != _userData) {
        setState(() {
          _userData = newData.map(
            (key, value) => MapEntry(key, value.toString()),
          );
        });
        print(
          'ProfileScreen: Updated UI with Firestore data: ${_userData['name']}',
        );
      }

      // Update cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', newData['name']!);
      await prefs.setString('user_email', newData['email']!);
      await prefs.setString('user_phone', newData['phone']!);
      await prefs.setString('user_uid', newData['uid']!);
      print('ProfileScreen: Updated cache with Firestore data');
    } catch (e) {
      print('ProfileScreen: Error fetching Firestore data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error fetching user data: $e',
            style: GoogleFonts.roboto(fontSize: 16, color: Colors.white),
          ),
          duration: const Duration(seconds: 3),
          backgroundColor: Colors.red,
          elevation: 6,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } finally {
      setState(() => _isFetching = false);
    }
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
            'Profile',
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
          child: Text(
            'Please log in to view your profile.',
            style: GoogleFonts.roboto(
              fontSize: 16 * fontScale,
              color: const Color(0xFF4A4A4A),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5E8C7), // Light brownish
      appBar: AppBar(
        title: Text(
          'Profile',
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
        child:
            _isFetching
                ? Center(
                  child: CircularProgressIndicator(
                    color: const Color(0xFFD4A373),
                  ),
                )
                : SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(padding * 2),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(
                            color: Color(0xFFD4A373),
                            width: 1.5,
                          ),
                        ),
                        elevation: 6,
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
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(padding * 1.5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'User Information',
                                  style: GoogleFonts.roboto(
                                    fontSize: 20 * fontScale,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF4A4A4A),
                                  ),
                                ),
                                SizedBox(height: padding),
                                InkWell(
                                  onTap: () {},
                                  hoverColor: Colors.transparent,
                                  splashColor: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.person,
                                      color: Color(0xFFD4A373),
                                      size: 24,
                                    ),
                                    title: Text(
                                      'Name',
                                      style: GoogleFonts.roboto(
                                        fontSize: 16 * fontScale,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4A4A4A),
                                      ),
                                    ),
                                    subtitle: Text(
                                      _userData['name'] ?? 'N/A',
                                      style: GoogleFonts.roboto(
                                        fontSize: 14 * fontScale,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ),
                                const Divider(color: Color(0xFFD4A373)),
                                InkWell(
                                  onTap: () {},
                                  hoverColor: Colors.transparent,
                                  splashColor: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.email,
                                      color: Color(0xFFD4A373),
                                      size: 24,
                                    ),
                                    title: Text(
                                      'Email',
                                      style: GoogleFonts.roboto(
                                        fontSize: 16 * fontScale,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4A4A4A),
                                      ),
                                    ),
                                    subtitle: Text(
                                      _userData['email'] ?? 'N/A',
                                      style: GoogleFonts.roboto(
                                        fontSize: 14 * fontScale,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ),
                                const Divider(color: Color(0xFFD4A373)),
                                InkWell(
                                  onTap: () {},
                                  hoverColor: Colors.transparent,
                                  splashColor: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.phone,
                                      color: Color(0xFFD4A373),
                                      size: 24,
                                    ),
                                    title: Text(
                                      'Phone Number',
                                      style: GoogleFonts.roboto(
                                        fontSize: 16 * fontScale,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4A4A4A),
                                      ),
                                    ),
                                    subtitle: Text(
                                      _userData['phone'] ?? 'N/A',
                                      style: GoogleFonts.roboto(
                                        fontSize: 14 * fontScale,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ),
                                const Divider(color: Color(0xFFD4A373)),
                                InkWell(
                                  onTap: () {},
                                  hoverColor: Colors.transparent,
                                  splashColor: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.badge,
                                      color: Color(0xFFD4A373),
                                      size: 24,
                                    ),
                                    title: Text(
                                      'User ID',
                                      style: GoogleFonts.roboto(
                                        fontSize: 16 * fontScale,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF4A4A4A),
                                      ),
                                    ),
                                    subtitle: Text(
                                      _userData['uid'] ?? 'N/A',
                                      style: GoogleFonts.roboto(
                                        fontSize: 14 * fontScale,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
      ),
    );
  }
}
