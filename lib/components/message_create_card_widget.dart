import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ricki_coins_market_asel/providers/local_user_provider.dart';

class MessageCreateCardWidget extends StatefulWidget {
  const MessageCreateCardWidget({super.key});

  @override
  State<MessageCreateCardWidget> createState() => _MessageCreateWidgetState();
}

class _MessageCreateWidgetState extends State<MessageCreateCardWidget> {
  late TextEditingController _m_controller;

  @override
  void initState() {
    super.initState();
    _m_controller = TextEditingController();
  }

  @override
  void dispose() {
    _m_controller.dispose();
    super.dispose();
  }

  bool _isLoading = false;
  bool _isSaved = false;

  Future<void> _sendMessage() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final text = _m_controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _isLoading = true;
      _isSaved = false;
    });

    try {
      await userProvider.updateMarketMessage(text);
      setState(() => _isSaved = true);
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _isSaved = false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Market Shoutout",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF880E4F),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCE4EC).withOpacity(0.4),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    controller: _m_controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF880E4F),
                      fontSize: 14,
                    ),
                    decoration: InputDecoration(
                      hintText: 'What\'s on your mind?',
                      hintStyle: TextStyle(color: const Color(0xFF880E4F).withOpacity(0.3)),
                      prefixIcon: const Icon(Icons.chat_bubble_rounded, size: 18, color: Color(0xFFE91E8C)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _isLoading ? null : _sendMessage,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isSaved
                          ? [const Color(0xFF38EF7D), const Color(0xFF11998E)]
                          : [const Color(0xFFE91E8C), const Color(0xFF880E4F)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: (_isSaved ? const Color(0xFF38EF7D) : const Color(0xFFE91E8C)).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: _isLoading
                      ? const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          ),
                        )
                      : Icon(
                          _isSaved ? Icons.check_circle_rounded : Icons.send_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
