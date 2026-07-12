import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xuebao_doctor/chat_screen.dart';
import 'package:xuebao_doctor/constitution_plan_screen.dart';
import 'package:xuebao_doctor/constitution_screen.dart';
import 'package:xuebao_doctor/tongue_screen.dart';
import 'package:xuebao_doctor/today_care_screen.dart';
import 'package:xuebao_doctor/weekly_report_screen.dart';

void main() {
  testWidgets('shows the Xuebao doctor assistant screen', (tester) async {
    await _pumpChat(tester);

    expect(find.text('雪宝问诊'), findsOneWidget);
    expect(find.textContaining('整理体检报告'), findsOneWidget);
    expect(find.text('中医体质'), findsOneWidget);
  });

  testWidgets('shows the today care home screen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: TodayCareScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('今日调养'), findsOneWidget);
    expect(find.text('望闻问切主线'), findsOneWidget);
    expect(find.text('今日三件事'), findsOneWidget);
    expect(find.text('开始问诊'), findsOneWidget);
  });

  testWidgets('loads the demo report from the quick action', (tester) async {
    await _pumpChat(tester);

    await tester.tap(find.text('演示报告'));
    await tester.pump();

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('总体概览'), findsOneWidget);
    expect(find.textContaining('重点项目'), findsOneWidget);
    expect(find.textContaining('知识来源'), findsOneWidget);
  });

  testWidgets('shows the constitution self-assessment flow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ConstitutionScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('中医体质自评'), findsOneWidget);
    expect(find.textContaining('望诊 + 问诊 + 调理建议'), findsOneWidget);
    expect(find.text('自评报告'), findsOneWidget);
    expect(find.text('下一步追问'), findsOneWidget);
    expect(find.text('7 天计划'), findsOneWidget);
  });

  testWidgets('shows the seven-day constitution plan', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ConstitutionPlanScreen(topType: '气虚'),
      ),
    );
    await tester.pump();

    expect(find.text('7 天调理计划'), findsOneWidget);
    expect(find.textContaining('当前方向：气虚'), findsOneWidget);
    expect(find.text('下周行动计划'), findsNothing);
  });

  testWidgets('shows tongue capture checklist', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: TongueScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('拍摄前检查'), findsOneWidget);
    expect(find.textContaining('自然光拍摄'), findsOneWidget);
  });

  testWidgets('shows the family weekly report', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: WeeklyReportScreen(),
      ),
    );
    await tester.pump();

    expect(find.text('家庭健康周报'), findsOneWidget);
    expect(find.textContaining('家庭健康评分'), findsOneWidget);
    expect(find.text('本周重点关注'), findsOneWidget);
  });
}

Future<void> _pumpChat(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(debugShowCheckedModeBanner: false, home: ChatScreen()),
  );
  await tester.pump();
}
