import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ricki_coins_market_asel/providers/local_user_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

// ─────────────────────────────────────────────────────────────
// Экран просмотра одного Word файла + кнопка «Give Rickkoins»
// ─────────────────────────────────────────────────────────────
class WordReadingPage extends StatefulWidget {
  final String url;
  final String title;
  final String authorId;

  const WordReadingPage({
    super.key,
    required this.url,
    required this.title,
    required this.authorId,
  });

  @override
  State<WordReadingPage> createState() => _WordReadingPageState();
}

class _WordReadingPageState extends State<WordReadingPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    final String googleDocsUrl =
        'https://docs.google.com/gview?embedded=true&url='
        '${Uri.encodeComponent(widget.url)}';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() {
            _isLoading = true;
            _hasError = false;
          }),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView Error: ${error.description}');
            setState(() {
              _isLoading = false;
              _hasError = true;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(googleDocsUrl));
  }

  // Перезагрузка страницы
  void _reload() {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    _initWebView();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reload',
            onPressed: _reload,
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),

          // Индикатор загрузки
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            ),

          // Ошибка загрузки
          if (_hasError && !_isLoading)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 64,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Failed to load document.\nPlease try reloading.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.black54),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Reload'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        onPressed: () {
          if (currentUserId != widget.authorId) {
            context.read<UserProvider>().giveRickCoins(widget.authorId, 10);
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
        label: const Text('Reward Author'),
        icon: const Icon(Icons.star_rounded),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Экран управления Word: загрузка + список + переход к просмотру
// ─────────────────────────────────────────────────────────────
class WordManagerScreen extends StatefulWidget {
  const WordManagerScreen({super.key});

  @override
  State<WordManagerScreen> createState() => _WordManagerScreenState();
}

class _WordManagerScreenState extends State<WordManagerScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

  double _uploadProgress = 0;
  bool _isUploading = false;

  // ── Загрузка Word в Firebase Storage + запись в Firestore ──
  Future<void> _uploadWord() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['doc', 'docx'],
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
        'word/${DateTime.now().millisecondsSinceEpoch}_$fileName',
      );

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((event) {
        setState(() {
          _uploadProgress = event.bytesTransferred / event.totalBytes;
        });
      });

      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('word_files').add({
        'fileTitle': fileName,
        'downloadUrl': downloadUrl,
        'idUser': currentUserId,
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Word file uploaded successfully!'),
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

  // ── Удаление Word файла (только своих) ──
  Future<void> _deleteWord(String docId, String storageUrl) async {
    try {
      await FirebaseStorage.instance.refFromURL(storageUrl).delete();
      await _firestore.collection('word_files').doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File deleted.'),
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
        title: const Text('Delete Word File'),
        content: const Text('Are you sure you want to delete this file?'),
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
              _deleteWord(docId, storageUrl);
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
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        title: const Text('Word Library'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        onPressed: _isUploading ? null : _uploadWord,
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('Upload Word'),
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
                            color: Colors.blueAccent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: _uploadProgress,
                            minHeight: 8,
                            backgroundColor: Colors.grey[300],
                            color: Colors.blueAccent,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // ── Список Word файлов из Firestore ──
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection('word_files')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.blueAccent),
                  );
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.description_rounded,
                          size: 64,
                          color: Color(0xFF90CAF9),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No Word files yet.\nTap "Upload Word" to add one!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.blueAccent,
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
                    final title = data['fileTitle'] ?? 'Unnamed File';
                    final url = data['downloadUrl'] ?? '';
                    final authorId = data['idUser'] ?? '';
                    final isOwner = authorId == currentUserId;

                    return _WordCard(
                      title: title,
                      isOwner: isOwner,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WordReadingPage(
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
// Карточка одного Word файла
// ─────────────────────────────────────────────────────────────
class _WordCard extends StatelessWidget {
  final String title;
  final bool isOwner;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _WordCard({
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
              color: Colors.blueAccent.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Иконка Word
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.description_rounded,
                color: Colors.blueAccent,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            // Название файла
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
                        color: Colors.blueAccent,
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
                color: Color(0xFF90CAF9),
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}
