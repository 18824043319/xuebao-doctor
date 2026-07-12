// 雪宝医生 AI 解读服务
// Demo 模式：按"11_AI回答格式模板"用规则生成结构化解读，依据内嵌知识库，不调用外部接口。
// 正式模式：预留 LLM API 调用入口（设 apiKey 即启用），后续替换为后端 NestJS 代理。

import 'dart:async';
import 'knowledge_base.dart';
import 'report_parser.dart';

class AiService {
  /// 是否启用真实 LLM（填入 apiKey 后启用；为空则走 Demo 模式）
  static String apiKey = '';
  static String apiUrl = 'https://api.example.com/v1/chat/completions';

  /// 解读体检报告
  static Future<String> interpretReport(ReportParseResult report) async {
    // 正式模式：调用 LLM（此处仅占位，Demo 阶段不启用）
    // if (apiKey.isNotEmpty) return _callLlm(report);

    // Demo 模式：模拟思考延迟 + 规则生成
    await Future.delayed(const Duration(milliseconds: 600));
    return _demoInterpret(report);
  }

  /// 多轮症状问答
  static Future<String> answerQuestion(
    String question,
    List<String> history,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _demoAnswer(question);
  }

  // ---------- Demo 模式生成 ----------

  static String _demoInterpret(ReportParseResult r) {
    final buf = StringBuffer();
    final items = r.items;
    final abnormals = items.where((i) => i.isAbnormal).toList();
    final total = items.length;
    final abnCount = abnormals.length;

    // 1. 急症红旗检查
    final redFlag = _checkRedFlag(items);
    if (redFlag != null) {
      buf.writeln('## ⚠️ 急症红旗');
      buf.writeln(redFlag);
      buf.writeln();
    }

    // 2. 总体概览
    buf.writeln('## 总体概览');
    if (r.subject != null || r.date != null) {
      buf.writeln('受检者：${r.subject ?? '未知'}　年龄：${r.age ?? '未知'}　采样：${r.samplingNote ?? '未知'}　日期：${r.date ?? '未知'}');
    }
    buf.writeln('我识别到 $total 项指标，其中 $abnCount 项被报告标记为异常。以下先解释最需要关注的 $abnCount 个项目。');
    buf.writeln();

    // 3. 重点项目（最多5个，按系统提示词规则）
    buf.writeln('## 重点项目');
    final showAbn = abnormals.take(5).toList();
    for (int i = 0; i < showAbn.length; i++) {
      final it = showAbn[i];
      final kb = _matchKnowledge(it.name);
      buf.writeln('**${i + 1}. ${it.name}：${_fmtValue(it)} ${it.flag}**');
      buf.writeln('- 报告参考区间：${it.refRange} ${it.unit}');
      buf.writeln('- 通俗解释：${kb?.plainExplain ?? "该项目偏离参考区间，具体含义需结合临床判断。"}');
      buf.writeln('- 常见相关因素：${kb?.commonCauses ?? "饮食、运动、采样条件、生理波动等多种因素。"}');
      buf.writeln('- 建议：${kb?.advice ?? "择期复查，必要时就医评估。"}');
      buf.writeln();
    }

    // 4. 下一步
    buf.writeln('## 下一步');
    buf.writeln('- 立即处理：若出现胸痛、严重呼吸困难、意识异常等急症表现，立即拨打 120。');
    final reviewList = <String>[];
    for (final it in showAbn) {
      final k = _matchKnowledge(it.name);
      if (k != null) reviewList.add(k.sourceTitle.replaceAll('常见指标', '').replaceAll('与家庭测量', '').replaceAll('与糖化血红蛋白', '').replaceAll('与心血管风险', ''));
    }
    buf.writeln('- 近期复查：${reviewList.toSet().join("、")}（不同日复查以确认）。');
    buf.writeln('- 日常观察：记录血压/血糖自测值、饮食、运动、睡眠及不适症状。');
    buf.writeln();

    // 5. 需要补充的信息
    buf.writeln('## 我还需要知道');
    buf.writeln('年龄、性别、主要症状、既往疾病、正在使用的药物、是否空腹、饮酒与吸烟情况、家族病史。');
    buf.writeln();

    // 6. 知识来源（强制引用）
    buf.writeln('## 知识来源');
    final cited = <String>{};
    for (final it in showAbn) {
      final k = _matchKnowledge(it.name);
      if (k != null) cited.add(k.sourceTitle);
    }
    cited.add('体检报告解读总则');
    for (final c in cited) {
      buf.writeln('- $c');
    }
    buf.writeln();

    // 7. 免责声明（强制）
    buf.writeln('> 本内容仅用于健康科普和信息整理，不能替代医生面诊、检查、诊断或治疗。异常结果请择期复查并咨询医生。');

    return buf.toString();
  }

