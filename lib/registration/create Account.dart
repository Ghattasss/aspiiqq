import 'dart:convert'; // Keep for debugging print

import 'package:flutter/material.dart';
import 'package:myfinalpro/models/doctor_model.dart';
import 'package:myfinalpro/registration/AccountConformation.dart';
import 'package:myfinalpro/services/Api_services.dart'; // Your ApiService
import 'package:myfinalpro/widget/custom.dart';

class CreateAccount extends StatefulWidget {
  // Receive the initially collected user data
  final Map<String, dynamic> initialUserData;

  const CreateAccount({super.key, required this.initialUserData});

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  bool isYesSelected = true; // Default to 'Yes'
  int? _selectedDoctorId;
  late Future<List<Doctor>> _doctorsFuture;

  final GlobalKey<FormState> _therapistFormKey =
      GlobalKey<FormState>(); // Key for therapist form validation

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _doctorsFuture = ApiService.getDoctors();
  }

  // Function to handle the final registration process
  Future<void> _performRegistration() async {
    // Clear previous errors and set loading state
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    int? finalDoctorId;

    if (isYesSelected) {
      if (!_therapistFormKey.currentState!.validate()) {
        setState(() => _isLoading = false);
        return;
      }
      finalDoctorId = _selectedDoctorId;
    } else {
      finalDoctorId = 0;
    }

    try {
      final Map<String, dynamic> finalRegisterData = {
        ...widget.initialUserData,
        'doctor_ID': finalDoctorId,
      };

      print(
          "Final Data Sent to Register API: ${json.encode(finalRegisterData)}"); // Debug log

      // --- Step 3: Call User Registration API ---
      final registerResponse = await ApiService.registerUser(finalRegisterData);

      if (registerResponse['success'] && mounted) {
        // Registration successful
        print("User registration successful!"); // Debug log
        final String userEmail = widget.initialUserData['email'] ??
            ''; // Get email for confirmation screen

        // Navigate to confirmation screen (ensure widget is still mounted)
        Navigator.pushAndRemoveUntil(
          // Use pushAndRemoveUntil to clear registration stack
          context,
          MaterialPageRoute(
            builder: (context) => AccountConformation(
              email: userEmail, // Pass email if needed by confirmation screen
            ),
          ),
          (Route<dynamic> route) => false, // Remove all previous routes
        );
      } else {
        // Registration failed
        setState(() {
          _errorMessage = 'فشل التسجيل: ${registerResponse['message']}';
        });
        print(
            "User registration failed: ${registerResponse['message']}"); // Debug log
      }
    } catch (e) {
      // Catch any other errors (network, unexpected exceptions)
      print('Registration process error: $e');
      setState(() {
        _errorMessage = 'حدث خطأ غير متوقع: $e';
      });
    } finally {
      // Ensure loading indicator is turned off
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: screenHeight * 0.06),
              // Header copied from original
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: screenWidth * 0.1,
                  ),
                  Expanded(
                    child: Center(
                      child: Image.asset(
                        "assets/images/logo.png",
                        width: screenWidth * 0.4,
                        height: screenHeight * 0.2,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  IconButton(
                      onPressed: () {
                        if (!_isLoading) {
                          Navigator.pop(context);
                        }
                      }, // Go back if not loading
                      icon: const Icon(
                        Icons.keyboard_arrow_right_outlined,
                        size: 40,
                        color: Color(0xFF2C73D9),
                      ))
                ],
              ),
              const Text(
                "إنشاء حساب",
                style: TextStyle(
                  color: Color(0xFF2C73D9),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                height: screenHeight * 0.01,
              ),
              // Progress indicator (Step 2) - Copied from original
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: screenWidth * 0.06, height: screenWidth * 0.06,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF2C73D9),
                    ), // Completed
                    child: Icon(Icons.check,
                        color: Colors.white, size: screenWidth * 0.035),
                  ),
                  Container(
                    width: screenWidth * 0.1,
                    height: 2,
                    color: const Color(0xFF2C73D9),
                  ),
                  // Connector active
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: screenWidth * 0.06, height: screenWidth * 0.06,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFF2C73D9), width: 2),
                        ), // Active
                      ),
                      Container(
                        width: screenWidth * 0.023, height: screenWidth * 0.023,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF2C73D9),
                        ), // Active dot
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: screenHeight * 0.01,
              ),
              const Text(
                "هل يتابع طفلك مع اخصائي نفسي؟",
                style: TextStyle(
                  color: Color(0xFF2C73D9),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: screenHeight * 0.03,
              ),
              // Yes/No selection - Copied from original
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Radio<bool>(
                    value: false,
                    groupValue: isYesSelected,
                    onChanged: (value) {
                      setState(() {
                        isYesSelected = value!;
                      });
                    },
                  ),
                  const Text("لا", style: TextStyle(fontFamily: 'cairo')),
                  SizedBox(width: screenWidth * 0.2),
                  Radio<bool>(
                    value: true,
                    groupValue: isYesSelected,
                    onChanged: (value) {
                      setState(() {
                        isYesSelected = value!;
                      });
                    },
                  ),
                  const Text("نعم", style: TextStyle(fontFamily: 'cairo')),
                ],
              ),
              SizedBox(
                height: screenHeight * 0.04,
              ),

              // Conditionally show therapist fields wrapped in a Form
              if (isYesSelected)
                Form(
                  key: _therapistFormKey, // Assign key here
                  child: Column(
                    children: [
                      const Text(
                        "معلومات الأخصائي النفسي لطفلك",
                        style: TextStyle(
                          color: Color(0xFF2C73D9),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      FutureBuilder<List<Doctor>>(
                        future: _doctorsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return const Center(
                                child: Text('خطأ في تحميل قائمة الأطباء'));
                          } else if (!snapshot.hasData ||
                              snapshot.data!.isEmpty) {
                            return const Center(
                                child: Text('لا يوجد أطباء متاحون'));
                          }
                          return DropdownButtonFormField<int>(
                            decoration: InputDecoration(
                              labelText: 'اختر الأخصائي',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            value: _selectedDoctorId,
                            items: snapshot.data!.map((doctor) {
                              return DropdownMenuItem<int>(
                                value: doctor.id,
                                child: Text(doctor.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedDoctorId = value;
                              });
                            },
                            validator: (value) {
                              if (isYesSelected && value == null) {
                                return 'الرجاء اختيار الأخصائي';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),

              // Show error message if exists
              if (_errorMessage != null)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                ),

              SizedBox(height: screenHeight * 0.03),
              // Submit Button
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _performRegistration,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C73D9),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "إنشاء حساب",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              SizedBox(height: screenHeight * 0.04), // Bottom padding
            ],
          ),
        ),
      ),
    );
  }
}
