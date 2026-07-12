// 医生端 · 医嘱管理页
// 查看已发诊疗建议 + 调整用药方案

import 'package:flutter/material.dart';
import 'doctor_patient_list.dart';
import 'app_bus.dart';

class _MedPlan {
  final String patientName;
  final String patientAvatar;
  final Color color;
  final String drug;
  final String dose;
  final String freq;
  final String note;
  final bool active;
  const _MedPlan(this.patientName, this.patientAvatar, this.color, this.drug, this.dose, this.freq, this.note, this.active);
}

class _AdviceRecord {
  final String patientName;
  final String title;
  final String detail;
  final String time;
  const _AdviceRecord(this.patientName, this.title, this.detail, this.time);
}

class DoctorAdviceScreen extends StatefulWidget {
  const DoctorAdviceScreen({super.key});

  @override
  State<DoctorAdviceScreen> createState() => _DoctorAdviceScreenState();
}

class _DoctorAdviceScreenState extends State<DoctorAdviceScreen> {
  final _plans = <_MedPlan>[
    const _MedPlan('张爸爸', '爸', Color(0xFF2E7CF6), '缬沙坦', '80mg', '每日1次 晨起空腹', '降压药，2周后复查血压', true),
    const _MedPlan('张爷爷', '爷', Color(0xFF8A5A00), '二甲双胍', '0.5g', '每日2次 早晚餐后', '降糖药，监测空腹血糖', true),
    const _MedPlan('张爷爷', '爷', Color(0xFF8A5A00), '阿托伐他汀', '20mg', '每日1次 睡前', '调脂，3个月复查肝功', true),
    const _MedPlan('李奶奶', '奶', Color(0xFF22C55E), '碳酸钙D3', '600mg', '每日1次 餐后', '补钙，骨质疏松防治', true),
    const _MedPlan('王妈妈', '妈', Color(0xFFE5484D), '谷维素', '20mg', '每日3次 餐后', '调理更年期症状', false),
  ];

  final _advices = <_AdviceRecord>[
    const _AdviceRecord('张爸爸', '降压方案调整建议', '建议：\n1. 继续服用缬沙坦80mg，晨起空腹\n2. 每日早晚监测血压并记录\n3. 低盐饮食（每日盐<5g）\n4. 2周后复查，若仍≥140/90需调整方案', '今天 09:35'),
    const _AdviceRecord('张爷爷', '糖尿病复查建议', '建议：\n1. 下周复查糖化血红蛋白+空腹血糖\n2. 继续二甲双胍方案\n3. 控制主食量，增加蔬菜\n4. 每日散步30分钟', '昨天 10:20'),
    const _AdviceRecord('李奶奶', '骨质疏松随访', '建议：\n1. 继续补钙+维生素D3\n2. 每日晒太阳15分钟\n3. 防跌倒，浴室加装扶手\n4. 3个月后复查骨密度', '3天前'),
  ];

