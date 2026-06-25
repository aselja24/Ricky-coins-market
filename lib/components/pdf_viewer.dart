import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:provider/provider.dart';
import 'package:ricki_coins_market_asel/providers/local_user_provider.dart';

// ─────────────────────────────────────────────────────────────
// Экран просмотра одного PDF + кнопка «Give Rickkoins»
// ─────────────────────────────────────────────────────────────
class PDFViewScreen extends StatelessWidget {
  final String url;
  final String title;
  final String authorId;

  PDFViewScreen({
    super.key,
    required this.url,
    required this.title,
    required this.authorId,
  });

  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: const Color(0xFFE91E8C),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: PdfViewer.uri(Uri.parse(url)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFE91E8C),
        foregroundColor: Colors.white,
        onPressed: () {
          if (currentUserId != authorId) {
            context.read<UserProvider>().giveRickCoins(authorId, 10);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('10 Rickkoins given!'),
                backgroundColor: Color(0xFF38EF7D),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("You can't give Rickkoins to yourself!"),
                backgroundColor: Colors.redAccent,
              ),
            );
          }
        },
        label: const Text('Give Rickkoins'),
        icon: const Icon(Icons.favorite),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Экран управления PDF: загрузка + список + переход к просмотру
// ─────────────────────────────────────────────────────────────
class PDFManagerScreen extends StatefulWidget {
  const PDFManagerScreen({super.key});

  @override
  State<PDFManagerScreen> createState() => _PDFManagerScreenState();
}

class _PDFManagerScreenState extends State<PDFManagerScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUserId =
      FirebaseAuth.instance.currentUser?.uid ?? '';

  double _uploadProgress = 0;
  bool _isUploading = false;

  // ── Загрузка PDF в Firebase Storage + запись в Firestore ──
  Future<void> _uploadPDF() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null) return;

    final file = File(result.files.single.path!);
    final fileName = result.files.single.name;

    setState(() {
      _isUploading = true;
      _uploadProgress = 0;
    });

    try {
      final ref = FirebaseStorage.instance.ref().child(
        'pdf/${DateTime.now().millisecondsSinceEpoch}_$fileName',
      );

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((event) {
        setState(() {
          _uploadProgress = event.bytesTransferred / event.totalBytes;
        });
      });

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('pdfs').add({
        'fileTitle': fileName,
        'downloadUrl': downloadUrl,
        'idUser': currentUserId,
        'score': 0,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF uploaded successfully! 🎉'),
            backgroundColor: Color(0xFF38EF7D),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = 0;
        });
      }
    }
  }

  // ── Удаление PDF (только своих файлов) ──
  Future<void> _deletePDF(String docId, String storageUrl) async {
    try {
      await FirebaseStorage.instance.refFromURL(storageUrl).delete();
      await _firestore.collection('pdfs').doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF deleted.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Delete failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // ── Диалог подтверждения удаления ──
  void _confirmDelete(String docId, String storageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete PDF'),
        content: const Text('Are you sure you want to delete this PDF?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _deletePDF(docId, storageUrl);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        title: const Text('PDF Library'),
        backgroundColor: const Color(0xFFE91E8C),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      // ── FAB: загрузить PDF ──
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFE91E8C),
        foregroundColor: Colors.white,
        onPressed: _isUploading ? null : _uploadPDF,
        icon: const Icon(Icons.upload_file),
        label: const Text('Upload PDF'),
      ),
      body: Column(
        children: [
          // ── Прогресс-бар загрузки ──
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child: _isUploading
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Uploading... ${(_uploadProgress * 100).toInt()}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE91E8C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _uploadProgress,
                            minHeight: 8,
                            backgroundColor: Colors.grey[300],
                            color: const Color(0xFFE91E8C),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ── Список PDF из Firestore ──
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('pdfs')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE91E8C),
                    ),
                  );
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.picture_as_pdf_rounded,
                            size: 64, color: Color(0xFFF48FB1)),
                        SizedBox(height: 12),
                        Text(
                          'No PDFs yet.\nTap "Upload PDF" to add one!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF880E4F),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final title = data['fileTitle'] ?? 'Unnamed PDF';
                    final url = data['downloadUrl'] ?? '';
                    final authorId = data['idUser'] ?? '';
                    final isOwner = authorId == currentUserId;

                    return _PDFCard(
                      title: title,
                      isOwner: isOwner,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PDFViewScreen(
                            url: url,
                            title: title,
                            authorId: authorId,
                          ),
                        ),
                      ),
                      onDelete: isOwner
                          ? () => _confirmDelete(doc.id, url)
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Карточка одного PDF файла
// ─────────────────────────────────────────────────────────────
class _PDFCard extends StatelessWidget {
  final String title;
  final bool isOwner;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _PDFCard({
    required this.title,
    required this.isOwner,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFF48FB1).withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Иконка PDF
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE91E8C).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.picture_as_pdf_rounded,
                color: Color(0xFFE91E8C),
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            // Название
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF495057),
                    ),
                  ),
                  if (isOwner)
                    const Text(
                      'Your file',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFFE91E8C),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            // Кнопка удаления (только для владельца)
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
                color: Colors.redAccent,
                tooltip: 'Delete',
              )
            else
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFFF48FB1),
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}
