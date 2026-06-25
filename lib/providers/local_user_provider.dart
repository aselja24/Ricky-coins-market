import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ricki_coins_market_asel/models/user_model.dart';
import 'dart:async';
import 'dart:math';

class UserProvider with ChangeNotifier {
  UserModel? _userData;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<DocumentSnapshot>? _userSubscription;

  UserModel? get userData => _userData;

  UserProvider() {
    _listenToUser();
  }

  void _listenToUser() {
    _auth.authStateChanges().listen((User? user) {
      _userSubscription?.cancel();
      if (user != null) {
        _userSubscription = _db
            .collection('user_persons')
            .doc(user.uid)
            .snapshots()
            .listen((snapshot) {
          if (snapshot.exists) {
            _userData = UserModel.fromMap(snapshot.data() as Map<String, dynamic>);
            notifyListeners();
          }
        });
      } else {
        _userData = null;
        notifyListeners();
      }
    });
  }

  // --- DAILY BONUS ---
  Future<int> claimDailyBonus() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || _userData == null) return 0;

    final now = DateTime.now();
    final lastClaim = _userData!.lastBonusClaim;

    // Проверка 24 часов
    if (lastClaim != null && now.difference(lastClaim).inHours < 24) {
      throw Exception("Portal is still recharging! Try again later.");
    }

    final int bonus = Random().nextInt(5) + 1; // 1-5 Rc$

    await _db.collection('user_persons').doc(uid).update({
      'coins': FieldValue.increment(bonus),
      'lastBonusClaim': Timestamp.fromDate(now),
    });

    return bonus;
  }

  // --- ACHIEVEMENTS ---
  Future<void> addAchievement(String achievementId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || _userData == null) return;

    if (_userData!.achievements.contains(achievementId)) return;

    await _db.collection('user_persons').doc(uid).update({
      'achievements': FieldValue.arrayUnion([achievementId]),
    });
  }

  // Пополнение баланса
  Future<void> giveRickCoins(String ownerId, int amount) async {
    final ownerRef = _db.collection('user_persons').doc(ownerId);
    await _db.runTransaction((transaction) async {
      DocumentSnapshot ownerSnapshot = await transaction.get(ownerRef);
      if (!ownerSnapshot.exists) throw Exception("User not found!");
      
      int currentCoins = (ownerSnapshot.data() as Map<String, dynamic>)['coins']?.toInt() ?? 0;
      transaction.update(ownerRef, {'coins': currentCoins + amount});
    });

    // Проверка достижения "Миллионер" (например, больше 1000)
    if (_userData != null && _userData!.coins + amount >= 1000) {
      addAchievement("millionaire");
    }
  }

  // Сделка: Я ПОКУПАЮ
  Future<void> acceptIndividualSell(String partnerUid, int amount) async {
    final currentUid = _auth.currentUser?.uid;
    if (currentUid == null) return;

    final currentUserRef = _db.collection('user_persons').doc(currentUid);
    final partnerRef = _db.collection('user_persons').doc(partnerUid);

    await _db.runTransaction((transaction) async {
      DocumentSnapshot currentSnap = await transaction.get(currentUserRef);
      if (currentUid == partnerUid) {
        int myCoins = (currentSnap.data() as Map<String, dynamic>)['coins']?.toInt() ?? 0;
        transaction.update(currentUserRef, {'coins': myCoins + amount, 'individualSell': 0});
        return;
      }

      DocumentSnapshot partnerSnap = await transaction.get(partnerRef);
      int myCoins = (currentSnap.data() as Map<String, dynamic>)['coins']?.toInt() ?? 0;
      int partnerCoins = (partnerSnap.data() as Map<String, dynamic>)['coins']?.toInt() ?? 0;

      if (partnerCoins >= amount) {
        transaction.update(currentUserRef, {'coins': myCoins + amount});
        transaction.update(partnerRef, {'coins': partnerCoins - amount, 'individualSell': 0});
      } else {
        throw Exception("У продавца недостаточно коинов!");
      }
    });

    addAchievement("first_trade");
  }

  // Сделка: Я ПРОДАЮ
  Future<void> acceptIndividualBuy(String partnerUid, int amount) async {
    final currentUid = _auth.currentUser?.uid;
    if (currentUid == null) return;

    final currentUserRef = _db.collection('user_persons').doc(currentUid);
    final partnerRef = _db.collection('user_persons').doc(partnerUid);

    await _db.runTransaction((transaction) async {
      DocumentSnapshot currentSnap = await transaction.get(currentUserRef);
      if (currentUid == partnerUid) {
        transaction.update(currentUserRef, {'individualBuy': 0});
        return;
      }

      DocumentSnapshot partnerSnap = await transaction.get(partnerRef);
      int myCoins = (currentSnap.data() as Map<String, dynamic>)['coins']?.toInt() ?? 0;
      int partnerCoins = (partnerSnap.data() as Map<String, dynamic>)['coins']?.toInt() ?? 0;

      if (myCoins >= amount) {
        transaction.update(currentUserRef, {'coins': myCoins - amount});
        transaction.update(partnerRef, {'coins': partnerCoins + amount, 'individualBuy': 0});
      } else {
        throw Exception("У вас недостаточно коинов!");
      }
    });

    addAchievement("first_trade");
  }

  Future<void> updateMarketMessage(String newMessage) async {
    await _db.collection('user_persons').doc(_auth.currentUser!.uid).update({'message': newMessage});
  }
  Future<void> updateBuyIntent(int toBuy) async {
    await _db.collection('user_persons').doc(_auth.currentUser!.uid).update({'buying': toBuy});
  }
  Future<void> updateSaleIntent(int toSell) async {
    await _db.collection('user_persons').doc(_auth.currentUser!.uid).update({'sales': toSell});
  }
  Future<void> updateIndividualOffer(int buyAmount, int sellAmount, String partnerUid) async {
    await _db.collection('user_persons').doc(_auth.currentUser!.uid).update({
      'individualBuy': buyAmount,
      'individualSell': sellAmount,
      'targetPartnerId': partnerUid,
    });
  }
}
