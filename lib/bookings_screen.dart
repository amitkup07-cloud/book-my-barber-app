import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:googleapis_auth/auth_io.dart' as auth;

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _lastPendingCount = 0;

  // 🪄 THE MASTER KEY: Auto Token Generator Function
  Future<String> getAccessToken() async {
    final serviceAccountJson = {
      "type": "service_account",
      "project_id": "bookmybarber-c0439",
      "private_key_id": "4a13d4ccda9499821527bdb1c9424f20b11c70b3",
      "private_key":
          "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQD+EwniEugcdjvx\nJUkZN2OFPgbN+Hm31P9RSYgDx1ypUE3wIa5iF/bTtLQWo0FSeSeFzTqZykQiEGU3\nmgDps8qflQOGfXHSMy3WHKSl9uCd1K1a5ABU+AxSQEzIPDRDnOQk7F2E9q1wQrhT\ntWD0woP6kSM+raU6QuncYA0XbNPSxTc0MWZmeGJWhMAWAX0YJrKXwIXvati6WPUn\njTn3tzUMxLHmqy1xDLhnbuMCH14y2QXDMaCVCNzgMW5ce1y5fXrjWQ3Tjwq6Xb/K\nM/G8jvZoKaPzjn1cAvuISn1n6GFw5t8BDcqtwbhoZI8/64thBmZCTWIz/u1KJ5eN\n/JG7yNO9AgMBAAECggEAAPmaupre+Cj9/uVpO+cKAztjNEwlT27KUgoJsxYDRYUQ\n34CJlkfIQzS40jNrL0FWxP0uIeP0UfslIEr/gOYXO3iLbGsz0h4vKVivyxFA+GoW\nBjjExY60IWasxMHyY2YJPBkKHNYDgWBIK84Q4q+SaRZAf9+TuD8EfbuCoVniEDd+\nkyJWyiHtLZkNKsqCCCej5SdwPCjO4EISK1F6cQN4LoEUaTJuUd1hjVui1iy+ZzzE\nbzW6B29PjNitwx1dOAODKsBL/s1orPVhxBcEA2HZdmG+IJSlI69T9PGvj6j72Vgj\npC/3LBLHYKanwI40JG7QpQnR1V5KnbfLGbBNS0OFoQKBgQD/Tj9h8G43gPI6Lqz2\nk2HLKYA6Uunj4uSphPx2/DreGobj2rxGlE2YrK3R/cQNzP5odLwRbcI8FMwJ0Wg0\nOB67mBd71a6euVodlCUOYeO+9FJVdmw8bDKxlicEjyMRtgjKSaOeXqsOSdMXYSLR\nMAH6Rw+3u9y5It4fybMJJ62UEQKBgQD+w+8KmO/lFXdHdqzA4bsu5H8COTcfhpX1\nvF8hJU9aiSHmMcGWqB7j8ILG50PStRNxDSZt6FRiiwkptzl/qNUl1TemP6DTdHyI\nyuSKZHqEEWfWjqtx9/1w25mK0Rc+F4H56zfuLYxH9tZGSbUvnnvx+8k/ZjF87Fdk\n9DpIYmrA7QKBgAfXgnDirq/7wPTyjBOC0WUpICwqcc6zIGzojcyl0LUTwYLsLA5K\n7ds7qpchoUz/N+1DcKdkZKvtw5qlmPrJooAGmuoN1TBA5zizXTQE47bw0DqZyZdN\nh30W7JniP6SCn+B+xIzPwZdNwzMbo7MjM1xZpGzzU0NIg+QcEOi+FEHRAoGAUO9F\n/YPgklJjdlyJPS15HciRYM90Z5uGAG87eXg04Xo3Pr4H1ijKx3cc1LubnFDSQFQB\nJWFtjXDGFG6U4a1tKXu3FiWYnhSfi4WJXT3WfiZZapwgczBpX3UkLimGzL8DF7ZW\nKmBl9GbCY8n+uYYLsjBfGrkId7tNeFDuQxig+XECgYEAzj1I+gbUvsCCb+/3rIWU\nlcX2kKUc5oBqycfW+kblFGxA2gpcVknWv1jRe4dKoz0Vk0l/7k5NaHohf70e4zvX\n0NXTE6EdRhF04F8Lb9OgD/Ronj/4ttslpW9L5L3UBqBx0iapPYqXq5W4WOUrbKNg\nudF1nNkgFJqoBTfUl2ZpTtE=\n-----END PRIVATE KEY-----\n",
      "client_email":
          "firebase-adminsdk-fbsvc@bookmybarber-c0439.iam.gserviceaccount.com",
      "client_id": "109671272725974970432",
      "auth_uri": "https://accounts.google.com/o/oauth2/auth",
      "token_uri": "https://oauth2.googleapis.com/token",
      "auth_provider_x509_cert_url":
          "https://www.googleapis.com/oauth2/v1/certs",
      "client_x509_cert_url":
          "https://www.googleapis.com/robot/v1/metadata/x509/firebase-adminsdk-fbsvc%40bookmybarber-c0439.iam.gserviceaccount.com",
      "universe_domain": "googleapis.com",
    };

    List<String> scopes = [
      "https://www.googleapis.com/auth/firebase.messaging",
    ];

    try {
      final accountCredentials = auth.ServiceAccountCredentials.fromJson(
        serviceAccountJson,
      );
      final authClient = await auth.clientViaServiceAccount(
        accountCredentials,
        scopes,
      );
      String freshToken = authClient.credentials.accessToken.data;
      authClient.close();
      return freshToken;
    } catch (e) {
      debugPrint("Token Generator Error: $e");
      return '';
    }
  }

  // 🚀 CUSTOMER KO NOTIFICATION BHEJNE WALA FUNCTION
  Future<void> sendNotificationToCustomer(
    String customerId,
    String status,
  ) async {
    try {
      DocumentSnapshot custDoc = await FirebaseFirestore.instance
          .collection('customers')
          .doc(customerId)
          .get();

      if (!custDoc.exists) return;

      Map<String, dynamic> custData = custDoc.data() as Map<String, dynamic>;
      String? customerToken = custData['fcmToken'];

      if (customerToken == null || customerToken.isEmpty) {
        debugPrint("Customer ka FCM token nahi mila!");
        return;
      }

      String title = '';
      String body = '';

      if (status == 'accepted') {
        title = '🎉 Booking Confirmed!';
        body =
            'Barber ne aapki booking accept kar li hai. Time par pahunch jayiye!';
      } else if (status == 'declined') {
        title = '❌ Booking Cancelled';
        body =
            'Sorry, barber abhi available nahi hai. Kripya doosra time try karein.';
      } else if (status == 'completed') {
        title = '✅ Service Completed!';
        body =
            'Asha hai aapko service pasand aayi hogi. Kripya apna review dein!';
      }

      String serverAccessToken = await getAccessToken();
      String projectId = 'bookmybarber-c0439';

      var response = await http.post(
        Uri.parse(
          'https://fcm.googleapis.com/v1/projects/$projectId/messages:send',
        ),
        headers: <String, String>{
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $serverAccessToken',
        },
        body: jsonEncode({
          'message': {
            'token': customerToken,
            'notification': {'title': title, 'body': body},
            'android': {
              'priority': 'HIGH',
              'notification': {'sound': 'default'},
            },
            'data': {'type': 'booking_status_update', 'status': status},
          },
        }),
      );

      debugPrint("Customer Notification Status: ${response.statusCode}");
    } catch (e) {
      debugPrint("Notification bhejne mein error: $e");
    }
  }

  // 🔥 STATUS UPDATE & FIRE NOTIFICATION
  Future<void> _updateStatus(
    String docId,
    String newStatus,
    String customerId,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('bookings').doc(docId).update(
        {'status': newStatus},
      );

      await sendNotificationToCustomer(customerId, newStatus);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Booking marked as ${newStatus.toUpperCase()}!',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: newStatus == 'declined'
                ? Colors.red
                : Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA), // VIP Light Background
        appBar: AppBar(
          backgroundColor: Colors.white,
          title: Text(
            'Appointments',
            style: GoogleFonts.poppins(
              color: appDeepBlue,
              fontWeight: FontWeight.w700,
              fontSize: 22,
            ),
          ),
          iconTheme: const IconThemeData(color: appDeepBlue),
          elevation: 0,
          bottom: TabBar(
            indicatorColor: appSkyBlue,
            indicatorWeight: 3,
            labelColor: appSkyBlue,
            unselectedLabelColor: Colors.grey.shade500,
            labelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
            unselectedLabelStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            tabs: const [
              Tab(text: 'Pending'),
              Tab(text: 'Accepted'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildBookingList('pending'),
            _buildBookingList('accepted'),
            _buildBookingList('history'),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingList(String filterStatus) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .where('salonId', isEqualTo: currentUser?.uid)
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
              'Error loading bookings',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState(filterStatus);
        }

        if (filterStatus == 'pending') {
          int currentPendingCount = snapshot.data!.docs
              .where((doc) => doc['status'] == 'pending')
              .length;
          if (currentPendingCount > _lastPendingCount &&
              _lastPendingCount != 0) {
            _audioPlayer.play(AssetSource('sounds/notification.mp3'));
          }
          _lastPendingCount = currentPendingCount;
        }

        var bookings = snapshot.data!.docs.where((doc) {
          String status = doc['status'] ?? '';
          if (filterStatus == 'history') {
            return status == 'completed' || status == 'declined';
          }
          return status == filterStatus;
        }).toList();

        if (bookings.isEmpty) {
          return _buildEmptyState(filterStatus);
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            var booking = bookings[index].data() as Map<String, dynamic>;
            String docId = bookings[index].id;

            String custName = booking['customerName'] ?? 'Unknown Customer';
            String custId = booking['customerId'] ?? '';
            String price = booking['totalPrice']?.toString() ?? '0';
            String bDate = booking['bookingDate'] ?? '';
            String bTime = booking['bookingTime'] ?? '';
            String bStatus = booking['status'] ?? '';

            List<dynamic> services = booking['services'] ?? [];

            // Status Colors
            Color statusColor = Colors.grey;
            if (bStatus == 'pending') statusColor = Colors.orange;
            if (bStatus == 'accepted') statusColor = appSkyBlue;
            if (bStatus == 'completed') statusColor = Colors.green;
            if (bStatus == 'declined') statusColor = Colors.red;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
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
                      children: [
                        Expanded(
                          child: Text(
                            custName,
                            style: GoogleFonts.poppins(
                              color: appDeepBlue,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (filterStatus == 'history')
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              bStatus.toUpperCase(),
                              style: GoogleFonts.poppins(
                                color: statusColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        else
                          Text(
                            '₹$price',
                            style: GoogleFonts.poppins(
                              color: appDeepBlue,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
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
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "${services.length} Item(s) Booked",
                          style: GoogleFonts.poppins(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          "$bDate at $bTime",
                          style: GoogleFonts.poppins(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // 🔥 ACTION BUTTONS
                    if (bStatus == 'pending')
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red.shade600,
                                side: BorderSide(color: Colors.red.shade200),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed: () =>
                                  _updateStatus(docId, 'declined', custId),
                              child: Text(
                                'Decline',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green.shade600,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed: () =>
                                  _updateStatus(docId, 'accepted', custId),
                              child: Text(
                                'Accept',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                    if (bStatus == 'accepted')
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: appSkyBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: Text(
                            'Mark as Completed',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          onPressed: () =>
                              _updateStatus(docId, 'completed', custId),
                        ),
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
  Widget _buildEmptyState(String filterStatus) {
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
            'No $filterStatus bookings.',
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
