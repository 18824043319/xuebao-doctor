// 成员管理页（对应需求三.1：管理员/普通成员分级权限）
// 管理员：邀请成员、移除成员、编辑公告、审核入群申请
// 普通成员：只读查看，操作时弹窗拦截"权限不足"
// 权限拦截样式：点击弹窗拦截（用户选择）

import 'package:flutter/material.dart';
import 'app_bus.dart';

class _MemberInfo {
  final String name;
  final String avatar;
  final Color color;
  final String role; // 管理员 / 普通成员
  final String joinTime;
  final String? phone;
  final int healthRecords; // 健康记录数
  bool pending; // 是否待审核
  _MemberInfo({
    required this.name,
    required this.avatar,
    required this.color,
    required this.role,
    required this.joinTime,
    this.phone,
    required this.healthRecords,
    this.pending = false,
  });
}

class MemberManageScreen extends StatefulWidget {
  const MemberManageScreen({super.key});

  @override
  State<MemberManageScreen> createState() => _MemberManageScreenState();
}

class _MemberManageScreenState extends State<MemberManageScreen> {
  final _members = <_MemberInfo>[
    _MemberInfo(
      name: '爸爸',
      avatar: '爸',
      color: const Color(0xFF2E7CF6),
      role: '管理员',
      joinTime: '2024-01-15',
      phone: '138****8888',
      healthRecords: 86,
    ),
    _MemberInfo(
      name: '妈妈',
      avatar: '妈',
      color: const Color(0xFFE5484D),
      role: '管理员',
      joinTime: '2024-01-15',
      phone: '139****6666',
      healthRecords: 92,
    ),
    _MemberInfo(
      name: '爷爷',
      avatar: '爷',
      color: const Color(0xFF8A5A00),
      role: '普通成员',
      joinTime: '2024-02-01',
      phone: '137****1234',
      healthRecords: 124,
    ),
    _MemberInfo(
      name: '奶奶',
      avatar: '奶',
      color: const Color(0xFF22C55E),
      role: '普通成员',
      joinTime: '2024-02-01',
      phone: '136****5678',
      healthRecords: 78,
    ),
    _MemberInfo(
      name: '我',
      avatar: '我',
      color: const Color(0xFF7C4DFF),
      role: '普通成员',
      joinTime: '2024-01-20',
      phone: '135****0000',
      healthRecords: 45,
    ),
  ];

  final _pending = <_MemberInfo>[
    _MemberInfo(
      name: '小张（表弟）',
      avatar: '张',
      color: const Color(0xFFE08E00),
      role: '普通成员',
      joinTime: '',
      phone: '188****3333',
      healthRecords: 0,
      pending: true,
    ),
  ];

  final _announcementCtl = TextEditingController(text: '本周日全家一起去社区医院做血压、血糖复查。');

  bool get _isAdmin => AppBus.instance.role.isAdmin;

  @override
  void dispose() {
    _announcementCtl.dispose();
    super.dispose();
  }

