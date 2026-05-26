import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🎨 VIP FONT IMPORT
import 'package:google_fonts/google_fonts.dart';

// ✅ VIP CUSTOMER APP COLORS
const Color appLightBlue = Color(0xFFF0F7FF);
const Color appDeepBlue = Color(0xFF0A2540);
const Color appSkyBlue = Color(0xFF2196F3);

class BankDetailsScreen extends StatefulWidget {
  const BankDetailsScreen({super.key});

  @override
  State<BankDetailsScreen> createState() => _BankDetailsScreenState();
}

class _BankDetailsScreenState extends State<BankDetailsScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;

  // Form ki halat pe nazar rakhne ke liye Key
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _accNameController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _accNumberController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _upiController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadBankDetails();
  }

  Future<void> _loadBankDetails() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .get();
      if (doc.exists && doc.data() != null) {
        var data = doc.data() as Map<String, dynamic>;
        setState(() {
          _accNameController.text = data['accName'] ?? '';
          _bankNameController.text = data['bankName'] ?? '';
          _accNumberController.text = data['accNumber'] ?? '';
          _ifscController.text = data['ifscCode'] ?? '';
          _upiController.text = data['upiId'] ?? '';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveBankDetails() async {
    // Check karo ki kya saari MANDATORY fields bhari hain?
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('salons')
          .doc(currentUser!.uid)
          .update({
            'accName': _accNameController.text.trim(),
            'bankName': _bankNameController.text.trim(),
            'accNumber': _accNumberController.text.trim(),
            'ifscCode': _ifscController.text.trim().toUpperCase(),
            'upiId': _upiController.text.trim(),
          });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Details Saved Successfully! 🏦',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green.shade600,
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
            content: Text('Error: $e', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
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
          'Payout Details',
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
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 🛡️ VIP INFO BANNER
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: appLightBlue,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: appSkyBlue.withAlpha(50)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.security_rounded,
                            color: appSkyBlue,
                            size: 32,
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Text(
                              "Bank details are mandatory for safe payouts. UPI ID is optional.",
                              style: GoogleFonts.poppins(
                                color: appDeepBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 35),

                    Text(
                      'Bank Account Details',
                      style: GoogleFonts.poppins(
                        color: appDeepBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // 📝 INPUT FIELDS
                    _buildField(
                      _accNameController,
                      'Account Holder Name',
                      Icons.person_rounded,
                    ),
                    _buildField(
                      _bankNameController,
                      'Bank Name',
                      Icons.account_balance_rounded,
                    ),
                    _buildField(
                      _accNumberController,
                      'Account Number',
                      Icons.numbers_rounded,
                      type: TextInputType.number,
                    ),
                    _buildField(
                      _ifscController,
                      'IFSC Code',
                      Icons.qr_code_2_rounded,
                    ),

                    const SizedBox(height: 25),
                    Text(
                      'UPI Details',
                      style: GoogleFonts.poppins(
                        color: appDeepBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 15),

                    // 🚨 UPI OPTIONAL FIELD
                    _buildField(
                      _upiController,
                      'UPI ID (Optional)',
                      Icons.qr_code_scanner_rounded,
                      isMandatory: false,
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
                        onPressed: _isSaving ? null : _saveBankDetails,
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
                                'Save Details',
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
            ),
    );
  }

  // 🪄 MODERN TEXT FIELD BUILDER
  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
    bool isMandatory = true,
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
        validator: (value) {
          if (isMandatory && (value == null || value.trim().isEmpty)) {
            return 'This field is required'; // Laal warning!
          }
          return null;
        },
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
      ),
    );
  }
}