  static String _demoAnswer(String question) {
    final retrieved = KnowledgeBase.retrieve(question, topK: 3);
    final buf = StringBuffer();

    // 1. 急症红旗判断
    final redKeywords = ['胸痛', '胸闷', '呼吸困难', '意识', '晕', '卒中', '出血', '过敏', '急救'];
    final hitRed = redKeywords.any((k) => question.contains(k));
    buf.writeln('## 是否紧急');
    if (hitRed) {
      buf.writeln('⚠️ 你提到的症状可能属于急症红旗，**请立即拨打 120（中国大陆）**，不要在家观察。');
    } else {
      buf.writeln('目前未发现明显急症红旗，但仍需结合实际情况判断。若症状突然加重，请立即就医。');
    }
    buf.writeln();

    // 2. 可能相关方向（不确诊）
    buf.writeln('## 可能相关方向');
    if (retrieved.isEmpty) {
      buf.writeln('知识库中未检索到与你的问题高度匹配的内容，我不做推测。建议补充更具体的症状或直接咨询医生。');
    } else {
      for (final k in retrieved) {
        buf.writeln('- ${k.summary}');
      }
    }
    buf.writeln();

    // 3. 需要补充的问题（最多3个）
    buf.writeln('## 需要补充的信息');
    buf.writeln('1. 症状出现多久了？是持续还是间断？');
    buf.writeln('2. 有无加重或缓解的因素？');
    buf.writeln('3. 是否有既往疾病、正在用药、家族相关病史？');
    buf.writeln();

    // 4. 建议行动
    buf.writeln('## 建议行动');
    if (hitRed) {
      buf.writeln('**立即急救**：拨打 120。');
    } else {
      buf.writeln('可先居家观察，若 3 天内不缓解或加重，预约门诊就医。');
    }
    buf.writeln();

    // 5. 来源
    if (retrieved.isNotEmpty) {
      buf.writeln('## 知识来源');
      for (final k in retrieved) {
        buf.writeln('- ${k.sourceTitle}');
      }
      buf.writeln();
    }

    buf.writeln('> 本内容仅用于健康科普，不能替代医生诊断。若症状严重或持续加重，请立即就医。');
    return buf.toString();
  }

  // ---------- 辅助 ----------

  static String? _checkRedFlag(List<ReportItem> items) {
    // 极端值红旗
    for (final it in items) {
      if (it.name.contains('血糖') && it.value >= 11.1) {
        return '空腹血糖 ${it.value} mmol/L 显著升高，可能为急症，请尽快就医评估。';
      }
      if (it.name.contains('血压')) {
        // 复合值解析：146/92 → displayValue
        final parts = (it.displayValue ?? '').split('/').map((s) => double.tryParse(s) ?? 0).toList();
        final sys = parts.isNotEmpty ? parts[0] : it.value;
        final dia = parts.length > 1 ? parts[1] : 0.0;
        if (sys >= 180 || dia >= 110) {
          return '血压 ${it.displayValue ?? it.value} mmHg 显著升高（收缩压≥180 或舒张压≥110），属高血压急症风险，请立即就医。';
        }
      }
    }
    return null;
  }

  static KnowledgeEntry? _matchKnowledge(String itemName) {
    final hit = KnowledgeBase.retrieve(itemName, topK: 1);
    return hit.isEmpty ? null : hit.first;
  }

  static String _fmtValue(ReportItem it) {
    if (it.name.contains('血压')) {
      return '${it.displayValue ?? it.value} ${it.unit}';
    }
    return '${_trim(it.value)} ${it.unit}';
  }

  static String _trim(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }
}