  /// 权限拦截弹窗（普通成员操作时）
  void _denyAccess(String action) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Row(
          children: [
            Icon(Icons.lock_outline, color: Color(0xFFE5484D), size: 22),
            SizedBox(width: 8),
            Text(
              '权限不足',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '当前身份：普通成员',
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7685)),
            ),
            const SizedBox(height: 8),
            Text(
              '「$action」需要管理员权限。',
              style: const TextStyle(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 8),
            const Text(
              '请联系家族群管理员（爸爸、妈妈）协助操作。',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7685),
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('知道了'),
          ),
          if (!_isAdmin)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _switchRole();
              },
              child: const Text(
                '切换为管理员（演示）',
                style: TextStyle(color: Color(0xFF2E7CF6)),
              ),
            ),
        ],
      ),
    );
  }

  void _switchRole() {
    final newRole = _isAdmin ? UserRole.member : UserRole.admin;
    AppBus.instance.switchRole(newRole);
    setState(() {});
    _toast('已切换为${newRole.label}');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          '成员管理',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // 角色切换按钮
          ListenableBuilder(
            listenable: AppBus.instance,
            builder: (_, _) {
              final admin = AppBus.instance.role.isAdmin;
              return TextButton.icon(
                onPressed: _switchRole,
                icon: Icon(
                  admin ? Icons.admin_panel_settings : Icons.person_outline,
                  color: Colors.white,
                  size: 16,
                ),
                label: Text(
                  admin ? '管理员' : '普通成员',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: admin
                      ? Colors.white.withValues(alpha: 0.2)
                      : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: ListenableBuilder(
        listenable: AppBus.instance,
        builder: (_, _) {
          final admin = AppBus.instance.role.isAdmin;
          return ListView(
            padding: const EdgeInsets.all(14),
            children: [
              // 当前角色提示卡
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: admin
                        ? [const Color(0xFF2E7CF6), const Color(0xFF4A90FF)]
                        : [const Color(0xFF6B7685), const Color(0xFF9AA5B5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      admin ? Icons.admin_panel_settings : Icons.person,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '当前身份：${AppBus.instance.role.label}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            admin
                                ? '可查看全家健康数据、管理成员、审核入群、编辑公告'
                                : '只能查看自己的健康数据，敏感操作需管理员授权',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.85),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 待审核（仅管理员可见完整内容，普通成员弹窗拦截）
              if (_pending.isNotEmpty) ...[
                _sectionHeader('入群申请审核', '${_pending.length}'),
                ..._pending.map((m) => _pendingCard(m)),
                const SizedBox(height: 12),
              ],

              // 公告管理
              _sectionHeader('家族公告', ''),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _announcementCtl,
                      maxLines: 3,
                      enabled: admin,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: const TextStyle(fontSize: 13, height: 1.5),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Spacer(),
                        if (admin)
                          ElevatedButton.icon(
                            onPressed: () => _toast('公告已更新'),
                            icon: const Icon(Icons.check, size: 14),
                            label: const Text(
                              '保存公告',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7CF6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          )
                        else
                          TextButton.icon(
                            onPressed: () => _denyAccess('编辑家族公告'),
                            icon: const Icon(Icons.lock_outline, size: 12),
                            label: const Text(
                              '编辑需管理员权限',
                              style: TextStyle(fontSize: 11),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF9AA5B5),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // 成员列表
              _sectionHeader('家族成员', '${_members.length}'),
              ..._members.map((m) => _memberCard(m)),
              const SizedBox(height: 12),

              // 邀请入群
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: admin
                      ? _showInviteSheet
                      : () => _denyAccess('邀请成员入群'),
                  icon: const Icon(Icons.person_add_outlined, size: 16),
                  label: const Text('邀请亲友入群', style: TextStyle(fontSize: 13)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String title, String count) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1F2733),
            ),
          ),
          if (count.isNotEmpty) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFFE5484D),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                count,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _memberCard(_MemberInfo m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: m.color,
            child: Text(
              m.avatar,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      m.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: m.role == '管理员'
                            ? const Color(0xFFFFF4E5)
                            : const Color(0xFFF5F7FA),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        m.role,
                        style: TextStyle(
                          fontSize: 10,
                          color: m.role == '管理员'
                              ? const Color(0xFF8A5A00)
                              : const Color(0xFF6B7685),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${m.phone ?? "未绑定"} · 加入于 ${m.joinTime}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF9AA5B5),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite,
                      size: 10,
                      color: Color(0xFFE5484D),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${m.healthRecords} 条健康记录',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7685),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // 查看健康数据
          IconButton(
            icon: const Icon(
              Icons.visibility_outlined,
              size: 18,
              color: Color(0xFF2E7CF6),
            ),
            onPressed: () => _viewMemberHealth(m),
            tooltip: '查看健康数据',
          ),
          // 移除（管理员专属）
          if (m.name != '我')
            IconButton(
              icon: Icon(
                Icons.remove_circle_outline,
                size: 18,
                color: _isAdmin
                    ? const Color(0xFFE5484D)
                    : const Color(0xFFB5BCC8),
              ),
              onPressed: _isAdmin
                  ? () => _removeMember(m)
                  : () => _denyAccess('移除成员'),
              tooltip: '移除成员',
            ),
        ],
      ),
    );
  }

  Widget _pendingCard(_MemberInfo m) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFE0B2)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: m.color,
            child: Text(
              m.avatar,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  m.phone ?? '',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7685),
                  ),
                ),
              ],
            ),
          ),
          if (_isAdmin) ...[
            TextButton(
              onPressed: () => _approve(m, false),
              child: const Text(
                '拒绝',
                style: TextStyle(fontSize: 12, color: Color(0xFFE5484D)),
              ),
            ),
            ElevatedButton(
              onPressed: () => _approve(m, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('通过', style: TextStyle(fontSize: 12)),
            ),
          ] else
            TextButton(
              onPressed: () => _denyAccess('审核入群申请'),
              child: const Text(
                '审核需管理员权限',
                style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)),
              ),
            ),
        ],
      ),
    );
  }

  void _viewMemberHealth(_MemberInfo m) {
    if (!_isAdmin && m.name != '我') {
      // 普通成员查看他人健康数据 → 弹窗拦截
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Row(
            children: [
              Icon(Icons.lock_outline, color: Color(0xFFE5484D), size: 22),
              SizedBox(width: 8),
              Text(
                '隐私保护',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '当前身份：普通成员',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7685)),
              ),
              const SizedBox(height: 8),
              Text(
                '无法查看 ${m.name} 的健康数据。',
                style: const TextStyle(fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 8),
              const Text(
                '家人隐私健康数据受权限拦截保护，仅管理员（父母）可查看全家数据，或经本人授权后查看。',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7685),
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('知道了'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _switchRole();
              },
              child: const Text(
                '切换为管理员（演示）',
                style: TextStyle(color: Color(0xFF2E7CF6)),
              ),
            ),
          ],
        ),
      );
      return;
    }
    // 管理员或自己 → 查看详情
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
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: m.color,
                    child: Text(
                      m.avatar,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    m.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 20),
              const Text(
                '健康数据概览',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _statBox('血压', '128/82', 'mmHg', const Color(0xFF22C55E)),
                  _statBox('心率', '76', '次/分', const Color(0xFF22C55E)),
                  _statBox('血糖', '5.4', 'mmol/L', const Color(0xFF22C55E)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _statBox('步数', '6,820', '步', const Color(0xFF2E7CF6)),
                  _statBox('睡眠', '7h20m', '', const Color(0xFF7C4DFF)),
                  _statBox('用药', '2/3', '次', const Color(0xFFE08E00)),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                '近期预警',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 14,
                      color: Color(0xFFE5484D),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '7/10 血压偏高 142/90，建议复查',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8A2A2A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '管理员可查看全家成员健康数据，用于家庭关怀；普通成员只能查看自己。',
                style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, String unit, Color c) {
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

  void _approve(_MemberInfo m, bool pass) {
    setState(() {
      _pending.remove(m);
      if (pass) {
        _members.add(
          _MemberInfo(
            name: m.name.replaceAll(RegExp(r'[（(].*'), '').trim(),
            avatar: m.avatar,
            color: m.color,
            role: '普通成员',
            joinTime: '2026-07-12',
            phone: m.phone,
            healthRecords: 0,
          ),
        );
      }
    });
    _toast(pass ? '已通过 ${m.name} 的入群申请' : '已拒绝 ${m.name} 的申请');
  }

  void _removeMember(_MemberInfo m) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          '移除成员',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        content: Text(
          '确定将 ${m.name} 移出家族群吗？移除后该成员将无法查看家族信息。',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _members.remove(m));
              Navigator.pop(context);
              _toast('已移除 ${m.name}');
            },
            child: const Text(
              '确定移除',
              style: TextStyle(color: Color(0xFFE5484D)),
            ),
          ),
        ],
      ),
    );
  }

  void _showInviteSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '邀请亲友入群',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE6EAF0)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      color: const Color(0xFFF5F7FA),
                      child: const Icon(
                        Icons.qr_code_2,
                        size: 80,
                        color: Color(0xFF1F2733),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '家族群二维码',
                      style: TextStyle(fontSize: 11, color: Color(0xFF6B7685)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                '二维码有效期 7 天，扫码即可申请入群',
                style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _toast('邀请链接已复制'),
                      icon: const Icon(Icons.link, size: 16),
                      label: const Text(
                        '复制邀请链接',
                        style: TextStyle(fontSize: 12),
                      ),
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
                      onPressed: () => _toast('已保存二维码到相册'),
                      icon: const Icon(Icons.download, size: 16),
                      label: const Text(
                        '保存二维码',
                        style: TextStyle(fontSize: 12),
                      ),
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
}
