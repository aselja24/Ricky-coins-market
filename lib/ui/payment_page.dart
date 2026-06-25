import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ricki_coins_market_asel/providers/local_user_provider.dart';

class PaymentPage extends StatefulWidget {
  final String partnerUid;
  final int passed_amount;
  final String partnerNickname;
  final String pageLable;

  const PaymentPage({
    super.key,
    required this.partnerUid,
    required this.passed_amount,
    required this.partnerNickname,
    required this.pageLable,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late TextEditingController _amountController;
  late int _chosenAmount;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    if (widget.pageLable == "from_two_person_trade") {
      _chosenAmount = widget.passed_amount;
    } else {
      _chosenAmount = 0;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF880E4F)),
        title: const Text(
          "Оплата",
          style: TextStyle(
            color: Color(0xFF880E4F),
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF8BBD9), Color(0xFFE91E8C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF48FB1).withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Итого к оплате",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "\$${_chosenAmount * 10}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "За $_chosenAmount RickCoins",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            if (widget.pageLable == "from_info_page")
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF48FB1).withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(color: Color(0xFF880E4F), fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: "Сколько Rick-Coins купить?",
                      labelStyle: TextStyle(color: const Color(0xFF880E4F).withOpacity(0.5)),
                      filled: true,
                      fillColor: Colors.white,
                      prefixIcon: const Icon(Icons.add_shopping_cart, color: Color(0xFFE91E8C)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(color: Color(0xFFE91E8C), width: 1.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (val) {
                      setState(() {
                        _chosenAmount = int.tryParse(val) ?? 0;
                      });
                    },
                  ),
                ),
              ),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Выберите способ оплаты",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF880E4F),
                ),
              ),
            ),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.3,
              children: [
                _paymentCard(
                  context: context,
                  nameBankCard: "VISA / MASTER",
                  partnerNickname: widget.partnerNickname,
                  gradient: const LinearGradient(colors: [Color(0xFFF8BBD9), Color(0xFFE91E8C)]),
                  shadowColor: const Color(0xFFF48FB1),
                  icon: Icons.credit_card_rounded,
                ),
                _paymentCard(
                  context: context,
                  nameBankCard: "PAYPAL",
                  partnerNickname: widget.partnerNickname,
                  gradient: const LinearGradient(colors: [Color(0xFFE1BEE7), Color(0xFF9C27B0)]),
                  shadowColor: const Color(0xFFE1BEE7),
                  icon: Icons.account_balance_wallet_rounded,
                ),
                _paymentCard(
                  context: context,
                  nameBankCard: "M-BANK",
                  partnerNickname: widget.partnerNickname,
                  gradient: const LinearGradient(colors: [Color(0xFFC8E6C9), Color(0xFF4CAF50)]),
                  shadowColor: const Color(0xFFC8E6C9),
                  icon: Icons.account_balance_rounded,
                ),
                _paymentCard(
                  context: context,
                  nameBankCard: "O!ДЕНЬГИ",
                  partnerNickname: widget.partnerNickname,
                  gradient: const LinearGradient(colors: [Color(0xFFFFCC80), Color(0xFFFF9800)]),
                  shadowColor: const Color(0xFFFFCC80),
                  icon: Icons.phone_android_rounded,
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _paymentCard({
    required BuildContext context,
    required String nameBankCard,
    required String partnerNickname,
    required LinearGradient gradient,
    required Color shadowColor,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        if (_chosenAmount <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Пожалуйста, сначала укажите количество коинов!"),
              backgroundColor: Color(0xFFE91E8C),
            ),
          );
          return;
        }
        _showConfirmationDialog(context, nameBankCard, partnerNickname);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 36),
            const SizedBox(height: 8),
            Text(
              nameBankCard,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showConfirmationDialog(
      BuildContext context,
      String nameBankCard,
      String partnerNickname,
      ) {
    final userProvider = context.read<UserProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFFF0F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Подтверждение операции',
          style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF880E4F)),
        ),
        content: Text(
          "Подтверждая действие, вы спишете \$${_chosenAmount * 10} "
              "с вашего кошелька $nameBankCard "
              "для покупки $_chosenAmount Rickcoins у ${widget.pageLable == "from_info_page" ? "системы" : partnerNickname}.",
          style: const TextStyle(fontSize: 15, height: 1.4, color: Color(0xFF880E4F)),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("Отмена", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E8C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              try {
                // Если покупка из InfoPage — просто начисляем себе коины
                if (widget.pageLable == "from_info_page") {
                  await userProvider.giveRickCoins(widget.partnerUid, _chosenAmount);
                } else {
                  // Если сделка между людьми — переводим от одного другому
                  await userProvider.acceptIndividualSell(
                    widget.partnerUid,
                    _chosenAmount,
                  );
                }
                
                if (context.mounted) {
                  Navigator.pop(dialogContext); // Закрываем этот диалог
                  _showFinalSuccess(context, nameBankCard, partnerNickname);
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: const Color(0xFF880E4F),
                    content: Text("Ошибка транзакции: $e"),
                  ),
                );
              }
            },
            child: const Text("ОПЛАТИТЬ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showFinalSuccess(
      BuildContext context,
      String nameBankCard,
      String partnerNickname,
      ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFFF0F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Color(0xFF4CAF50),
              size: 80,
            ),
            const SizedBox(height: 16),
            const Text(
              "Успешно!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF880E4F),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "С вашего $nameBankCard-кошелька успешно списано "
                  "\$${_chosenAmount * 10} за покупку $_chosenAmount "
                  "Rickcoins.",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF880E4F), height: 1.4),
            ),
            const SizedBox(height: 16),
            Text(
              "Дата: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
              style: TextStyle(fontWeight: FontWeight.bold, color: const Color(0xFF880E4F).withOpacity(0.5)),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE91E8C),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                // Сначала закрываем диалог, затем уходим на главную
                Navigator.of(dialogContext).pop();
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              },
              child: const Text("Отлично", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
