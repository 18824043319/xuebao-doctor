// 雪宝医生 今日生活建议详情页
// 作用：基于用户健康画像，调用 LifeAdviceService 生成五维个性化建议（饮食/运动/作息/情绪/复查），
// 并支持一键转发到家族群。属于每日调养流程的健康干预落地页。

import 'package:flutter/material.dart';

import 'app_bus.dart';
import 'life_advice_service.dart';

class LifeAdviceScreen extends StatelessWidget {
  const LifeAdviceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 构建画像并生成五维建议
    final profile = LifeAdviceService.buildProfile();
    final groups = LifeAdviceService.generate(profile);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          '今日生活建议',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _profileCard(profile),
          const SizedBox(height: 12),
          ...groups.map(_adviceCard),
          const SizedBox(height: 16),
          _forwardButton(context, groups),
          const SizedBox(height: 12),
          _disclaimer(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ---------- 顶部健康画像摘要卡 ----------
  Widget _profileCard(HealthProfile p) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF2E7CF6), Color(0xFF7C4DFF)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '基于你的健康数据',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _metric('血压', '${p.sys}/${p.dia}')),
              Expanded(child: _metric('血糖', '${p.glucose}')),
              Expanded(child: _metric('体质', p.constitution)),
              Expanded(child: _metric('用药', '${p.medTaken}/${p.medTotal}')),
            ],
          ),
        ],
      ),
    );
  }

  // 单个指标：上方小字标签，下方大字数值
  Widget _metric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ---------- 五维建议卡片 ----------
  Widget _adviceCard(AdviceGroup g) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 头部行：左侧圆角色块图标 + 右侧标题
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: g.color.withAlpha(26), // 0.1 透明度背景
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(g.icon, size: 16, color: g.color),
              ),
              const SizedBox(width: 8),
              Text(
                g.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2733),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // 建议列表
          ...g.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: g.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: Color(0xFF1F2733),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 转发到家族群按钮 ----------
  Widget _forwardButton(BuildContext context, List<AdviceGroup> groups) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _shareToFamily(context, groups),
        icon: const Icon(Icons.share, size: 16),
        label: const Text('转发到家族群'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF2E7CF6),
          side: const BorderSide(color: Color(0xFF2E7CF6)),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  void _shareToFamily(BuildContext context, List<AdviceGroup> groups) {
    // 汇总五维建议各取第一条
    final body = groups
        .where((g) => g.items.isNotEmpty)
        .map((g) => '${g.title}：${g.items.first}')
        .join('；');
    const tip = '本建议基于个人健康数据生成，仅用于日常调养参考，不能替代医生诊断。';

    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.systemInfo,
        '今日生活建议',
        body,
        tip,
        const Color(0xFF2E7CF6),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('已转发到家族群'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }

  // ---------- 医疗免责声明 ----------
  Widget _disclaimer() {
    return const Text(
      '本建议基于个人健康数据生成，仅用于日常调养参考，不能替代医生诊断。如有不适或指标持续异常，请及时就医。',
      style: TextStyle(fontSize: 11, height: 1.5, color: Color(0xFF9AA5B5)),
    );
  }
}
