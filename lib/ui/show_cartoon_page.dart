import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:ricki_coins_market_asel/models/btn_cartoon_model.dart';

class ShowCartoonPage extends StatefulWidget {
  final BtnCartoonModel btnCartoonModel;

  const ShowCartoonPage({Key? key, required this.btnCartoonModel}) : super(key: key);

  @override
  State<ShowCartoonPage> createState() => _ShowCartoonPageState();
}

class _ShowCartoonPageState extends State<ShowCartoonPage> {
  late final WebViewController _controller;
  bool _isLoading = true;
  double _loadingProgress = 0;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFFF0F5)) // Наш пастельный фон
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) {
              setState(() {
                _loadingProgress = progress / 100.0;
              });
            }
          },
          onPageStarted: (String url) {
            if (mounted) {
              setState(() => _isLoading = true);
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() => _isLoading = false);
            }
          },
          onWebResourceError: (WebResourceError error) {},
          onNavigationRequest: (NavigationRequest request) {
            // Разрешаем только ссылки на YouTube
            if (request.url.startsWith('https://www.youtube.com/') ||
                request.url.startsWith('https://youtube.com/') ||
                request.url.startsWith('https://youtu.be/')) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.btnCartoonModel.url));
  }

  // Функция для открытия видео во внешнем приложении (YouTube)
  Future<void> _launchExternal() async {
    final Uri url = Uri.parse(widget.btnCartoonModel.url);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Не удалось открыть ссылку: ${widget.btnCartoonModel.url}'),
            backgroundColor: const Color(0xFF880E4F),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5), // Пастельно-розовый фон
      appBar: AppBar(
        title: const Text(
          "Просмотр канала 🍿",
          style: TextStyle(
            color: Color(0xFF880E4F), // Наш глубокий винный цвет
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF880E4F)),
        // Легкая пастельная тень под AppBar
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF48FB1).withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
            ),
          ),
        ),
      ),

      body: Stack(
        children: [
          // Сам WebView (Видео)
          WebViewWidget(controller: _controller),

          // Кастомный экран загрузки
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: const Color(0xFFFFF0F5), // Мягкий фон экрана загрузки
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Пастельно-розовая светящаяся круглая аватарка
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF48FB1).withOpacity(0.4), // Розовое свечение
                            blurRadius: 25,
                            spreadRadius: 5,
                            offset: const Offset(0, 8),
                          ),
                        ],
                        image: DecorationImage(
                          image: AssetImage(widget.btnCartoonModel.image),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Стильный розовый индикатор
                    const CircularProgressIndicator(
                      color: Color(0xFFE91E8C), // Насыщенный розовый акцент
                      strokeWidth: 4,
                    ),
                    const SizedBox(height: 20),

                    // Текст с процентами загрузки на русском
                    Text(
                      "Загрузка вселенной... ${(_loadingProgress * 100).toInt()}%",
                      style: const TextStyle(
                        color: Color(0xFF880E4F),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),

      // Плавающая кнопка для открытия в YouTube
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF8BBD9), Color(0xFFE91E8C)], // Фирменный градиент
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE91E8C).withOpacity(0.4), // Мягкая розовая тень
              blurRadius: 15,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: FloatingActionButton(
          onPressed: _launchExternal,
          backgroundColor: Colors.transparent, // Цвет берется из градиента контейнера
          elevation: 0,
          tooltip: 'Открыть в приложении YouTube',
          child: const Icon(Icons.open_in_new_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}