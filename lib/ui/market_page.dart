import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ricki_coins_market_asel/components/top_bar_widget.dart';
import '../components/item_chat_bubble.dart';
import '../components/message_create_card_widget.dart';
import '../components/rick_coins_sale_buys_card_widget.dart';

class MarketPage extends StatefulWidget {
  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  bool isSaleBuyCardShow = false;
  bool isMessageCardShow = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      body: Stack(
        children: [
          // Декоративный элемент на фоне
          Positioned(
            top: -50,
            right: -50,
            child: CircleAvatar(
              radius: 100,
              backgroundColor: const Color(0xFFF48FB1).withOpacity(0.1),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 10),
                const TopBarWidget(showLogoutButton: false),

                // Секция заголовка
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Marketplace",
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF880E4F),
                              letterSpacing: -0.5,
                            ),
                          ),
                          Text(
                            "Trade and connect with others",
                            style: TextStyle(
                              fontSize: 14,
                              color: const Color(0xFF880E4F).withOpacity(0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                            )
                          ],
                        ),
                        child: const Icon(Icons.storefront_rounded, color: Color(0xFFE91E8C)),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Современный переключатель
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE4EC),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        _buildTabButton(
                          title: "Trade",
                          isActive: isSaleBuyCardShow,
                          onTap: () {
                            setState(() {
                              isSaleBuyCardShow = !isSaleBuyCardShow;
                              if (isSaleBuyCardShow) isMessageCardShow = false;
                            });
                          },
                        ),
                        _buildTabButton(
                          title: "Status",
                          isActive: isMessageCardShow,
                          onTap: () {
                            setState(() {
                              isMessageCardShow = !isMessageCardShow;
                              if (isMessageCardShow) isSaleBuyCardShow = false;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Панели ввода
                AnimatedSize(
                  duration: const Duration(milliseconds: 300),
                  child: Column(
                    children: [
                      if (isSaleBuyCardShow)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: RickkoinSaleBayWidget(),
                        ),
                      if (isMessageCardShow)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: MessageCreateCardWidget(),
                        ),
                    ],
                  ),
                ),

                // Лента предложений
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('user_persons').snapshots(),
                    builder: (context, snapshots) {
                      if (!snapshots.hasData) {
                        return const Center(child: CircularProgressIndicator(color: Color(0xFFE91E8C)));
                      }

                      final String currentUid = FirebaseAuth.instance.currentUser?.uid ?? "";
                      final otherUsers = snapshots.data!.docs.where((doc) => doc.id != currentUid).toList();

                      if (otherUsers.isEmpty) {
                        return _buildEmptyState();
                      }

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 100, top: 10),
                        itemCount: otherUsers.length,
                        itemBuilder: (context, index) {
                          var userData = otherUsers[index].data() as Map<String, dynamic>;
                          return MarketChatBubble(userData: userData, uid: otherUsers[index].id);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({required String title, required bool isActive, required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isActive
                ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
                : [],
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isActive ? const Color(0xFFE91E8C) : const Color(0xFF880E4F).withOpacity(0.5),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_awesome_motion_rounded, size: 80, color: const Color(0xFFF48FB1).withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text(
            "No active offers yet",
            style: TextStyle(color: Color(0xFF880E4F), fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const Text(
            "Be the first one to post a trade!",
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
