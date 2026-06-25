import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../providers/local_user_provider.dart';

class TopBarWidget extends StatelessWidget {
  final bool showLogoutButton;
  const TopBarWidget({super.key, this.showLogoutButton = false});

  /// Строит аватар с fallback на картинку-заглушку
  Widget _buildAvatar(User? currentUser, String? avatarUrl) {
    final bool hasAvatar =
        currentUser != null &&
        avatarUrl != null &&
        avatarUrl.isNotEmpty &&
        Uri.tryParse(avatarUrl)?.hasAbsolutePath == true;

    if (!hasAvatar) {
      return CircleAvatar(
        radius: 28,
        backgroundColor: Colors.grey[200],
        backgroundImage:
            const AssetImage('assets/images/who_is_photo.png'),
      );
    }

    return CircleAvatar(
      radius: 28,
      backgroundColor: Colors.grey[200],
      child: ClipOval(
        child: Image.network(
          avatarUrl!,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          // Показываем заглушку пока грузится
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return const CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFFF48FB1),
            );
          },
          // Если URL битый — показываем иконку
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              'assets/images/who_is_photo.png',
              width: 56,
              height: 56,
              fit: BoxFit.cover,
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = FirebaseAuth.instance;
    final currentUser = auth.currentUser;
    final userProvider = context.watch<UserProvider>();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE4EC),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF48FB1).withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () {
              if (currentUser == null) {
                Navigator.pushNamed(context, '/login');
              }
            },
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFF48FB1), width: 2),
              ),
              child: _buildAvatar(currentUser, userProvider.userData?.avatar),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  (currentUser == null) ? "Click avatar to login" : "Welcome back,",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  userProvider.userData?.nickname ?? "Guest",
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: Color(0xFF2B2D42),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (currentUser != null)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF48FB1).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.monetization_on, size: 14, color: Color(0xFFE91E8C)),
                        const SizedBox(width: 4),
                        Text(
                          "${userProvider.userData?.coins ?? 0} Rc\$",
                          style: const TextStyle(
                            color: Color(0xFFE91E8C),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (currentUser != null && showLogoutButton)
            Container(
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                onPressed: () async {
                  await auth.signOut();
                },
              ),
            ),
        ],
      ),
    );
  }
}