// 全局状态总线（Demo 用轻量单例）
// 作用：跨 Tab/跨页传递「AI 解读转发」「健康预警推送」「未读计数」
// 正式版替换为后端 WS 推送 + 本地状态库（如 Riverpod/Bloc）

import 'package:flutter/material.dart';

/// 转发到家族群的消息类型
enum SharedMsgType {
  aiReport,
  healthAlert,
  weeklyReport,
  systemInfo,
  constitution,
  doctorAdvice, // 医生诊疗建议
}

/// 用户角色
enum UserRole { admin, member }

extension UserRoleX on UserRole {
  bool get isAdmin => this == UserRole.admin;
  String get label => this == UserRole.admin ? '管理员' : '普通成员';
}

/// App 身份：患者 / 医生
enum AppIdentity { patient, doctor }

extension AppIdentityX on AppIdentity {
  bool get isDoctor => this == AppIdentity.doctor;
  String get label => this == AppIdentity.doctor ? '医生端' : '患者端';
}

/// 一条跨模块共享的消息（卡片）
class SharedMsg {
  final SharedMsgType type;
  final String title; // 卡片标题
  final String summary; // 摘要
  final String detail; // 详情（可空）
  final Color color; // 卡片主色
  final DateTime time;
  SharedMsg(this.type, this.title, this.summary, this.detail, this.color)
    : time = DateTime.now();
}

/// 全局总线
class AppBus extends ChangeNotifier {
  AppBus._();
  static final AppBus instance = AppBus._();

  /// 待投递到家族群的消息队列（家族群页打开时消费）
  final List<SharedMsg> _pendingFamily = [];
  List<SharedMsg> get pendingFamily => List.unmodifiable(_pendingFamily);

  /// 家族群未读数
  int familyUnread = 3; // 初始 3 条（演示用）

  /// 健康档案未读（预警）
  int healthUnread = 0;

  /// 当前用户角色（演示用，可切换）
  UserRole role = UserRole.admin;

  /// 切换角色
  void switchRole(UserRole r) {
    role = r;
    notifyListeners();
  }

  /// AI 助手页发起：转发到家族群
  void shareToFamily(SharedMsg m) {
    _pendingFamily.add(m);
    familyUnread += 1;
    notifyListeners();
  }

  /// 健康档案页发起：异常预警推送家族群 + 健康未读+1
  void pushHealthAlert(SharedMsg m) {
    _pendingFamily.add(m);
    familyUnread += 1;
    healthUnread += 1;
    notifyListeners();
  }

  /// 家族群页消费：清空待投递队列（已在 UI 渲染）
  void consumeFamilyPending() {
    _pendingFamily.clear();
    notifyListeners();
  }

  /// 标记家族群已读
  void markFamilyRead() {
    familyUnread = 0;
    notifyListeners();
  }

  /// 标记健康档案已读
  void markHealthRead() {
    healthUnread = 0;
    notifyListeners();
  }
}
