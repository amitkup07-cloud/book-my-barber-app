import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// 🔥 YAHAN PURANE GEOLOCATOR KI JAGAH NAYA SAFE PACKAGE HAI 🔥
import 'package:location/location.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_cropper/image_cropper.dart'; // 🔥 NAYA CROP TOOL YAHAN BHI AAGAYA

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

import 'dashboard_screen.dart';

// ✅ VIP LIGHT THEME COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class ShopSetupScreen extends StatefulWidget {
  const ShopSetupScreen({super.key});

  @override
  State<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends State<ShopSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _salonNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  double? _latitude;
  double? _longitude;
  bool _isLoading = false;
  bool _isGettingLocation = false;
  bool _isTermsAccepted = false;
  bool _locationError = false;

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // 📸 SETUP SCREEN MEIN BHI CROP KA JADOO (ERROR FIXED)
  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 60, // Photo size thoda compress kardi
      );

      if (pickedFile == null) return;

      // 🔥 CROP TOOL OPEN HOGA
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1), // Square crop
        // 🔥 Yahan se 'cropStyle' wali line hata di hai! 🔥
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Shop Photo',
            toolbarColor: appDeepBlue,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            hideBottomControls: true,
          ),
          IOSUiSettings(title: 'Crop Shop Photo', aspectRatioLockEnabled: true),
        ],
      );

      if (croppedFile != null) {
        setState(() {
          _imageFile = File(croppedFile.path); // Crop ki hui photo save
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to pick or crop image!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // 🚀 NAYA LOCATION FUNCTION JO REALME PE CRASH NAHI HOGA
  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);
    try {
      Location location = Location();

      bool serviceEnabled;
      PermissionStatus permissionGranted;
      LocationData locationData;

      // 1. Check karega ki phone ka GPS ON hai ya nahi
      serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          setState(() => _isGettingLocation = false);
          return;
        }
      }

      // 2. Check karega ki Location ki permission mili hai ya nahi
      permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          setState(() => _isGettingLocation = false);
          return;
        }
      }

      // 3. Location fetch karega (Bina kisi crash ke!)
      locationData = await location.getLocation();

      setState(() {
        _latitude = locationData.latitude;
        _longitude = locationData.longitude;
        _isGettingLocation = false;
        _locationError = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Location Captured! 📍',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() => _isGettingLocation = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not fetch location. Try again.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.gavel_rounded, color: appSkyBlue),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Terms & Conditions',
                style: GoogleFonts.poppins(
                  color: appDeepBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance
              .collection('settings')
              .doc('terms')
              .get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 100,
                child: Center(
                  child: CircularProgressIndicator(color: appSkyBlue),
                ),
              );
            }
            if (snapshot.hasError ||
                !snapshot.hasData ||
                !snapshot.data!.exists) {
              return Text(
                "Error loading terms. Please check your internet or contact Admin.",
                style: GoogleFonts.poppins(color: Colors.redAccent),
              );
            }
            String termsText =
                snapshot.data!.get('content') ?? "No terms available.";
            return SingleChildScrollView(
              child: Text(
                termsText,
                style: GoogleFonts.poppins(
                  color: Colors.grey.shade700,
                  height: 1.6,
                  fontSize: 14,
                ),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Close',
              style: GoogleFonts.poppins(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: appSkyBlue,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              setState(() => _isTermsAccepted = true);
              Navigator.pop(context);
            },
            child: Text(
              'I Accept',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveShopDetails() async {
    setState(() {
      _locationError = (_latitude == null || _longitude == null);
    });

    bool isFormValid = _formKey.currentState!.validate();

    if (!isFormValid || _locationError) {
      if (_locationError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Location is Mandatory! Please tap to fetch. 📍',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    if (!_isTermsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please accept Terms & Conditions to proceed! 📜',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please add a shop photo! 📸',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.orange.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String imageUrl = '';
        final storageRef = FirebaseStorage.instance.ref().child(
          'shop_images/${user.uid}.jpg',
        );
        await storageRef.putFile(_imageFile!);
        imageUrl = await storageRef.getDownloadURL();

        await FirebaseFirestore.instance.collection('salons').doc(user.uid).set(
          {
            'salonName': _salonNameController.text.trim(),
            'address': _addressController.text.trim(),
            'phone': _phoneController.text.trim(),
            'imageUrl': imageUrl,
            'location': {'lat': _latitude, 'lng': _longitude},
            'ownerId': user.uid,
            'isOnline': true,
            'createdAt': FieldValue.serverTimestamp(),
          },
        );

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        }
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
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
          "Setup Your Shop",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: appDeepBlue,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              // 🖼️ PHOTO UPLOAD UI (VIP)
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      height: 130,
                      width: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: appLightBlue,
                        border: Border.all(
                          color: appSkyBlue.withAlpha(80),
                          width: 4,
                        ),
                        image: _imageFile != null
                            ? DecorationImage(
                                image: FileImage(_imageFile!),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _imageFile == null
                          ? const Icon(
                              Icons.storefront_rounded,
                              size: 60,
                              color: appSkyBlue,
                            )
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: appSkyBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: appSkyBlue.withAlpha(50),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Upload Shop Photo',
                style: GoogleFonts.poppins(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 40),

              // 📝 TEXT FIELDS
              _buildField(
                _salonNameController,
                'Shop Name',
                Icons.store_rounded,
              ),
              _buildField(
                _addressController,
                'Full Address',
                Icons.location_on_rounded,
              ),
              _buildField(
                _phoneController,
                'Contact Number',
                Icons.phone_rounded,
                type: TextInputType.phone,
              ),

              const SizedBox(height: 10),

              // 📍 SMART LOCATION BUTTON (VIP)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _isGettingLocation ? null : _getCurrentLocation,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: _locationError
                          ? Colors.redAccent
                          : (_latitude != null
                                ? Colors.green.shade400
                                : Colors.grey.shade200),
                      width: _locationError || _latitude != null ? 2 : 1.5,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(5),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _latitude != null
                            ? Icons.check_circle_rounded
                            : Icons.gps_fixed_rounded,
                        color: _locationError
                            ? Colors.redAccent
                            : (_latitude != null
                                  ? Colors.green.shade500
                                  : appSkyBlue),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _isGettingLocation
                            ? 'Fetching Location...'
                            : (_latitude != null
                                  ? 'Location Captured Successfully'
                                  : 'Tap to fetch Shop Location *'),
                        style: GoogleFonts.poppins(
                          color: _locationError
                              ? Colors.redAccent
                              : (_latitude != null
                                    ? Colors.green.shade700
                                    : appDeepBlue),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // 📜 TERMS & CONDITIONS
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: appLightBlue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: appSkyBlue.withAlpha(50)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Checkbox(
                      value: _isTermsAccepted,
                      activeColor: appSkyBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      side: BorderSide(color: Colors.grey.shade500, width: 2),
                      onChanged: (val) {
                        setState(() => _isTermsAccepted = val!);
                      },
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "I accept the Partner Terms & Conditions.",
                            style: GoogleFonts.poppins(
                              color: appDeepBlue,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: _showTermsDialog,
                            child: Text(
                              "Read Terms & Conditions",
                              style: GoogleFonts.poppins(
                                color: appSkyBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 💾 SUBMIT BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isTermsAccepted
                        ? appDeepBlue
                        : Colors.grey.shade300,
                    elevation: _isTermsAccepted ? 5 : 0,
                    shadowColor: appDeepBlue.withAlpha(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _isLoading ? null : _saveShopDetails,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          'Save & Go to Dashboard',
                          style: GoogleFonts.poppins(
                            color: _isTermsAccepted
                                ? Colors.white
                                : Colors.grey.shade600,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // 🪄 MODERN TEXT FIELD BUILDER
  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        style: GoogleFonts.poppins(
          color: appDeepBlue,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Icon(icon, color: appSkyBlue),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(16),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: appSkyBlue, width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.redAccent, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        validator: (v) => v!.trim().isEmpty ? 'This field is required' : null,
      ),
    );
  }
}
