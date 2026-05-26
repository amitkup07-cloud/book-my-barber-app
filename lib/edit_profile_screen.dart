import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart'; // 🔥 CROP TOOL IMPORT ADDED

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  final TextEditingController _salonNameController = TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  File? _newImageFile;
  String _currentImageUrl = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentData();
  }

  // Database se purana data laane ka jadoo ✨
  Future<void> _loadCurrentData() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          _salonNameController.text = data['salonName'] ?? '';
          _ownerNameController.text = data['ownerName'] ?? '';
          _phoneController.text = data['phone'] ?? '';
          _addressController.text = data['address'] ?? '';
          _currentImageUrl = data['imageUrl'] ?? '';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // 🔥 NAYI PHOTO UTHANE AUR CROP KARNE KA FUNCTION (VIP STYLE)
  Future<void> _pickImage() async {
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
      );

      if (pickedFile == null) return;

      // Crop Tool Open Hoga
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1), // Square crop
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Profile Photo',
            toolbarColor: appDeepBlue,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true,
            hideBottomControls: true,
          ),
          IOSUiSettings(
            title: 'Crop Profile Photo',
            aspectRatioLockEnabled: true,
          ),
        ],
      );

      if (croppedFile != null) {
        setState(() {
          _newImageFile = File(croppedFile.path);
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

  // Data Update karne ka function 🚀
  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    try {
      String finalImageUrl = _currentImageUrl;

      if (_newImageFile != null) {
        final storageRef = FirebaseStorage.instance.ref().child(
          'shop_images/${currentUser!.uid}.jpg',
        );
        await storageRef.putFile(_newImageFile!);
        finalImageUrl = await storageRef.getDownloadURL();
      }

      await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .update({
            'salonName': _salonNameController.text.trim(),
            'ownerName': _ownerNameController.text.trim(),
            'phone': _phoneController.text.trim(),
            'address': _addressController.text.trim(),
            'imageUrl': finalImageUrl,
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Profile Updated Successfully! ✨',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating profile: $e',
              style: GoogleFonts.poppins(),
            ),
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
          'Edit Profile',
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
                children: [
                  // 🖼️ PHOTO UPDATE UI (VIP Style)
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
                            image: _newImageFile != null
                                ? DecorationImage(
                                    image: FileImage(_newImageFile!),
                                    fit: BoxFit.cover,
                                  )
                                : (_currentImageUrl.isNotEmpty
                                      ? DecorationImage(
                                          image: NetworkImage(_currentImageUrl),
                                          fit: BoxFit.cover,
                                        )
                                      : null),
                          ),
                          child:
                              (_newImageFile == null &&
                                  _currentImageUrl.isEmpty)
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
                            Icons.edit_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ],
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
                    _ownerNameController,
                    'Owner Name',
                    Icons.person_rounded,
                  ),
                  _buildField(
                    _phoneController,
                    'Phone Number',
                    Icons.phone_rounded,
                    type: TextInputType.phone,
                  ),
                  _buildField(
                    _addressController,
                    'Full Address',
                    Icons.location_on_rounded,
                  ),

                  const SizedBox(height: 40),

                  // 💾 SAVE BUTTON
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
                      onPressed: _isSaving ? null : _saveProfile,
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
                              'Save Changes',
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
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(color: Colors.grey.shade500),
          prefixIcon: Icon(icon, color: appSkyBlue),
          filled: true,
          fillColor: Colors.white, // Safe white background for text field
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(16),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: appSkyBlue, width: 1.5),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
