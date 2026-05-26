import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Sirf 2 tab: 'Upcoming' aur 'History'
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA), // VIP Light Background
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            'My Bookings',
            style: GoogleFonts.poppins(
              color: appDeepBlue,
              fontWeight: FontWeight.w700,
              fontSize: 22,
            ),
          ),
          iconTheme: const IconThemeData(color: appDeepBlue),
          bottom: TabBar(
            indicatorColor: appSkyBlue,
            indicatorWeight: 3,
            labelColor: appSkyBlue,
            unselectedLabelColor: Colors.grey.shade500,
            labelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            unselectedLabelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
            tabs: const [
              Tab(text: 'Upcoming'), // Pending + Accepted
              Tab(text: 'History'), // Completed + Declined
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildBookingList('Upcoming'),
            _buildBookingList('History'),
          ],
        ),
      ),
    );
  }

  // Booking List Banane ka Logic
  Widget _buildBookingList(String tabType) {
    if (currentUser == null) {
      return Center(
        child: Text(
          'Please login to view bookings.',
          style: GoogleFonts.poppins(color: Colors.grey.shade600),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      // 🔥 Yahan hum sirf IS customer ki bookings nikaal rahe hain
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .where('customerId', isEqualTo: currentUser!.uid)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: appSkyBlue),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error loading bookings: ${snapshot.error}',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState('No bookings yet!');
        }

        // Tab ke hisaab se Data Filter karna
        var bookings = snapshot.data!.docs.where((doc) {
          var data = doc.data() as Map<String, dynamic>;
          String status = data['status'] ?? '';

          if (tabType == 'Upcoming') {
            return status == 'pending' || status == 'accepted';
          } else {
            return status == 'completed' || status == 'declined';
          }
        }).toList();

        if (bookings.isEmpty) {
          return _buildEmptyState('No $tabType bookings.');
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            var data = bookings[index].data() as Map<String, dynamic>;

            String shopName = data['salonName'] ?? 'Unknown Salon';
            String price = data['totalPrice']?.toString() ?? '0';
            String date = data['bookingDate'] ?? '';
            String time = data['bookingTime'] ?? '';
            String status = data['status'] ?? '';
            List<dynamic> services = data['services'] ?? [];

            // Status ke hisaab se Color tay karna
            Color statusColor = Colors.grey;
            if (status == 'pending') statusColor = Colors.orange;
            if (status == 'accepted') statusColor = appSkyBlue;
            if (status == 'completed') statusColor = Colors.green;
            if (status == 'declined') statusColor = Colors.red;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            shopName,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: appDeepBlue,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withAlpha(20),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: GoogleFonts.poppins(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: Color(0xFFEEEEEE), thickness: 1),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: appLightBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.cut_rounded,
                            color: appSkyBlue,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "${services.length} Service(s) Booked",
                          style: GoogleFonts.poppins(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: appLightBlue,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.access_time_rounded,
                                color: appSkyBlue,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              "$date | $time",
                              style: GoogleFonts.poppins(
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          "₹$price",
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: appDeepBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 👻 VIP EMPTY STATE
  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(5),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              size: 60,
              color: Colors.grey.shade300,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            message,
            style: GoogleFonts.poppins(
              color: Colors.grey.shade500,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
