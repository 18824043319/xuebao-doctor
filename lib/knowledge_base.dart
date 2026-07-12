// 雪宝医生 RAG 知识库（内嵌精简版）
// 来源：雪宝医生_RAG最小知识库/知识文档/03~08
// 作用：体检报告解读时按关键词检索，作为 AI 回答的可靠依据，避免编造。

import 'dart:convert';

/// 单条知识条目
class KnowledgeEntry {
  final String sourceTitle; // 对应原 Markdown 文件标题，用于引用
  final List<String> keywords; // 检索用关键词
  final String summary; // 一句话概述
  final String plainExplain; // 通俗解释
  final String commonCauses; // 常见相关因素
  final String advice; // 建议方向（不含确诊/开药）

  const KnowledgeEntry({
    required this.sourceTitle,
    required this.keywords,
    required this.summary,
    required this.plainExplain,
    required this.commonCauses,
    required this.advice,
  });

  Map<String, dynamic> toJson() => {
        'source_title': sourceTitle,
        'summary': summary,
      };
}

/// 知识库 + 极简检索（Demo 用关键词命中数排序，正式版替换为向量检索）
class KnowledgeBase {
  static const List<KnowledgeEntry> entries = [
    KnowledgeEntry(
      sourceTitle: '血常规常见指标',
      keywords: ['血红蛋白', 'HGB', 'Hb', '白细胞', 'WBC', '血小板', 'PLT', '贫血', '血常规'],
      summary: '血常规反映血液中各类细胞数量，血红蛋白偏低提示贫血可能。',
      plainExplain: '血红蛋白负责把氧气运到全身，偏低就是通常说的贫血，可能引起乏力、头晕、面色苍白、活动后心悸。',
      commonCauses: '缺铁、月经量偏多、消化道慢性出血、营养不均衡、孕期需求增加。',
      advice: '复查血常规并加查铁代谢；饮食中适量红肉、动物肝脏、深色蔬菜；排查有无黑便/月经过多等出血来源。',
    ),
    KnowledgeEntry(
      sourceTitle: '肝功能常见指标',
      keywords: ['丙氨酸氨基转移酶', 'ALT', '谷丙', '转氨酶', '肝功能', 'AST'],
      summary: 'ALT 是肝细胞内的酶，升高提示肝细胞可能有损伤。',
      plainExplain: 'ALT 主要存在于肝细胞内，肝细胞受损时会漏到血液里使数值升高。轻度升高不一定严重，但需要找原因。',
      commonCauses: '饮酒、脂肪肝、某些药物/保健品、病毒性肝炎、熬夜和过劳、肥胖。',
      advice: '戒酒、避免自行服用可疑药物/保健品；复查肝功能并加做肝脏 B 超、肝炎病毒标志物；告知医生正在使用的全部药物。',
    ),
    KnowledgeEntry(
      sourceTitle: '血糖与糖化血红蛋白',
      keywords: ['空腹血糖', 'GLU', '血糖', '糖化', 'HbA1c', '糖尿病'],
      summary: '空腹血糖 ≥6.1 且 <7.0 属空腹血糖受损（糖尿病前期），需复查确认。',
      plainExplain: '空腹血糖在 6.1–6.9 之间属于"糖尿病前期"，还没到糖尿病，但已经是身体提醒。高于 7.0 需进一步确认是否糖尿病。',
      commonCauses: '碳水化合物/甜食摄入多、肥胖、运动少、糖尿病家族史、应激状态。',
      advice: '不同日复查空腹血糖 + 糖化血红蛋白；控制精制碳水和含糖饮料；增加有氧运动；记录体重变化。',
    ),
    KnowledgeEntry(
      sourceTitle: '血脂与心血管风险',
      keywords: ['甘油三酯', 'TG', '总胆固醇', 'TC', '低密度', 'LDL', '血脂', '心血管'],
      summary: '甘油三酯升高是血脂异常的一种，长期升高增加心血管风险。',
      plainExplain: '甘油三酯是血液里的"脂肪"，升高和饮食、饮酒关系很大，长期偏高会加速血管老化。',
      commonCauses: '高脂/高糖饮食、饮酒、肥胖、缺乏运动、糖尿病、甲状腺功能减退、遗传。',
      advice: '低脂低糖饮食、戒酒、规律有氧运动；复查血脂全套；若合并多个心血管危险因素需就医评估。',
    ),
    KnowledgeEntry(
      sourceTitle: '血压与家庭测量',
      keywords: ['收缩压', '舒张压', '血压', '高血压', '146', '92', 'mmHg'],
      summary: '非同日三次收缩压≥140 或舒张压≥90 可诊断高血压，单次偏高需复测确认。',
      plainExplain: '收缩压（高压）≥140 或舒张压（低压）≥90 属于偏高。一次偏高不能直接确诊，要不同日子多次测。',
      commonCauses: '盐吃得多、肥胖、饮酒、熬夜、精神压力大、家族史、年龄增长。',
      advice: '家庭自测血压连续 7 天早晚各一次并记录；低盐饮食、运动、控制体重；若多次达标需就医，不要自行买药。',
    ),
    KnowledgeEntry(
      sourceTitle: '症状分诊与急症红旗',
      keywords: ['胸痛', '呼吸困难', '意识', '卒中', '出血', '过敏', '急症', '急救', '120'],
      summary: '出现胸痛、严重呼吸困难、意识异常、卒中征象、严重过敏或大出血时属急症，立即拨打 120。',
      plainExplain: '这些情况不能在家观察，需要立刻急救：持续胸痛/胸闷、说话不清/一侧肢体无力、意识模糊、严重喘不上气、大面积出血、严重过敏反应。',
      commonCauses: '可能为心梗、脑卒中、肺栓塞、严重感染、严重过敏等，属危及生命的紧急情况。',
      advice: '立即拨打 120（中国大陆）；不要自行驾车；保持患者安静平卧或半坐位；等待急救人员到场。',
    ),
    KnowledgeEntry(
      sourceTitle: '体检报告解读总则',
      keywords: ['体检', '报告', '解读', '参考区间', '异常', '复查'],
      summary: '解读体检报告优先采用报告自身印出的参考区间，异常项需复查确认，不单凭一次结果下结论。',
      plainExplain: '每家医院的参考区间可能略有不同，解读时以你手上这份报告印的区间为准。↑表示偏高，↓表示偏低。',
      commonCauses: '异常可能是生理波动、饮食、运动、采样条件等影响，不一定都是病。',
      advice: '对异常项择期复查；结合症状和病史综合判断；体检报告不能替代医生面诊。',
    ),
  ];

  /// 关键词检索：返回与 query 命中关键词数最多的 topK 条
  static List<KnowledgeEntry> retrieve(String query, {int topK = 4}) {
    final scored = <MapEntry<int, KnowledgeEntry>>[];
    for (final e in entries) {
      int score = 0;
      for (final kw in e.keywords) {
        if (query.contains(kw)) score++;
      }
      if (score > 0) scored.add(MapEntry(score, e));
    }
    scored.sort((a, b) => b.key.compareTo(a.key));
    return scored.take(topK).map((e) => e.value).toList();
  }

  /// 演示用：导出为 JSON（正式版对接后端向量库时可移除）
  static String exportJson() {
    return const JsonEncoder.withIndent('  ').convert(
      entries.map((e) => e.toJson()).toList(),
    );
  }
}
