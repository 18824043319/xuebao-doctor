// 个人中心页（Tab 形态，全屏滚动）
// 顶部大头像 + 昵称 + 角色；健康摘要；本周健康简报；功能入口；设置；退出
// 头像功能：点击大头像可切换（相册/拍照/预设 Demo 头像）

import 'package:flutter/material.dart';
import 'app_bus.dart';
import 'weekly_report_screen.dart';
import 'feature_cell.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 预设 Demo 头像（渐变色 + 首字）
  final _avatarPresets = <_AvatarPreset>[
    _AvatarPreset('我', [Color(0xFF7C4DFF), Color(0xFF5B35E0)], Icons.person),
    _AvatarPreset('雪', [Color(0xFF2E7CF6), Color(0xFF4A90FF)], Icons.ac_unit),
    _AvatarPreset('健', [Color(0xFF22C55E), Color(0xFF1A7E3D)], Icons.favorite),
    _AvatarPreset('康', [Color(0xFFE08E00), Color(0xFFB26A00)], Icons.spa),
    _AvatarPreset('福', [
      Color(0xFFE5484D),
      Color(0xFFB83227),
    ], Icons.celebration),
  ];
  int _avatarIndex = 0;
  final String _nickname = '张小健';
  final String _id = 'XB20260712001';

  @override
  Widget build(BuildContext context) {
    final admin = AppBus.instance.role.isAdmin;
    final avatar = _avatarPresets[_avatarIndex];
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          // 顶部头像区（渐变背景）
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: const Color(0xFF2E7CF6),
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _toast('设置（Demo 预留）'),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF2E7CF6), Color(0xFF7C4DFF)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      // 大头像
                      GestureDetector(
                        onTap: _showAvatarPicker,
                        child: Stack(
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: avatar.colors,
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                avatar.icon,
                                color: Colors.white,
                                size: 44,
                              ),
                            ),
                            // 换头像小标
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFF2E7CF6),
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 14,
                                  color: Color(0xFF2E7CF6),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // 昵称
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _nickname,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: admin
                                  ? Colors.white.withValues(alpha: 0.25)
                                  : Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.4),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              admin ? '管理员' : '普通成员',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '雪宝ID：$_id',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 健康摘要卡
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.favorite,
                          size: 16,
                          color: Color(0xFFE5484D),
                        ),
                        SizedBox(width: 6),
                        Text(
                          '我的健康摘要',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _stat('血压', '128/82', 'mmHg', const Color(0xFF22C55E)),
                        _stat('心率', '76', '次/分', const Color(0xFF22C55E)),
                        _stat('血糖', '5.4', 'mmol/L', const Color(0xFF22C55E)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _stat('步数', '6,820', '步', const Color(0xFF2E7CF6)),
                        _stat('睡眠', '7h20m', '', const Color(0xFF7C4DFF)),
                        _stat('用药', '2/3', '次', const Color(0xFFE08E00)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F8EE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 14,
                            color: Color(0xFF22C55E),
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '近期体征平稳，坚持每日记录 ✅',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF1A7E3D),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 本周健康简报
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.insights,
                          size: 16,
                          color: Color(0xFF2E7CF6),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          '本周健康简报',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WeeklyReportScreen(),
                            ),
                          ),
                          child: const Text(
                            '生成周报',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF2E7CF6),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // 血压趋势小折线
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text(
                                      '血压趋势',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF6B7685),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF0F0),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text(
                                        '↗ +6/+4',
                                        style: TextStyle(
                                          fontSize: 9,
                                          color: Color(0xFFE5484D),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  '142/90 mmHg',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFE5484D),
                                  ),
                                ),
                                const Text(
                                  '较上周上升，建议关注',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Color(0xFF9AA5B5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          // 小折线图（纯字符示意，用 CustomPaint 更佳，这里用简化版）
                          SizedBox(
                            width: 80,
                            height: 44,
                            child: CustomPaint(painter: _MiniTrendPainter()),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    // 一行汇总
                    Row(
                      children: [
                        _summaryChip('⚠ 预警', '1 次', const Color(0xFFE5484D)),
                        _summaryChip('💊 用药', '2/3', const Color(0xFFE08E00)),
                        _summaryChip('👣 步数', '6,820', const Color(0xFF2E7CF6)),
                        _summaryChip('😴 睡眠', '7h20m', const Color(0xFF7C4DFF)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 演示模式（比赛现场一键触发全流程）
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            sliver: SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE5484D), Color(0xFFE08E00)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.play_circle_filled,
                          color: Colors.white,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          '演示模式',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '一键触发：报告整理→体质自评→健康预警→家庭周报，自动推送家族群。比赛现场不用手忙脚乱。',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _runDemo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFE5484D),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.auto_awesome, size: 16),
                        label: const Text(
                          '一键演示',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 账号与权限分区
          SliverToBoxAdapter(
            child: FeatureGroup(
              title: '账号',
              children: [
                FeatureCell(
                  icon: Icons.admin_panel_settings_outlined,
                  iconColor: const Color(0xFF8A5A00),
                  title: '管理员模式',
                  subtitle: admin ? '已开启' : '未开启',
                  onTap: () {
                    AppBus.instance.switchRole(
                      admin ? UserRole.member : UserRole.admin,
                    );
                    setState(() {});
                    _toast('已切换为${AppBus.instance.role.label}');
                  },
                ),
                FeatureCell(
                  icon: Icons.family_restroom,
                  iconColor: const Color(0xFF22C55E),
                  title: '我的家族',
                  subtitle: '相亲相爱一家人 · 5人',
                  onTap: () => _toast('已切换到家族群 Tab'),
                ),
              ],
            ),
          ),

          // 设置分区
          SliverToBoxAdapter(
            child: FeatureGroup(
              title: '设置',
              children: [
                FeatureCell(
                  icon: Icons.shield_outlined,
                  iconColor: const Color(0xFF6B7685),
                  title: '隐私协议',
                  onTap: () => _toast('隐私协议（Demo 预留）'),
                ),
                FeatureCell(
                  icon: Icons.description_outlined,
                  iconColor: const Color(0xFF6B7685),
                  title: '用户协议',
                  onTap: () => _toast('用户协议（Demo 预留）'),
                ),
                FeatureCell(
                  icon: Icons.help_outline,
                  iconColor: const Color(0xFF6B7685),
                  title: '帮助与反馈',
                  onTap: () => _toast('帮助与反馈（Demo 预留）'),
                ),
                FeatureCell(
                  icon: Icons.info_outline,
                  iconColor: const Color(0xFF6B7685),
                  title: '关于雪宝医生',
                  subtitle: 'v1.0.0',
                  onTap: () => _toast('雪宝医生 v1.0.0 · 每日调养'),
                ),
              ],
            ),
          ),

          // 退出登录
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 30),
            sliver: SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: const Icon(Icons.logout, color: Color(0xFFE5484D)),
                  title: const Text(
                    '退出登录',
                    style: TextStyle(fontSize: 14, color: Color(0xFFE5484D)),
                  ),
                  onTap: () => _showLogout(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, String unit, Color c) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF6B7685)),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c,
              ),
            ),
            if (unit.isNotEmpty)
              Text(
                unit,
                style: const TextStyle(fontSize: 9, color: Color(0xFF9AA5B5)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summaryChip(String label, String value, Color c) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: c.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: Color(0xFF6B7685)),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '更换头像',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                '选择预设头像，或从相册/拍照上传（正式版支持）',
                style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 88,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _avatarPresets.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, i) {
                    final a = _avatarPresets[i];
                    final sel = i == _avatarIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _avatarIndex = i);
                        Navigator.pop(context);
                        _toast('头像已更换');
                      },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: a.colors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          border: Border.all(
                            color: sel
                                ? const Color(0xFF2E7CF6)
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: Icon(a.icon, color: Colors.white, size: 32),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _toast('相册上传（Demo 预留）');
                      },
                      icon: const Icon(Icons.photo_outlined, size: 16),
                      label: const Text('从相册', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _toast('拍照上传（Demo 预留）');
                      },
                      icon: const Icon(Icons.camera_alt_outlined, size: 16),
                      label: const Text('拍照', style: TextStyle(fontSize: 12)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          '退出登录',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          '确定退出当前账号吗？退出后云端数据仍会保留。',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              _toast('已退出登录（Demo）');
            },
            child: const Text('退出', style: TextStyle(color: Color(0xFFE5484D))),
          ),
        ],
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ============ 演示模式：一键触发全流程 ============
  void _runDemo() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.play_circle_filled, color: Color(0xFFE5484D), size: 20),
            SizedBox(width: 8),
            Text(
              '演示模式',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: const Text(
          '将自动依次触发：\n'
          '1. 体检报告整理 → 转发家族群\n'
          '2. 中医体质自评结果 → 转发家族群\n'
          '3. 健康预警（血压异常）→ 推送家族群\n'
          '4. 家庭健康周报 → 转发家族群\n\n'
          '触发后请到「家族群」Tab 查看推送效果。',
          style: TextStyle(fontSize: 13, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE5484D),
              foregroundColor: Colors.white,
            ),
            child: const Text('开始演示'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!mounted) return;

    // 进度弹窗
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DemoProgressDialog(),
    );

    // 步骤 1：体检报告整理 → 转发家族群
    await Future.delayed(const Duration(milliseconds: 800));
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.aiReport,
        '体检报告整理',
        '体检报告已整理完成。共识别 12 项指标，其中 3 项需关注：血压 146/92（偏高）、空腹血糖 6.3（边缘升高）、低密度脂蛋白 3.8（边缘）。',
        '建议：低盐低脂饮食、每日血压记录、1 个月后复查血糖和血脂。',
        const Color(0xFF2E7CF6),
      ),
    );

    // 步骤 2：中医体质自评 → 转发家族群
    await Future.delayed(const Duration(milliseconds: 800));
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.constitution,
        '中医体质自评结果',
        '当前关注方向：气虚、阳虚。已选 3 项状态，建议结合调理方案持续观察。',
        '调理建议：优先保证睡眠和三餐规律，运动从快走、八段锦等低强度开始；注意腹部和下肢保暖，少喝冰饮。',
        const Color(0xFF7C4DFF),
      ),
    );

    // 步骤 3：健康预警 → 推送家族群
    await Future.delayed(const Duration(milliseconds: 800));
    AppBus.instance.pushHealthAlert(
      SharedMsg(
        SharedMsgType.healthAlert,
        '家人健康预警',
        '记录到异常体征：血压 150/95 mmHg，心率 88 次/分，血糖 6.5 mmol/L。',
        '请家人关注并提醒复查；若伴有急症请立即拨打 120。',
        const Color(0xFFE5484D),
      ),
    );

    // 步骤 4：家庭健康周报 → 转发家族群
    await Future.delayed(const Duration(milliseconds: 800));
    AppBus.instance.shareToFamily(
      SharedMsg(
        SharedMsgType.weeklyReport,
        '家庭健康周报',
        '本周共记录 18 条健康数据，发现 2 个需关注趋势：爸爸血压偏高、爷爷空腹血糖偏高；全家打卡完成率 86%。',
        '建议周日复查血压/血糖；晚餐继续低盐低糖；复查结果同步家族群。',
        const Color(0xFF168A5B),
      ),
    );

    // 完成
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.of(context).pop(); // 关闭进度弹窗
    _toast('演示数据已生成，请到家族群查看 4 张系统卡片');
  }
}

