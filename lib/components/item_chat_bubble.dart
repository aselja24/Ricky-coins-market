import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ricki_coins_market_asel/app_navigation.dart';

class MarketChatBubble extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String uid;

  const MarketChatBubble({
    Key? key,
    required this.userData,
    required this.uid,
  }) : super(key: key);

  Widget _buildAvatar(String? avatarUrl) {
    final bool hasAvatar = avatarUrl != null &&
        avatarUrl.isNotEmpty &&
        Uri.tryParse(avatarUrl)?.hasAbsolutePath == true;

    if (!hasAvatar) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: const Color(0xFFFCE4EC),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFF8BBD9), width: 2),
        ),
        child: const Icon(Icons.person_rounded, size: 35, color: Color(0xFFE91E8C)),
      );
    }

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: CircleAvatar(
        radius: 32,
        backgroundColor: Colors.white,
        child: ClipOval(
          child: Image.network(
            avatarUrl,
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(child: CircularProgressIndicator(strokeWidth: 2));
            },
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.person_rounded, size: 35, color: Color(0xFFE91E8C));
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";

    bool showAlarm = (userData['targetPartnerId'] == currentUserId) &&
        ((userData['individualSell'] ?? 0) > 0);

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppNavigation.twoPersonTrade,
          arguments: {
            'nickname': userData['nickname'] ?? 'User',
            'uid': uid,
          },
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
            if (showAlarm)
              BoxShadow(
                color: const Color(0xFFF15BB5).withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 2,
              ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAvatar(userData['avatar']),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userData['nickname'] ?? 'User',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF880E4F),
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            userData['message'] ?? 'No status',
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _buildModernBadge(
                              icon: Icons.monetization_on_rounded,
                              label: "${userData['coins'] ?? 0}",
                              color: const Color(0xFFE91E8C),
                            ),
                            const SizedBox(width: 8),
                            _buildModernBadge(
                              icon: Icons.shopping_bag_rounded,
                              label: "S: ${userData['sales'] ?? 0}",
                              color: const Color(0xFF6200EA),
                            ),
                            const SizedBox(width: 8),
                            _buildModernBadge(
                              icon: Icons.shopping_cart_rounded,
                              label: "B: ${userData['buying'] ?? 0}",
                              color: const Color(0xFF00BFA5),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (showAlarm)
              Positioned(
                top: 15,
                right: 15,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF15BB5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildModernBadge({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
