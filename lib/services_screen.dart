import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  // 1. Naya Service Add karne ka Jadoo ✨ (Name = ID)
  Future<void> _addService() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) return;

    String serviceName = _nameController.text.trim();
    int servicePrice = int.parse(_priceController.text.trim());

    try {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .collection('services')
          .doc(serviceName) // 🔥 Yahan Random ID ki jagah Name pass kiya
          .set({
            'name': serviceName,
            'price': servicePrice,
            'addedAt': FieldValue.serverTimestamp(),
          });

      _nameController.clear();
      _priceController.clear();
      if (mounted) Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Service Added! ✅', style: GoogleFonts.poppins()),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding service!', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // 2. Service Update (Edit) karne ka Jadoo ✏️
  Future<void> _updateService(String oldDocId) async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) return;

    String newName = _nameController.text.trim();
    int newPrice = int.parse(_priceController.text.trim());

    try {
      // 🔥 Agar Barber ne Service ka naam change kiya hai, toh ID bhi change karni padegi
      if (newName != oldDocId) {
        // Naya Document banayenge naye naam ke sath
        await FirebaseFirestore.instance
            .collection('salons')
            .doc(currentUser!.uid)
            .collection('services')
            .doc(newName)
            .set({
              'name': newName,
              'price': newPrice,
              'addedAt': FieldValue.serverTimestamp(),
            });

        // Aur purana wala delete kar denge
        await FirebaseFirestore.instance
            .collection('salons')
            .doc(currentUser!.uid)
            .collection('services')
            .doc(oldDocId)
            .delete();
      } else {
        // 🔥 Agar sirf price change kiya hai (Naam same hai)
        await FirebaseFirestore.instance
            .collection('salons')
            .doc(currentUser!.uid)
            .collection('services')
            .doc(oldDocId)
            .update({'price': newPrice});
      }

      _nameController.clear();
      _priceController.clear();
      if (mounted) Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Service Updated! 🔄', style: GoogleFonts.poppins()),
          backgroundColor: appSkyBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Error updating service!',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // 3. Service Delete karne ka Function 🗑️
  Future<void> _deleteService(String docId) async {
    await FirebaseFirestore.instance
        .collection('salons')
        .doc(currentUser!.uid)
        .collection('services')
        .doc(docId)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Service Deleted! 🗑️', style: GoogleFonts.poppins()),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Add Service wala Popup Box 📦 (VIP Style)
  void _showAddServiceDialog() {
    _nameController.clear();
    _priceController.clear();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 24,
            right: 24,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Add New Service',
                style: GoogleFonts.poppins(
                  color: appDeepBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(
                _nameController,
                'Service Name (e.g. Haircut)',
                false,
              ),
              const SizedBox(height: 15),
              _buildTextField(_priceController, 'Price (₹)', true),
              const SizedBox(height: 25),
              _buildButton('Save Service', _addService, appDeepBlue),
            ],
          ),
        );
      },
    );
  }

  // Edit Service wala Popup Box ✏️ (VIP Style)
  void _showEditServiceDialog(
    String docId,
    String currentName,
    int currentPrice,
  ) {
    _nameController.text = currentName;
    _priceController.text = currentPrice.toString();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 24,
            right: 24,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Edit Service',
                style: GoogleFonts.poppins(
                  color: appSkyBlue,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(_nameController, 'Service Name', false),
              const SizedBox(height: 15),
              _buildTextField(_priceController, 'Price (₹)', true),
              const SizedBox(height: 25),
              _buildButton(
                'Update Service',
                () => _updateService(docId),
                appSkyBlue,
              ),
            ],
          ),
        );
      },
    );
  }

  // Sundar TextField banane ka chota sa helper (VIP Style)
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    bool isNumber,
  ) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: GoogleFonts.poppins(
        color: appDeepBlue,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.grey.shade600),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: appSkyBlue, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // Sundar Button banane ka helper (VIP Style)
  Widget _buildButton(String text, VoidCallback onPressed, Color color) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 5,
          shadowColor: color.withAlpha(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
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
          'Menu & Pricing',
          style: GoogleFonts.poppins(
            color: appDeepBlue,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
        iconTheme: const IconThemeData(color: appDeepBlue),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('salons')
            .doc(currentUser?.uid)
            .collection('services')
            .orderBy('addedAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: appSkyBlue),
            );
          }

          // EMPTY STATE (VIP Style)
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
                          color: Colors.black.withAlpha(5),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.list_alt_rounded,
                      size: 60,
                      color: appSkyBlue,
                    ),
                  ),
                  const SizedBox(height: 25),
                  Text(
                    'No Services Added Yet.',
                    style: GoogleFonts.poppins(
                      color: appDeepBlue,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Tap + to add your first service!',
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

          // SERVICES LIST (VIP Style)
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var service = snapshot.data!.docs[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(5),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: appLightBlue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.content_cut_rounded,
                      color: appSkyBlue,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    service['name'],
                    style: GoogleFonts.poppins(
                      color: appDeepBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      '₹${service['price']}',
                      style: GoogleFonts.poppins(
                        color: appSkyBlue,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit_rounded,
                          color: Colors.blueAccent,
                        ),
                        onPressed: () => _showEditServiceDialog(
                          service.id,
                          service['name'],
                          service['price'],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.delete_rounded,
                          color: Colors.red.shade400,
                        ),
                        onPressed: () => _deleteService(service.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: appDeepBlue,
        elevation: 5,
        onPressed: _showAddServiceDialog,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    );
  }
}