/// 演示模式进度弹窗
class _DemoProgressDialog extends StatefulWidget {
  const _DemoProgressDialog();

  @override
  State<_DemoProgressDialog> createState() => _DemoProgressDialogState();
}

class _DemoProgressDialogState extends State<_DemoProgressDialog> {
  int _step = 0;
  final _steps = [
    '正在整理体检报告…',
    '正在生成中医体质自评…',
    '正在推送健康预警…',
    '正在生成家庭健康周报…',
    '演示数据生成完成！',
  ];

  @override
  void initState() {
    super.initState();
    _advance();
  }

  void _advance() async {
    for (var i = 0; i < _steps.length; i++) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) setState(() => _step = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: Color(0xFF2E7CF6),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _steps[_step],
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            '步骤 ${_step + 1} / ${_steps.length}',
            style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)),
          ),
        ],
      ),
    );
  }
}

class _AvatarPreset {
  final String label;
  final List<Color> colors;
  final IconData icon;
  const _AvatarPreset(this.label, this.colors, this.icon);
}

/// 本周简报里的小折线趋势图（上升曲线 + 点）
class _MiniTrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    // 模拟 5 个点呈上升趋势
    final points = [
      Offset(w * 0.05, h * 0.85),
      Offset(w * 0.28, h * 0.65),
      Offset(w * 0.5, h * 0.55),
      Offset(w * 0.72, h * 0.35),
      Offset(w * 0.95, h * 0.15),
    ];
    // 渐变填充区
    final path = Path()..moveTo(points.first.dx, h);
    for (final p in points) {
      path.lineTo(p.dx, p.dy);
    }
    path.lineTo(points.last.dx, h);
    path.close();
    final fillPaint = Paint()
      ..color = const Color(0xFFE5484D).withValues(alpha: 0.12);
    canvas.drawPath(path, fillPaint);
    // 折线
    final linePaint = Paint()
      ..color = const Color(0xFFE5484D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      linePath.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(linePath, linePaint);
    // 末点高亮
    final dotPaint = Paint()..color = const Color(0xFFE5484D);
    canvas.drawCircle(points.last, 3, dotPaint);
    final dotInner = Paint()..color = Colors.white;
    canvas.drawCircle(points.last, 1.2, dotInner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
