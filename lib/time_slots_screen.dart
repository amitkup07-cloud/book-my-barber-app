import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class TimeSlotsScreen extends StatefulWidget {
  const TimeSlotsScreen({super.key});

  @override
  State<TimeSlotsScreen> createState() => _TimeSlotsScreenState();
}

class _TimeSlotsScreenState extends State<TimeSlotsScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  TimeOfDay? _openTime;
  TimeOfDay? _closeTime;
  int _slotDuration = 30; // Default 30 minute ka ek kaam
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentTiming();
  }

  // Database se purani timing laane ka function
  Future<void> _loadCurrentTiming() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .get();
      if (doc.exists && doc.data() != null) {
        var data = doc.data() as Map<String, dynamic>;

        setState(() {
          // Firebase se time nikal kar wapas TimeOfDay mein badalna
          if (data['openTime'] != null) {
            _openTime = _stringToTime(data['openTime']);
          }
          if (data['closeTime'] != null) {
            _closeTime = _stringToTime(data['closeTime']);
          }
          _slotDuration = data['slotDuration'] ?? 30;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Time format ko theek karne ka chota function
  TimeOfDay _stringToTime(String timeString) {
    int hour = int.parse(timeString.split(":")[0]);
    int minute = int.parse(timeString.split(":")[1].split(" ")[0]);
    if (timeString.contains("PM") && hour != 12) hour += 12;
    if (timeString.contains("AM") && hour == 12) hour = 0;
    return TimeOfDay(hour: hour, minute: minute);
  }

  // Ghadi (Clock) dikhane ka function (VIP LIGHT THEME)
  Future<void> _selectTime(bool isOpeningTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isOpeningTime
          ? (_openTime ?? const TimeOfDay(hour: 9, minute: 0))
          : (_closeTime ?? const TimeOfDay(hour: 21, minute: 0)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: appDeepBlue, // Header background color
              onPrimary: Colors.white, // Header text color
              onSurface: appDeepBlue, // Body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: appSkyBlue, // Button text color
                textStyle: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isOpeningTime) {
          _openTime = picked;
        } else {
          _closeTime = picked;
        }
      });
    }
  }

  // Timing ko Firebase mein Save karna 🚀
  Future<void> _saveTimings() async {
    if (_openTime == null || _closeTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select both Opening and Closing times!',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Time ko padhne layak string ("09:00 AM") mein badalna
      String formattedOpen = _openTime!.format(context);
      String formattedClose = _closeTime!.format(context);

      await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .update({
            'openTime': formattedOpen,
            'closeTime': formattedClose,
            'slotDuration': _slotDuration,
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Timings Updated Successfully! ⏰',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // VIP Light Background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Manage Time Slots',
          style: GoogleFonts.poppins(
            color: appDeepBlue,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: appDeepBlue),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appSkyBlue))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Set Shop Timings',
                    style: GoogleFonts.poppins(
                      color: appDeepBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose when your salon opens and closes.',
                    style: GoogleFonts.poppins(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 35),

                  // Opening Time Box
                  _buildTimeBox(
                    'Opening Time',
                    _openTime == null ? 'Not Set' : _openTime!.format(context),
                    Icons.wb_sunny_rounded,
                    () => _selectTime(true),
                  ),
                  const SizedBox(height: 20),

                  // Closing Time Box
                  _buildTimeBox(
                    'Closing Time',
                    _closeTime == null
                        ? 'Not Set'
                        : _closeTime!.format(context),
                    Icons.nightlight_round,
                    () => _selectTime(false),
                  ),
                  const SizedBox(height: 40),

                  Text(
                    'Service Duration',
                    style: GoogleFonts.poppins(
                      color: appDeepBlue,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'How long does one average service take?',
                    style: GoogleFonts.poppins(
                      color: Colors.grey.shade600,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Slot Duration Dropdown (VIP Style)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(5),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _slotDuration,
                        dropdownColor: Colors.white,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: appSkyBlue,
                          size: 28,
                        ),
                        isExpanded: true,
                        style: GoogleFonts.poppins(
                          color: appDeepBlue,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        items: [15, 30, 45, 60, 90, 120].map((int value) {
                          return DropdownMenuItem<int>(
                            value: value,
                            child: Text('$value Minutes'),
                          );
                        }).toList(),
                        onChanged: (int? newValue) {
                          setState(() {
                            _slotDuration = newValue!;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: appDeepBlue,
                        elevation: 5,
                        shadowColor: appDeepBlue.withAlpha(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: _isSaving ? null : _saveTimings,
                      child: _isSaving
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              'Save Timings',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  // Sundar Time Box banane ka helper (VIP Style)
  Widget _buildTimeBox(
    String title,
    String timeText,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: appLightBlue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: appSkyBlue, size: 28),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  timeText,
                  style: GoogleFonts.poppins(
                    color: appDeepBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.edit_rounded,
                color: appSkyBlue,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
