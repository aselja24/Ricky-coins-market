import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../states/main_screen_state.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  File? _image;
  bool _isLoading = false;
  double _uploadProgress = 0;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _registerUser() async {
    final String nickname = _nicknameController.text.trim();
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (nickname.isEmpty || email.isEmpty || password.isEmpty) {
      _showToast("Please fill in all fields");
      return;
    }

    if (password.length < 6) {
      _showToast("Password must be at least 6 characters");
      return;
    }

    if (password != _confirmPasswordController.text.trim()) {
      _showToast("Passwords do not match");
      return;
    }

    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      final String uid = userCredential.user!.uid;
      String downloadUrl = '';

      if (_image != null) {
        try {
          setState(() => _uploadProgress = 0);
          final Reference storageRef = FirebaseStorage.instance
              .ref()
              .child('user_persons/$uid/avatar.png');
          final UploadTask uploadTask = storageRef.putFile(_image!);

          uploadTask.snapshotEvents.listen((event) {
            if (mounted) {
              setState(() {
                _uploadProgress = event.bytesTransferred / event.totalBytes;
              });
            }
          });

          final TaskSnapshot snapshot = await uploadTask;
          downloadUrl = await snapshot.ref.getDownloadURL();
        } catch (storageError) {
          debugPrint('Storage upload failed: $storageError');
          downloadUrl = '';
        }
      }

      await FirebaseFirestore.instance
          .collection('user_persons')
          .doc(uid)
          .set({
        'nickname': nickname,
        'email': email,
        'avatar': downloadUrl,
        'coins': 0,
        'buying': 0,
        'sales': 0,
        'message': 'Привет!',
        'individualBuy': 0,
        'individualSell': 0,
        'targetPartnerId': '',
      });

      _showToast("Registration Successful!");
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => MainScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      _showToast(e.message ?? 'Auth error');
    } catch (e) {
      _showToast('Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _uploadProgress = 0;
        });
      }
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isPassword = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF48FB1).withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF880E4F)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: const Color(0xFF880E4F).withOpacity(0.3)),
          prefixIcon: Icon(icon, color: const Color(0xFFE91E8C)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Stack(
        children: [
          Positioned(
            top: -100,
            right: -100,
            child: CircleAvatar(radius: 150, backgroundColor: const Color(0xFFFCE4EC)),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
              child: Column(
                children: [
                  const Text(
                    "Join Us",
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFF880E4F)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Create your account to start trading",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 40),
                  
                  // Avatar Picker
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: [Color(0xFFF48FB1), Color(0xFFE91E8C)]),
                            ),
                            child: CircleAvatar(
                              radius: 60,
                              backgroundColor: Colors.white,
                              backgroundImage: _image != null ? FileImage(_image!) : null,
                              child: _image == null
                                  ? const Icon(Icons.add_a_photo_rounded, size: 35, color: Color(0xFFF48FB1))
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: Color(0xFF880E4F), shape: BoxShape.circle),
                              child: const Icon(Icons.edit, color: Colors.white, size: 16),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildTextField(_nicknameController, "Nickname", Icons.person_outline_rounded),
                  _buildTextField(_emailController, "Email Address", Icons.email_outlined),
                  _buildTextField(_passwordController, "Password", Icons.lock_outline_rounded, isPassword: true),
                  _buildTextField(_confirmPasswordController, "Confirm Password", Icons.lock_clock_outlined, isPassword: true),

                  if (_isLoading) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _uploadProgress > 0 ? _uploadProgress : null,
                        color: const Color(0xFFE91E8C),
                        backgroundColor: Colors.white,
                        minHeight: 6,
                      ),
                    ),
                  ],
                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 65,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _registerUser,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E8C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                        elevation: 8,
                        shadowColor: const Color(0xFFE91E8C).withOpacity(0.5),
                      ),
                      child: const Text("Create Account", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Already have an account? Log in", style: TextStyle(color: Color(0xFF880E4F), fontWeight: FontWeight.w700)),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
