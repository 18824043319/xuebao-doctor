// 医生端主框架
// 3 Tab：患者列表 / 健康数据 / 医嘱管理
// 医生可在患者列表点击进入问诊聊天，查看健康数据，发诊疗建议

import 'package:flutter/material.dart';
import 'app_bus.dart';
import 'doctor_patient_list.dart';
import 'doctor_health_data.dart';
import 'doctor_advice_screen.dart';

class DoctorShell extends StatefulWidget {
  const DoctorShell({super.key});

  @override
  State<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends State<DoctorShell> {
  int _index = 0;

  final _tabs = const [
    _DocTab('患者', Icons.people_outline, DoctorPatientList()),
    _DocTab('健康数据', Icons.monitor_heart_outlined, DoctorHealthData()),
    _DocTab('医嘱', Icons.medication_outlined, DoctorAdviceScreen()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: _tabs.map((t) => t.screen).toList(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE8F8EE),
        destinations: _tabs.map((t) => NavigationDestination(
          icon: Icon(t.icon),
          selectedIcon: Icon(t.icon, color: const Color(0xFF168A5B)),
          label: t.label,
        )).toList(),
      ),
    );
  }
}

class _DocTab {
  final String label;
  final IconData icon;
  final Widget screen;
  const _DocTab(this.label, this.icon, this.screen);
}
