import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ricki_coins_market_asel/providers/local_user_provider.dart';
import 'package:ricki_coins_market_asel/components/two_trade_sale.dart';
import 'package:ricki_coins_market_asel/components/two_trade_buy.dart';

class TwoPersonTradePage extends StatefulWidget {
  final String nickname;
  final String uid;

  const TwoPersonTradePage({
    super.key,
    required this.nickname,
    required this.uid,
  });

  @override
  State<TwoPersonTradePage> createState() => _TwoPersonTradePageState();
}

class _TwoPersonTradePageState extends State<TwoPersonTradePage> {
  final TextEditingController _chatController = TextEditingController();

  int _mySellOffer = 0;
  int _myBuyOffer = 0;
  late UserProvider _userProviderRef;
  late String _currentUserId;
  late String _chatRoomId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _userProviderRef = Provider.of<UserProvider>(context, listen: false);
    _currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
    _chatRoomId = _getChatRoomId(_currentUserId, widget.uid);
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  String _getChatRoomId(String user1, String user2) {
    List<String> ids = [user1, user2];
    ids.sort();
    return ids.join("_");
  }

  void _sendMessage() async {
    if (_chatController.text.trim().isEmpty) return;
    String text = _chatController.text;
    _chatController.clear();
    await FirebaseFirestore.instance
        .collection('chat_rooms')
        .doc(_chatRoomId)
        .collection('messages')
        .add({
      'senderId': _currentUserId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  void _sendProposal() {
    _userProviderRef.updateIndividualOffer(
      _myBuyOffer,
      _mySellOffer,
      widget.uid,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Предложение отправлено! 🚀"),
        backgroundColor: Color(0xFFE91E8C),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF880E4F)),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: const Color(0xFFFCE4EC),
              child: Text(widget.nickname[0].toUpperCase(), style: const TextStyle(color: Color(0xFFE91E8C), fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.nickname, style: const TextStyle(color: Color(0xFF880E4F), fontWeight: FontWeight.w900, fontSize: 18)),
                const Text("Торговая сессия", style: TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('user_persons').doc(widget.uid).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var partnerData = snapshot.data!.data() as Map<String, dynamic>? ?? {};
                int partnerWantsToSell = partnerData['targetPartnerId'] == _currentUserId ? (partnerData['individualSell'] ?? 0) : 0;
                int partnerWantToBuy = partnerData['targetPartnerId'] == _currentUserId ? (partnerData['individualBuy'] ?? 0) : 0;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Моё личное предложение 💼", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF880E4F))),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
                        ),
                        child: Column(
                          children: [
                            TwoTradeSale(onAmountChanged: (val) => setState(() => _mySellOffer = val)),
                            const Divider(height: 32),
                            TwoTradeBuy(onAmountChanged: (val) => setState(() => _myBuyOffer = val)),
                            const SizedBox(height: 20),
                            _buildActionButton(
                              label: "Отправить предложение",
                              onTap: _sendProposal,
                              gradient: const LinearGradient(colors: [Color(0xFFF48FB1), Color(0xFFE91E8C)]),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Text("Предложения партнёра 🤝", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF880E4F))),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
                        ),
                        child: Column(
                          children: [
                            if (partnerWantsToSell == 0 && partnerWantToBuy == 0)
                              Text("Ожидание предложения...", style: TextStyle(color: Colors.grey[400], fontStyle: FontStyle.italic)),
                            if (partnerWantsToSell > 0)
                              _buildPartnerOfferItem(
                                label: "Хочет продать вам:",
                                amount: partnerWantsToSell,
                                buttonLabel: "Купить",
                                color: const Color(0xFFE91E8C),
                                onAccept: () => _confirmTrade(context, "buy", partnerWantsToSell),
                              ),
                            if (partnerWantsToSell > 0 && partnerWantToBuy > 0) const SizedBox(height: 16),
                            if (partnerWantToBuy > 0)
                              _buildPartnerOfferItem(
                                label: "Хочет купить у вас:",
                                amount: partnerWantToBuy,
                                buttonLabel: "Продать",
                                color: const Color(0xFF00BFA5),
                                onAccept: () => _confirmTrade(context, "sell", partnerWantToBuy),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, -5))],
              ),
              child: Column(
                children: [
                  Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(2))),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('chat_rooms').doc(_chatRoomId).collection('messages').orderBy('timestamp', descending: true).snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox();
                        final docs = snapshot.data!.docs;
                        return ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          reverse: true,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            var data = docs[index].data() as Map<String, dynamic>;
                            return _buildChatBubble(data, data['senderId'] == _currentUserId);
                          },
                        );
                      },
                    ),
                  ),
                  _buildChatInput(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmTrade(BuildContext context, String type, int amount) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(type == "buy" ? "Подтверждение покупки" : "Подтверждение продажи"),
        content: Text("Вы уверены, что хотите ${type == "buy" ? "купить" : "продать"} $amount Rickcoins у ${widget.nickname}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Отмена")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E8C), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                if (type == "buy") {
                  await _userProviderRef.acceptIndividualSell(widget.uid, amount);
                } else {
                  await _userProviderRef.acceptIndividualBuy(widget.uid, amount);
                }
                if (mounted) _showSuccessDialog(context, amount, type);
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Ошибка: $e"), backgroundColor: Colors.red));
              }
            },
            child: const Text("Подтвердить", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({required String label, required VoidCallback onTap, required Gradient gradient}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: const Color(0xFFE91E8C).withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))]),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _buildPartnerOfferItem({required String label, required int amount, required String buttonLabel, required Color color, required VoidCallback onAccept}) {
    return Row(
      children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12, fontWeight: FontWeight.w600)),
            Text("$amount Rc\$", style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
          ]),
        ),
        ElevatedButton(
          onPressed: onAccept,
          style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
          child: Text(buttonLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildChatBubble(Map<String, dynamic> data, bool isMe) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isMe ? const LinearGradient(colors: [Color(0xFFE91E8C), Color(0xFF880E4F)]) : null,
          color: isMe ? null : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.only(topLeft: const Radius.circular(20), topRight: const Radius.circular(20), bottomLeft: Radius.circular(isMe ? 20 : 5), bottomRight: Radius.circular(isMe ? 5 : 20)),
        ),
        child: Text(data['text'] ?? '', style: TextStyle(color: isMe ? Colors.white : const Color(0xFF2B2D42), fontWeight: FontWeight.w500, fontSize: 14)),
      ),
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: [
          Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 16), decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(25)), child: TextField(controller: _chatController, decoration: const InputDecoration(hintText: "Написать сообщение...", border: InputBorder.none, hintStyle: TextStyle(fontSize: 14))))),
          const SizedBox(width: 12),
          GestureDetector(onTap: _sendMessage, child: Container(padding: const EdgeInsets.all(12), decoration: const BoxDecoration(color: Color(0xFFE91E8C), shape: BoxShape.circle), child: const Icon(Icons.send_rounded, color: Colors.white, size: 20))),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, int amount, String type) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 70),
            const SizedBox(height: 16),
            const Text("Успешно!", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFF880E4F))),
            const SizedBox(height: 12),
            Text("Вы успешно ${type == "buy" ? "купили" : "продали"} $amount Rickcoins!", textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            _buildActionButton(
              label: "Отлично!",
              onTap: () {
                Navigator.of(dialogContext).pop();
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              },
              gradient: const LinearGradient(colors: [Color(0xFFE91E8C), Color(0xFF880E4F)]),
            ),
          ],
        ),
      ),
    );
  }
}