  void _addPlan() {
    final patients = doctorPatients;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        String? selectedPatient = patients.first.name;
        final drugCtl = TextEditingController();
        final doseCtl = TextEditingController();
        final freqCtl = TextEditingController();
        final noteCtl = TextEditingController();
        return StatefulBuilder(builder: (_, setS) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Padding(padding: EdgeInsets.all(14), child: Text('新增用药医嘱', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            const Divider(height: 1),
            Padding(padding: const EdgeInsets.all(14), child: Column(children: [
              DropdownButtonFormField<String>(
                value: selectedPatient,
                decoration: const InputDecoration(labelText: '选择患者', border: OutlineInputBorder(), isDense: true),
                items: patients.map((p) => DropdownMenuItem(value: p.name, child: Text('${p.name} (${p.mainIssue})', style: const TextStyle(fontSize: 13)))).toList(),
                onChanged: (v) => setS(() => selectedPatient = v),
              ),
              const SizedBox(height: 10),
              TextField(controller: drugCtl, decoration: const InputDecoration(labelText: '药品名称', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 10),
              TextField(controller: doseCtl, decoration: const InputDecoration(labelText: '剂量', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 10),
              TextField(controller: freqCtl, decoration: const InputDecoration(labelText: '用药频次', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 10),
              TextField(controller: noteCtl, decoration: const InputDecoration(labelText: '备注', border: OutlineInputBorder(), isDense: true), maxLines: 2),
            ])),
            Padding(padding: const EdgeInsets.all(14), child: Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消'))),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(
                onPressed: () {
                  if (drugCtl.text.trim().isEmpty) return;
                  final p = patients.firstWhere((p) => p.name == selectedPatient);
                  setState(() {
                    _plans.insert(0, _MedPlan(p.name, p.avatar, p.color, drugCtl.text.trim(), doseCtl.text.trim(), freqCtl.text.trim(), noteCtl.text.trim(), true));
                  });
                  Navigator.pop(ctx);
                  _toast('医嘱已添加，已同步至患者用药提醒');
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF168A5B), foregroundColor: Colors.white),
                child: const Text('保存'),
              )),
            ])),
          ]),
        ));
      },
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    final activePlans = _plans.where((p) => p.active).toList();
    final inactivePlans = _plans.where((p) => !p.active).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text('医嘱管理', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          backgroundColor: const Color(0xFF168A5B),
          foregroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            tabs: [Tab(text: '用药方案'), Tab(text: '诊疗建议')],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: TabBarView(children: [
          // 用药方案
          ListView(
            padding: const EdgeInsets.all(14),
            children: [
              Row(children: [
                const Text('在用药品', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1F2733))),
                const Spacer(),
                TextButton.icon(onPressed: _addPlan, icon: const Icon(Icons.add, size: 16), label: const Text('新增', style: TextStyle(fontSize: 12))),
              ]),
              ...activePlans.map((p) => _planCard(p)),
              if (inactivePlans.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text('已停用', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF9AA5B5))),
                const SizedBox(height: 8),
                ...inactivePlans.map((p) => _planCard(p)),
              ],
            ],
          ),
          // 诊疗建议
          ListView.builder(
            padding: const EdgeInsets.all(14),
            itemCount: _advices.length,
            itemBuilder: (_, i) => _adviceCard(_advices[i]),
          ),
        ]),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'doctor_advice_fab',
          onPressed: _addPlan,
          backgroundColor: const Color(0xFF168A5B),
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
          label: const Text('新增医嘱', style: TextStyle(color: Colors.white, fontSize: 13)),
        ),
      ),
    );
  }

  Widget _planCard(_MedPlan p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: p.active ? const Color(0xFFCBEFD8) : const Color(0xFFE6EAF0))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(radius: 14, backgroundColor: p.color, child: Text(p.patientAvatar, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))),
          const SizedBox(width: 8),
          Expanded(child: Text('${p.patientName} · ${p.drug}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.active ? const Color(0xFF1F2733) : const Color(0xFF9AA5B5)))),
          if (p.active)
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: const Color(0xFFE8F8EE), borderRadius: BorderRadius.circular(4)), child: const Text('在用', style: TextStyle(fontSize: 10, color: Color(0xFF168A5B), fontWeight: FontWeight.w600)))
          else
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: const Color(0xFFF5F7FA), borderRadius: BorderRadius.circular(4)), child: const Text('已停', style: TextStyle(fontSize: 10, color: Color(0xFF9AA5B5)))),
        ]),
        const SizedBox(height: 6),
        Row(children: [
          _infoChip('剂量', p.dose, const Color(0xFF2E7CF6)),
          _infoChip('频次', p.freq, const Color(0xFFE08E00)),
        ]),
        const SizedBox(height: 4),
        Text(p.note, style: const TextStyle(fontSize: 11, color: Color(0xFF6B7685))),
      ]),
    );
  }

  Widget _infoChip(String k, String v, Color c) {
    return Padding(padding: const EdgeInsets.only(right: 8), child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text('$k ', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
      Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)), child: Text(v, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w600))),
    ]));
  }

  Widget _adviceCard(_AdviceRecord a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFCBEFD8))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.medical_services, size: 14, color: Color(0xFF168A5B)),
          const SizedBox(width: 4),
          Expanded(child: Text(a.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1F2733)))),
          Text(a.time, style: const TextStyle(fontSize: 10, color: Color(0xFF9AA5B5))),
        ]),
        const SizedBox(height: 4),
        Text('致：${a.patientName}', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
        const SizedBox(height: 6),
        Text(a.detail, style: const TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF1F2733))),
      ]),
    );
  }
}
