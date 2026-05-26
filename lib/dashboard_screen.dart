import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// Screens
import 'time_slots_screen.dart';
import 'login_screen.dart';
import 'services_screen.dart';
import 'bookings_screen.dart';
import 'portfolio_screen.dart';
import 'edit_profile_screen.dart';
import 'reviews_screen.dart';
import 'bank_details_screen.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  String _selectedFilter = 'Today';
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  @override
  void initState() {
    super.initState();
    _checkAppUpdate();
  }

  // 🔄 Dynamic Version Check
  Future<void> _checkAppUpdate() async {
    try {
      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection('settings')
          .doc('app_info')
          .get();

      if (snap.exists) {
        String latestVersion = snap['currentVersion'] ?? "1.0.0";
        String updateUrl = snap['updateUrl'] ?? "https://google.com";

        PackageInfo packageInfo = await PackageInfo.fromPlatform();
        String currentVersion = packageInfo.version;

        if (currentVersion != latestVersion && mounted) {
          _showUpdateDialog(updateUrl);
        }
      }
    } catch (e) {
      debugPrint("Update check failed: $e");
    }
  }

  void _showUpdateDialog(String url) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Update Available! 🚀",
          style: GoogleFonts.poppins(
            color: appDeepBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Humne kuch naye features jode hain. Behtar experience ke liye app update karein.",
          style: GoogleFonts.poppins(color: Colors.grey.shade700),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
            child: Text(
              "UPDATE NOW",
              style: GoogleFonts.poppins(
                color: appSkyBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 📞 WhatsApp Support
  Future<void> _contactSupport() async {
    try {
      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection('settings')
          .doc('app_info')
          .get();

      if (snap.exists) {
        String phone = snap['supportPhone'] ?? "919876543210";
        final Uri whatsappUrl = Uri.parse(
          "https://wa.me/$phone?text=Hello Admin, I need help with my Barber Portal.",
        );

        if (!await launchUrl(
          whatsappUrl,
          mode: LaunchMode.externalApplication,
        )) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  "Could not open WhatsApp",
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint("Support error: $e");
    }
  }

  Future<void> _logout() async {
    await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  Future<void> _toggleStatus(bool currentStatus) async {
    if (currentUser != null) {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .update({'isOnline': !currentStatus});
    }
  }

  void _onBottomNavTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PortfolioScreen()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ReviewsScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(backgroundColor: Color(0xFFF8F9FA));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // VIP Light Background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Dashboard',
          style: GoogleFonts.poppins(
            color: appDeepBlue,
            fontWeight: FontWeight.w800,
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.power_settings_new_rounded,
                color: Colors.red.shade400,
                size: 20,
              ),
            ),
            onPressed: _logout,
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('salons')
            .doc(currentUser!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: appSkyBlue),
            );
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Text('No Data Found', style: GoogleFonts.poppins()),
            );
          }

          var salonData = snapshot.data!.data() as Map<String, dynamic>;
          String salonName = salonData['salonName'] ?? 'My Salon';
          String ownerName = salonData['ownerName'] ?? 'Owner';
          String imageUrl = salonData['imageUrl'] ?? '';
          bool isOnline = salonData['isOnline'] ?? false;
          String address = salonData['address'] ?? 'No Address provided';

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. VIP Profile Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(5),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: appSkyBlue.withAlpha(50),
                            width: 3,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor: appLightBlue,
                          backgroundImage: imageUrl.isNotEmpty
                              ? NetworkImage(imageUrl)
                              : null,
                          child: imageUrl.isEmpty
                              ? const Icon(
                                  Icons.store_rounded,
                                  size: 35,
                                  color: appSkyBlue,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              salonName,
                              style: GoogleFonts.poppins(
                                color: appDeepBlue,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'by $ownerName',
                              style: GoogleFonts.poppins(
                                color: Colors.grey.shade500,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            // Rating logic
                            StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance
                                  .collection('bookings')
                                  .where('salonId', isEqualTo: currentUser!.uid)
                                  .snapshots(),
                              builder: (context, revSnapshot) {
                                double avgRating = 0.0;
                                int reviewCount = 0;

                                if (revSnapshot.hasData &&
                                    revSnapshot.data!.docs.isNotEmpty) {
                                  double total = 0;
                                  for (var doc in revSnapshot.data!.docs) {
                                    Map<String, dynamic> data =
                                        doc.data() as Map<String, dynamic>;
                                    if (data.containsKey('rating') &&
                                        data['rating'] != null) {
                                      total += (data['rating'] as num)
                                          .toDouble();
                                      reviewCount++;
                                    }
                                  }
                                  if (reviewCount > 0) {
                                    avgRating = total / reviewCount;
                                  }
                                }
                                return Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      color: Colors.amber,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      avgRating.toStringAsFixed(1),
                                      style: GoogleFonts.poppins(
                                        color: appDeepBlue,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      ' ($reviewCount Reviews)',
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey.shade500,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: appLightBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            color: appSkyBlue,
                            size: 20,
                          ),
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // 2. Online/Offline Switch
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isOnline
                        ? Colors.green.shade50
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isOnline
                          ? Colors.green.shade200
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.circle,
                            color: isOnline ? Colors.green : Colors.grey,
                            size: 12,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            isOnline ? "Taking Bookings" : "Currently Offline",
                            style: GoogleFonts.poppins(
                              color: isOnline
                                  ? Colors.green.shade800
                                  : Colors.grey.shade700,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Switch(
                        value: isOnline,
                        activeThumbColor: Colors.green,
                        activeTrackColor: Colors.green.shade200,
                        inactiveThumbColor: Colors.grey,
                        inactiveTrackColor: Colors.grey.shade300,
                        onChanged: (value) => _toggleStatus(isOnline),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),

                // 3. Location Section
                Text(
                  'Store Location',
                  style: GoogleFonts.poppins(
                    color: appDeepBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: appSkyBlue,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          address,
                          style: GoogleFonts.poppins(
                            color: Colors.grey.shade700,
                            height: 1.4,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // 5. Stats Section (SMART FILTERS)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Business Overview",
                          style: GoogleFonts.poppins(
                            color: appDeepBlue,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_selectedFilter == 'Custom Date' &&
                            _customStartDate != null)
                          Text(
                            "${_customStartDate!.day}/${_customStartDate!.month}/${_customStartDate!.year} - ${_customEndDate!.day}/${_customEndDate!.month}/${_customEndDate!.year}",
                            style: GoogleFonts.poppins(
                              color: Colors.grey.shade500,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    Container(
                      height: 35,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: appLightBlue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedFilter,
                          dropdownColor: Colors.white,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: appSkyBlue,
                            size: 20,
                          ),
                          style: GoogleFonts.poppins(
                            color: appSkyBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          items:
                              [
                                'Today',
                                'This Month',
                                'All Time',
                                'Custom Date',
                              ].map((String value) {
                                return DropdownMenuItem<String>(
                                  value: value,
                                  child: Text(value),
                                );
                              }).toList(),
                          onChanged: (newValue) async {
                            if (newValue == 'Custom Date') {
                              DateTimeRange? pickedRange =
                                  await showDateRangePicker(
                                    context: context,
                                    firstDate: DateTime(2023),
                                    lastDate: DateTime.now(),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: const ColorScheme.light(
                                            primary: appDeepBlue,
                                            onPrimary: Colors.white,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                              if (pickedRange != null) {
                                setState(() {
                                  _selectedFilter = newValue!;
                                  _customStartDate = pickedRange.start;
                                  _customEndDate = pickedRange.end;
                                });
                              }
                            } else {
                              setState(() {
                                _selectedFilter = newValue!;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('bookings')
                      .where('salonId', isEqualTo: currentUser!.uid)
                      .snapshots(),
                  builder: (context, bSnapshot) {
                    int appointments = 0;
                    int earnings = 0;

                    if (bSnapshot.hasData) {
                      DateTime now = DateTime.now();

                      for (var doc in bSnapshot.data!.docs) {
                        Map<String, dynamic> data =
                            doc.data() as Map<String, dynamic>;
                        String bDate = data['bookingDate'] ?? '';

                        if (bDate.isNotEmpty) {
                          DateTime bookingDate = DateTime.parse(bDate);
                          bool shouldInclude = false;

                          if (_selectedFilter == 'Today') {
                            if (bookingDate.year == now.year &&
                                bookingDate.month == now.month &&
                                bookingDate.day == now.day) {
                              shouldInclude = true;
                            }
                          } else if (_selectedFilter == 'This Month') {
                            if (bookingDate.year == now.year &&
                                bookingDate.month == now.month) {
                              shouldInclude = true;
                            }
                          } else if (_selectedFilter == 'All Time') {
                            shouldInclude = true;
                          } else if (_selectedFilter == 'Custom Date' &&
                              _customStartDate != null &&
                              _customEndDate != null) {
                            DateTime s = DateTime(
                              _customStartDate!.year,
                              _customStartDate!.month,
                              _customStartDate!.day,
                            );
                            DateTime e = DateTime(
                              _customEndDate!.year,
                              _customEndDate!.month,
                              _customEndDate!.day,
                            );
                            DateTime b = DateTime(
                              bookingDate.year,
                              bookingDate.month,
                              bookingDate.day,
                            );
                            if ((b.isAfter(s) || b.isAtSameMomentAs(s)) &&
                                (b.isBefore(e) || b.isAtSameMomentAs(e))) {
                              shouldInclude = true;
                            }
                          }

                          if (shouldInclude) {
                            appointments++;
                            if (data['status'] == 'completed') {
                              earnings += (data['totalPrice'] as num).toInt();
                            }
                          }
                        }
                      }
                    }

                    return Row(
                      children: [
                        _buildStatCard(
                          'Appointments',
                          '$appointments',
                          Icons.calendar_month_rounded,
                          Colors.purple,
                        ),
                        const SizedBox(width: 15),
                        _buildStatCard(
                          'Revenue',
                          '₹$earnings',
                          Icons.account_balance_wallet_rounded,
                          Colors.green,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 35),

                // 4. Quick Actions
                Text(
                  'Quick Actions',
                  style: GoogleFonts.poppins(
                    color: appDeepBlue,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),

                Row(
                  children: [
                    Expanded(
                      child: _actionGridButton(
                        'Bookings',
                        Icons.receipt_long_rounded,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BookingsScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _actionGridButton(
                        'Services',
                        Icons.cut_rounded,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ServicesScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: _actionGridButton(
                        'Timings',
                        Icons.schedule_rounded,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const TimeSlotsScreen(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: _actionGridButton(
                        'Bank & KYC',
                        Icons.account_balance_rounded,
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BankDetailsScreen(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green.shade700,
                      side: BorderSide(color: Colors.green.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.support_agent_rounded),
                    label: Text(
                      "WhatsApp Support",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    onPressed: _contactSupport,
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          selectedItemColor: appSkyBlue,
          unselectedItemColor: Colors.grey.shade400,
          selectedLabelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          currentIndex: 0,
          onTap: _onBottomNavTapped,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.photo_library_rounded),
              label: 'Gallery',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.star_rounded),
              label: 'Reviews',
            ),
          ],
        ),
      ),
    );
  }

  // 🃏 VIP GRID BUTTON BUILDER
  Widget _actionGridButton(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: appLightBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: appSkyBlue, size: 24),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: appDeepBlue,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 📊 VIP STAT CARD BUILDER
  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color themeColor,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: themeColor.withAlpha(50)),
          boxShadow: [
            BoxShadow(
              color: themeColor.withAlpha(20),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: themeColor.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: themeColor, size: 24),
            ),
            const SizedBox(height: 15),
            Text(
              value,
              style: GoogleFonts.poppins(
                color: appDeepBlue,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.grey.shade600,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
