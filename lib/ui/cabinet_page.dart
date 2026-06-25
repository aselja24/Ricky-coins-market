import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:ricki_coins_market_asel/app_navigation.dart';
import 'package:ricki_coins_market_asel/components/top_bar_widget.dart';
import 'package:ricki_coins_market_asel/providers/local_user_provider.dart';

class CabinetPage extends StatefulWidget {
  const CabinetPage({super.key});
  @override
  State<CabinetPage> createState() => _CabinetPageState();
}

class _CabinetPageState extends State<CabinetPage> {
  FirebaseAuth auth = FirebaseAuth.instance;

  User? get currentUser => auth.currentUser;

  double uploadProgress = 0;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> uploadFile(String type) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: type == 'pdf' ? ['pdf'] : ['docx', 'doc']);

      if (result != null) {
        File file = File(result.files.single.path!);
        String fileName = result.files.single.name;
        var ref = FirebaseStorage.instance.ref().child(
          '$type/${DateTime.now().millisecondsSinceEpoch}',
        );
        UploadTask uploadTask = ref.putFile(file);
        uploadTask.snapshotEvents.listen((event) {
          setState(() {
            uploadProgress = event.bytesTransferred / event.totalBytes;
          });
        });
        var snapshot = await uploadTask;
        String url = await snapshot.ref.getDownloadURL();

        await _firestore.collection(type == 'pdf' ? 'pdfs' : 'words').add({
          type == 'pdf' ? 'fileTitle' : 'fileWordTitle': fileName,
          type == 'pdf' ? 'downloadUrl' : 'downloadWordUrl': url,
          'idUser': FirebaseAuth.instance.currentUser!.uid,
          'score': 0,
          'timestamp': FieldValue.serverTimestamp(),
        });

        // Add achievement for first upload
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        userProvider.addAchievement("contributor");

        setState(() {
          uploadProgress = 0;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("File uploaded successfully! 🚀"),
              backgroundColor: Color(0xFFE91E8C),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Upload error: $e"),
            backgroundColor: const Color(0xFF880E4F),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _claimBonus(UserProvider provider) async {
    try {
      final bonus = await provider.claimDailyBonus();
      if (mounted) {
        _showBonusDialog(bonus);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll("Exception: ", "")),
            backgroundColor: const Color(0xFF880E4F),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showBonusDialog(int amount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset('assets/lottie/coin.json', height: 150),
            const Text(
              "Wubba Lubba Dub Dub!",
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: Color(0xFF880E4F)),
            ),
            const SizedBox(height: 10),
            Text(
              "You found $amount Rick Coins in the portal!",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E8C),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text("Nice!", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final userData = userProvider.userData;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Stack(
        children: [
          Positioned(
            bottom: -50,
            left: -50,
            child: CircleAvatar(
              radius: 120,
              backgroundColor: const Color(0xFFF48FB1).withOpacity(0.08),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  const TopBarWidget(showLogoutButton: false),

                  // --- DAILY BONUS SECTION ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                    child: GestureDetector(
                      onTap: () => _claimBonus(userProvider),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF880E4F), Color(0xFFE91E8C)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE91E8C).withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
                            const SizedBox(width: 15),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Daily Portal Bonus",
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
                                  ),
                                  Text(
                                    "Tap to claim your daily coins!",
                                    style: TextStyle(color: Colors.white70, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Заголовок
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Creative Cabinet",
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF880E4F),
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          "Your portal for scenario contribution",
                          style: TextStyle(
                            fontSize: 14,
                            color: const Color(0xFF880E4F).withOpacity(0.6),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Полоса загрузки
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    child: uploadProgress > 0
                        ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Uploading... ${(uploadProgress * 100).toInt()}%",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFE91E8C)),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: uploadProgress,
                              minHeight: 8,
                              backgroundColor: Colors.white,
                              color: const Color(0xFFE91E8C),
                            ),
                          ),
                        ],
                      ),
                    )
                        : const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 12),

                  // Кнопки загрузки
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        _buildUploadCard(
                          label: 'PDF Script',
                          icon: Icons.picture_as_pdf_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF880E4F), Color(0xFFE91E8C)],
                          ),
                          onPressed: () => uploadFile('pdf'),
                        ),
                        const SizedBox(width: 16),
                        _buildUploadCard(
                          label: 'Word Script',
                          icon: Icons.description_rounded,
                          gradient: const LinearGradient(
                            colors: [Color(0xFFF48FB1), Color(0xFFE91E8C)],
                          ),
                          onPressed: () => uploadFile('word'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- ACHIEVEMENTS SECTION ---
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                    child: Text(
                      "Achievements 🏆",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF880E4F)),
                    ),
                  ),
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        _buildAchievementBadge(
                          icon: Icons.handshake_rounded,
                          label: "First Trade",
                          isUnlocked: userData?.achievements.contains("first_trade") ?? false,
                          color: Colors.orange,
                        ),
                        _buildAchievementBadge(
                          icon: Icons.drive_folder_upload_rounded,
                          label: "Contributor",
                          isUnlocked: userData?.achievements.contains("contributor") ?? false,
                          color: Colors.blue,
                        ),
                        _buildAchievementBadge(
                          icon: Icons.monetization_on_rounded,
                          label: "Millionaire",
                          isUnlocked: userData?.achievements.contains("millionaire") ?? false,
                          color: Colors.amber,
                        ),
                        _buildAchievementBadge(
                          icon: Icons.verified_user_rounded,
                          label: "Member",
                          isUnlocked: true, // Always unlocked
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Списки файлов
                  _buildModernScenarioList(
                    path: 'pdfs',
                    icon: Icons.picture_as_pdf_rounded,
                    iconColor: const Color(0xFFE91E8C),
                    title: "PDF Scenarios",
                  ),
                  const SizedBox(height: 24),
                  _buildModernScenarioList(
                    path: 'words',
                    icon: Icons.description_rounded,
                    iconColor: const Color(0xFF6200EA),
                    title: "Word Scenarios",
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementBadge({
    required IconData icon,
    required String label,
    required bool isUnlocked,
    required Color color,
  }) {
    return Container(
      width: 80,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isUnlocked ? color.withOpacity(0.15) : Colors.grey[200],
              shape: BoxShape.circle,
              border: isUnlocked ? Border.all(color: color, width: 2) : null,
            ),
            child: Icon(icon, color: isUnlocked ? color : Colors.grey[400], size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isUnlocked ? Colors.black87 : Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard({
    required String label,
    required IconData icon,
    required LinearGradient gradient,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: gradient.colors.last.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernScenarioList({
    required String path,
    required IconData icon,
    required Color iconColor,
    required String title,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Text(
            title,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Color(0xFF880E4F)
            ),
          ),
        ),
        SizedBox(
          height: 140,
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection(path).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Center(child: Text("Error loading data"));
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator(color: iconColor));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(left: 24, top: 10),
                  child: Text("No scripts uploaded yet.", style: TextStyle(color: Colors.grey[500])),
                );
              }

              final items = snapshot.data!.docs;

              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final data = items[index].data() as Map<String, dynamic>;
                  final fileName = (path == 'words')
                      ? (data['fileWordTitle'] ?? 'Unnamed')
                      : (data['fileTitle'] ?? 'Unnamed');
                  final url = (path == 'words')
                      ? (data['downloadWordUrl'] ?? '')
                      : (data['downloadUrl'] ?? '');

                  return GestureDetector(
                    onTap: () {
                      if (path == 'pdfs') {
                        Navigator.pushNamed(context, AppNavigation.pdfView, arguments: {'url': url, 'title': fileName, 'authorId': data['idUser']});
                      } else {
                        Navigator.pushNamed(context, AppNavigation.wordView, arguments: {'url': url, 'title': fileName, 'authorId': data['idUser']});
                      }
                    },
                    child: Container(
                      width: 120,
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(icon, size: 24, color: iconColor),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            fileName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF495057),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
