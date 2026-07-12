// 雪宝医生 生活建议服务
// 作用：基于用户健康画像（血压/血糖/体质/舌象/用药/打卡）生成个性化的、具体可执行的每日生活建议。
// Demo 模式：纯内存态预填画像 + 规则生成，不依赖外部接口。

import 'package:flutter/material.dart';

/// 用户健康画像（Demo 用预填数据，内存态）
class HealthProfile {
  final int? sys; // 最新血压收缩压
  final int? dia; // 最新血压舒张压
  final int? hr; // 最新心率
  final double? glucose; // 最新血糖
  final String constitution; // 体质倾向，默认 '气虚'
  final String tongueDesc; // 舌象描述，默认 '淡红 · 薄白'
  final int medTaken; // 今日已用药次数
  final int medTotal; // 今日应用药次数
  final int checkInDays; // 本周打卡天数

  const HealthProfile({
    this.sys,
    this.dia,
    this.hr,
    this.glucose,
    this.constitution = '气虚',
    this.tongueDesc = '淡红 · 薄白',
    this.medTaken = 2,
    this.medTotal = 3,
    this.checkInDays = 5,
  });
}

/// 一组建议（按维度组织，如饮食/运动/作息等）
class AdviceGroup {
  final String title; // 维度标题
  final IconData icon; // 图标
  final Color color; // 主题色
  final List<String> items; // 具体建议条目列表

  const AdviceGroup({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });
}

/// 生活建议服务：基于健康画像生成五维个性化建议
class LifeAdviceService {
  /// 构建预填的 Demo 画像
  /// 血压 146/92 偏高、血糖 6.3 边缘、气虚体质、舌象淡红薄白、用药 2/3、打卡 5 天
  static HealthProfile buildProfile() {
    return const HealthProfile(
      sys: 146,
      dia: 92,
      hr: 78,
      glucose: 6.3,
      constitution: '气虚',
      tongueDesc: '淡红 · 薄白',
      medTaken: 2,
      medTotal: 3,
      checkInDays: 5,
    );
  }

  /// 基于画像生成五维建议列表
  /// 维度：饮食 / 运动 / 作息 / 情绪 / 复查提醒
  static List<AdviceGroup> generate(HealthProfile p) {
    return [
      _dietAdvice(p),
      _exerciseAdvice(p),
      _sleepAdvice(p),
      _emotionAdvice(p),
      _reviewAdvice(p),
    ];
  }

  // ---------- 五维建议生成 ----------

  /// 1. 饮食建议
  static AdviceGroup _dietAdvice(HealthProfile p) {
    final items = <String>[];
    final highBp = (p.sys != null && p.sys! >= 140) ||
        (p.dia != null && p.dia! >= 90);
    final edgeGlucose =
        p.glucose != null && p.glucose! >= 6.1 && p.glucose! < 7.0;

    if (highBp) {
      items.add('每日盐 <5g，避免腌制食品、酱油过量');
      items.add('早餐：杂粮粥+水煮蛋，晚餐少油腻');
    }
    if (edgeGlucose) {
      items.add('减少精制碳水，主食搭配杂粮');
      items.add('少喝含糖饮料，水果选低GI（苹果、梨）');
    }
    if (p.constitution == '气虚') {
      items.add('三餐规律，不漏早餐，适当补充山药、红枣');
    }
    items.add('每日饮水 1500-2000ml，分多次饮用');

    return const AdviceGroup(
      title: '饮食建议',
      icon: Icons.restaurant_outlined,
      color: Color(0xFFE08E00),
      items: [],
    ).copyWith(items: items);
  }

  /// 2. 运动建议
  static AdviceGroup _exerciseAdvice(HealthProfile p) {
    final items = <String>[];
    final highBp = (p.sys != null && p.sys! >= 140) ||
        (p.dia != null && p.dia! >= 90);

    if (highBp) {
      items.add('避免剧烈运动，以快走、太极为主');
      items.add('今日快走 30 分钟，分早晚两次完成');
    }
    if (p.constitution == '气虚') {
      items.add('从低强度开始（快走、八段锦），避免突然高强度消耗');
      items.add('八段锦 15 分钟，建议早晨');
    }
    items.add('饭后散步 15 分钟，帮助消化和血糖稳定');

    return const AdviceGroup(
      title: '运动建议',
      icon: Icons.directions_run_outlined,
      color: Color(0xFF22C55E),
      items: [],
    ).copyWith(items: items);
  }

  /// 3. 作息建议
  static AdviceGroup _sleepAdvice(HealthProfile p) {
    final items = <String>[];

    if (p.constitution == '气虚') {
      items.add('保证 7-8 小时睡眠，避免熬夜');
      items.add('23:00 前入睡，午休 20 分钟');
    }
    items.add('睡前 1 小时不刷手机，可做 5 分钟深呼吸');
    items.add('固定起床时间，稳定生物钟');

    return const AdviceGroup(
      title: '作息建议',
      icon: Icons.bedtime_outlined,
      color: Color(0xFF7C4DFF),
      items: [],
    ).copyWith(items: items);
  }

  /// 4. 情绪建议
  static AdviceGroup _emotionAdvice(HealthProfile p) {
    final items = <String>[];

    if (p.constitution == '气虚') {
      items.add('压力大时做 5 分钟深呼吸（4-7-8 呼吸法）');
      items.add('记录情绪日记，识别压力源');
    }
    items.add('每日与家人聊 10 分钟，保持社交连接');
    items.add('感到焦虑时尝试正念冥想 10 分钟');

    return const AdviceGroup(
      title: '情绪建议',
      icon: Icons.self_improvement_outlined,
      color: Color(0xFF2E7CF6),
      items: [],
    ).copyWith(items: items);
  }

  /// 5. 复查提醒
  static AdviceGroup _reviewAdvice(HealthProfile p) {
    final items = <String>[];
    final highBp = (p.sys != null && p.sys! >= 140) ||
        (p.dia != null && p.dia! >= 90);
    final edgeGlucose =
        p.glucose != null && p.glucose! >= 6.1 && p.glucose! < 7.0;

    if (highBp) {
      items.add('连续 7 天早晚测血压并记录，本周日复查');
      items.add('复查时带上近期记录，方便医生评估');
    }
    if (edgeGlucose) {
      items.add('1 个月后复查空腹血糖 + 糖化血红蛋白');
      items.add('复查前 3 天保持正常饮食，不要刻意节食');
    }
    items.add('下次体检建议加查：血脂全套、肝肾功能');

    return const AdviceGroup(
      title: '复查提醒',
      icon: Icons.medical_services_outlined,
      color: Color(0xFFE5484D),
      items: [],
    ).copyWith(items: items);
  }
}

/// AdviceGroup 的拷贝扩展（便于在生成时复用模板）
extension AdviceGroupCopyWith on AdviceGroup {
  AdviceGroup copyWith({
    String? title,
    IconData? icon,
    Color? color,
    List<String>? items,
  }) {
    return AdviceGroup(
      title: title ?? this.title,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      items: items ?? this.items,
    );
  }
}
