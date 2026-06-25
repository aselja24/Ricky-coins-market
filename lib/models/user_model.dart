import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String nickname;
  String email;
  String avatar;
  int coins;
  int buying;
  int sales;
  String message;
  int individualBuy;
  int individualSell;
  String targetPartnerId;
  List<String> achievements;
  DateTime? lastBonusClaim;

  UserModel({
    required this.nickname,
    required this.email,
    this.avatar = "",
    this.coins = 0,
    this.buying = 0,
    this.sales = 0,
    this.message = "Good day",
    this.individualBuy = 0,
    this.individualSell = 0,
    this.targetPartnerId = "",
    this.achievements = const [],
    this.lastBonusClaim,
  });

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      nickname: data['nickname'] ?? '',
      email: data['email'] ?? '',
      avatar: data['avatar'] ?? '',
      coins: (data['coins'] as num?)?.toInt() ?? 0,
      buying: (data['buying'] as num?)?.toInt() ?? 0,
      sales: (data['sales'] as num?)?.toInt() ?? 0,
      message: data['message'] ?? '',
      individualBuy: (data['individualBuy'] as num?)?.toInt() ?? 0,
      individualSell: (data['individualSell'] as num?)?.toInt() ?? 0,
      targetPartnerId: data['targetPartnerId'] ?? '',
      achievements: List<String>.from(data['achievements'] ?? []),
      lastBonusClaim: data['lastBonusClaim'] != null
          ? (data['lastBonusClaim'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() => {
    "nickname": nickname,
    "email": email,
    "avatar": avatar,
    "coins": coins,
    "buying": buying,
    "sales": sales,
    "message": message,
    "individualBuy": individualBuy,
    "individualSell": individualSell,
    "targetPartnerId": targetPartnerId,
    "achievements": achievements,
    "lastBonusClaim": lastBonusClaim != null ? Timestamp.fromDate(lastBonusClaim!) : null,
  };
}
