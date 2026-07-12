// 医生端 · 患者列表页
// 显示医生管理的患者，点击进入问诊聊天页
// 患者可描述症状，医生回答 + 发诊疗建议

import 'package:flutter/material.dart';
import 'app_bus.dart';
import 'doctor_chat_screen.dart';

class _Patient {
  final String id;
  final String name;
  final String avatar;
  final Color color;
  final int age;
  final String gender;
  final String mainIssue; // 主诉
  final int riskLevel; // 0正常 1关注 2高危
  final String lastMsg;
  final String lastTime;
  final int unread;
  final List<_PatientHistory> history;
  const _Patient({
    required this.id,
    required this.name,
    required this.avatar,
    required this.color,
    required this.age,
    required this.gender,
    required this.mainIssue,
    required this.riskLevel,
    required this.lastMsg,
    required this.lastTime,
    this.unread = 0,
    required this.history,
  });
}

class _PatientHistory {
  final String time;
  final String sys;
  final String dia;
  final String hr;
  final String? glucose;
  final String? note;
  const _PatientHistory(this.time, this.sys, this.dia, this.hr, [this.glucose, this.note]);
}

class DoctorPatientList extends StatelessWidget {
  const DoctorPatientList({super.key});

  static final _patients = [
    const _Patient(
      id: 'p1',
      name: '张爸爸',
      avatar: '爸',
      color: Color(0xFF2E7CF6),
      age: 58,
      gender: '男',
      mainIssue: '高血压3级 · 服药中',
      riskLevel: 2,
      lastMsg: '医生，今天头晕，血压146/92',
      lastTime: '09:32',
      unread: 2,
      history: [
        _PatientHistory('7/11 08:00', '146', '92', '82', '6.3'),
        _PatientHistory('7/9 08:05', '142', '90', '80', '6.1'),
        _PatientHistory('7/7 08:10', '138', '88', '78', '5.9'),
        _PatientHistory('7/5 08:00', '132', '85', '76', '5.6'),
        _PatientHistory('6/29 08:00', '136', '87', '79', '5.8'),
      ],
    ),
    const _Patient(
      id: 'p2',
      name: '张爷爷',
      avatar: '爷',
      color: Color(0xFF8A5A00),
      age: 78,
      gender: '男',
      mainIssue: '2型糖尿病 · 糖化6.2%',
      riskLevel: 1,
      lastMsg: '空腹血糖6.3，下周复查',
      lastTime: '09:18',
      unread: 1,
      history: [
        _PatientHistory('7/11 07:30', '128', '80', '74', '6.3'),
        _PatientHistory('7/5 07:30', '126', '81', '75', '6.0'),
        _PatientHistory('6/28 07:30', '130', '82', '76', '6.8'),
      ],
    ),
    const _Patient(
      id: 'p3',
      name: '李奶奶',
      avatar: '奶',
      color: Color(0xFF22C55E),
      age: 72,
      gender: '女',
      mainIssue: '骨质疏松 · 补钙中',
      riskLevel: 0,
      lastMsg: '谢谢医生，今天感觉不错',
      lastTime: '昨天',
      unread: 0,
      history: [
        _PatientHistory('7/10 08:00', '122', '78', '72', '5.1'),
        _PatientHistory('7/3 08:00', '124', '80', '74', '5.2'),
      ],
    ),
    const _Patient(
      id: 'p4',
      name: '王妈妈',
      avatar: '妈',
      color: Color(0xFFE5484D),
      age: 55,
      gender: '女',
      mainIssue: '更年期综合征 · 调理中',
      riskLevel: 1,
      lastMsg: '最近睡眠不好，多梦',
      lastTime: '昨天',
      unread: 0,
      history: [
        _PatientHistory('7/9 08:00', '130', '84', '78', '5.4'),
        _PatientHistory('7/2 08:00', '128', '83', '77', '5.3'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('我的患者', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF168A5B),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.search, size: 20), onPressed: () {}, tooltip: '搜索患者'),
          IconButton(icon: const Icon(Icons.logout, size: 20), onPressed: () => _logout(context), tooltip: '退出登录'),
        ],
      ),
      body: Column(
        children: [
          // 医生信息卡
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF168A5B), Color(0xFF22C55E)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                child: const Icon(Icons.person, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('李明 主治医师', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 2),
                Text('心血管内科 · ${_patients.length} 位患者在管', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.85))),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: const Text('在线', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
          // 统计条
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: Colors.white,
            child: Row(children: [
              _stat('在管', '${_patients.length}', const Color(0xFF2E7CF6)),
              _stat('高危', '${_patients.where((p) => p.riskLevel == 2).length}', const Color(0xFFE5484D)),
              _stat('关注', '${_patients.where((p) => p.riskLevel == 1).length}', const Color(0xFFE08E00)),
              _stat('稳定', '${_patients.where((p) => p.riskLevel == 0).length}', const Color(0xFF22C55E)),
            ]),
          ),
          const Divider(height: 1),
          // 患者列表
          Expanded(
            child: ListView.separated(
              itemCount: _patients.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
              itemBuilder: (_, i) => _patientTile(context, _patients[i]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'doctor_patient_fab',
        onPressed: () => _toast(context, '正式版支持添加新患者'),
        backgroundColor: const Color(0xFF168A5B),
        icon: const Icon(Icons.person_add, color: Colors.white, size: 18),
        label: const Text('添加患者', style: TextStyle(color: Colors.white, fontSize: 13)),
      ),
    );
  }

  Widget _stat(String label, String value, Color c) {
    return Expanded(child: Column(children: [
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: c)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
    ]));
  }

  Widget _patientTile(BuildContext context, _Patient p) {
    final riskColor = p.riskLevel == 2 ? const Color(0xFFE5484D) : (p.riskLevel == 1 ? const Color(0xFFE08E00) : const Color(0xFF22C55E));
    final riskLabel = p.riskLevel == 2 ? '高危' : (p.riskLevel == 1 ? '关注' : '稳定');
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorChatScreen(patient: p))),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(children: [
            Stack(children: [
              CircleAvatar(radius: 24, backgroundColor: p.color, child: Text(p.avatar, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600))),
              Positioned(right: 0, bottom: 0, child: Container(
                width: 12, height: 12,
                decoration: BoxDecoration(color: riskColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              )),
            ]),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(p.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1F2733))),
                const SizedBox(width: 6),
                Text('${p.gender} · ${p.age}岁', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
                const Spacer(),
                Text(p.lastTime, style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
              ]),
              const SizedBox(height: 3),
              Text(p.mainIssue, style: TextStyle(fontSize: 12, color: riskColor, fontWeight: FontWeight.w500)),
              const SizedBox(height: 3),
              Row(children: [
                Expanded(child: Text(p.lastMsg, style: const TextStyle(fontSize: 12, color: Color(0xFF9AA5B5)), maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (p.unread > 0)
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(color: const Color(0xFFE5484D), borderRadius: BorderRadius.circular(10)),
                    child: Text('${p.unread}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: riskColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                  child: Text(riskLabel, style: TextStyle(fontSize: 10, color: riskColor, fontWeight: FontWeight.w600)),
                ),
              ]),
            ])),
          ]),
        ),
      ),
    );
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2), behavior: SnackBarBehavior.floating));
  }

  void _logout(BuildContext context) {
    Navigator.of(context).pushReplacementNamed('/');
  }
}

/// 导出患者数据供其他页面使用
List<_Patient> get doctorPatients => DoctorPatientList._patients;
