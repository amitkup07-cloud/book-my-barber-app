import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart'; // 🔥 NAYA CROP TOOL IMPORT

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  // 1. Photo Gallery se utha kar Crop & Upload karne ka Jadoo ✨
  Future<void> _uploadPhoto() async {
    try {
      // A) Gallery se photo select karna
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile == null) return; // Agar back kar diya toh wapas

      // 🔥 B) CROP TOOL KA JADOO YAHAN HAI
      CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        aspectRatio: const CropAspectRatio(
          ratioX: 1,
          ratioY: 1,
        ), // Square shape fix kar di
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Your Work',
            toolbarColor: appDeepBlue,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: true, // Barber square shape badal na paye
            hideBottomControls: true, // UI clean rakhne ke liye
          ),
          IOSUiSettings(title: 'Crop Your Work', aspectRatioLockEnabled: true),
        ],
      );

      if (croppedFile == null)
        return; // Agar crop screen se back kiya toh cancel

      // C) Upload shuru
      setState(() => _isUploading = true);

      File imageFile = File(croppedFile.path); // Cropped photo le li
      String uniqueFileName = DateTime.now().millisecondsSinceEpoch.toString();

      // D) Storage mein upload
      final storageRef = FirebaseStorage.instance.ref().child(
        'portfolio_images/${currentUser!.uid}/$uniqueFileName.jpg',
      );
      await storageRef.putFile(imageFile);

      // E) Link nikalo
      String imageUrl = await storageRef.getDownloadURL();

      // F) Firestore database mein save karo
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .collection('portfolio')
          .add({
            'imageUrl': imageUrl,
            'uploadedAt': FieldValue.serverTimestamp(),
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Work Photo Added! 📸', style: GoogleFonts.poppins()),
            backgroundColor: Colors.green.shade600,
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
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  // 2. Photo Delete karne ka Jadoo 🗑️
  Future<void> _deletePhoto(String docId, String imageUrl) async {
    bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Delete Photo?',
              style: GoogleFonts.poppins(
                color: appDeepBlue,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            content: Text(
              'Are you sure you want to remove this photo from your portfolio?',
              style: GoogleFonts.poppins(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            actionsPadding: const EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: 20,
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(
                        'Delete',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ) ??
        false;

    if (!confirm) return;

    try {
      await FirebaseStorage.instance.refFromURL(imageUrl).delete();
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .collection('portfolio')
          .doc(docId)
          .delete();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error deleting photo!',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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
          'My Portfolio',
          style: GoogleFonts.poppins(
            color: appDeepBlue,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: appDeepBlue),
      ),
      body: Column(
        children: [
          if (_isUploading)
            const LinearProgressIndicator(
              color: appSkyBlue,
              backgroundColor: appLightBlue,
              minHeight: 4,
            ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('salons')
                  .doc(currentUser?.uid)
                  .collection('portfolio')
                  .orderBy('uploadedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: appSkyBlue),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: appSkyBlue.withAlpha(20),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.photo_library_rounded,
                            size: 60,
                            color: appSkyBlue,
                          ),
                        ),
                        const SizedBox(height: 25),
                        Text(
                          'Your gallery is empty.',
                          style: GoogleFonts.poppins(
                            color: appDeepBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Tap + to upload your best work!',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            color: Colors.grey.shade500,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 1,
                  ),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    var doc = snapshot.data!.docs[index];
                    String imageUrl = doc['imageUrl'];

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(10),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(imageUrl, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => _deletePhoto(doc.id, imageUrl),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(20),
                                      blurRadius: 5,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.delete_rounded,
                                  color: Colors.red.shade600,
                                  size: 20,
                                ),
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: appDeepBlue,
        elevation: 4,
        onPressed: _isUploading ? null : _uploadPhoto,
        child: _isUploading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(
                Icons.add_a_photo_rounded,
                color: Colors.white,
                size: 26,
              ),
      ),
    );
  }
}
