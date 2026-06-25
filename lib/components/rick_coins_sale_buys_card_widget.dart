import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:ricki_coins_market_asel/providers/local_user_provider.dart';

class RickkoinSaleBayWidget extends StatefulWidget {
  const RickkoinSaleBayWidget({super.key});

  @override
  State<RickkoinSaleBayWidget> createState() => _RickkoinSaleBayWidgetState();
}

class _RickkoinSaleBayWidgetState extends State<RickkoinSaleBayWidget> {
  final TextEditingController _saleController = TextEditingController();
  final TextEditingController _buyController = TextEditingController();
  bool _isLoading = false;
  bool _isSaved = false;

  @override
  void dispose() {
    _saleController.dispose();
    _buyController.dispose();
    super.dispose();
  }

  Future<void> _saveOffer() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final int saleVal = int.tryParse(_saleController.text) ?? 0;
    final int buyVal = int.tryParse(_buyController.text) ?? 0;

    setState(() {
      _isLoading = true;
      _isSaved = false;
    });

    try {
      await userProvider.updateSaleIntent(saleVal);
      await userProvider.updateBuyIntent(buyVal);
      setState(() {
        _isSaved = true;
      });
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _isSaved = false);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            "Update Trading Intentions",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF880E4F),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: "I Sell",
                  controller: _saleController,
                  icon: Icons.upload_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  label: "I Buy",
                  controller: _buyController,
                  icon: Icons.download_rounded,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _isLoading ? null : _saveOffer,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _isSaved
                          ? [const Color(0xFF38EF7D), const Color(0xFF11998E)]
                          : [const Color(0xFFF48FB1), const Color(0xFFE91E8C)],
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
                      ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)))
                      : Icon(_isSaved ? Icons.done_all_rounded : Icons.save_rounded, color: Colors.white),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({required String label, required TextEditingController controller, required IconData icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF880E4F).withOpacity(0.5)),
        ),
        const SizedBox(height: 6),
        Container(
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFFCE4EC).withOpacity(0.4),
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF880E4F), fontSize: 16),
            decoration: InputDecoration(
              hintText: "0",
              prefixIcon: Icon(icon, size: 18, color: const Color(0xFFE91E8C)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }
}
