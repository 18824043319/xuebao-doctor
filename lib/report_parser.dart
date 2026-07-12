// 体检报告文本解析器
// 把粘贴/OCR 得到的报告文本，结构化成可解读的项目列表。
// Demo 针对常见"项目 结果 单位 参考区间 [↑↓]"格式；其他格式尽力提取。

/// 单项指标
class ReportItem {
  final String name; // 项目名（含缩写）
  final double value; // 数值（血压取收缩压）
  final String unit; // 单位
  final String refRange; // 参考区间（原文）
  final String flag; // ↑ / ↓ / 偏高 / 偏低 / 空(正常)
  final String? displayValue; // 复合值原文展示（如 146/92）

  const ReportItem({
    required this.name,
    required this.value,
    required this.unit,
    required this.refRange,
    required this.flag,
    this.displayValue,
  });

  bool get isAbnormal => flag.isNotEmpty;

  @override
  String toString() =>
      '$name: ${displayValue ?? value} $unit $flag (参考 $refRange)';
}

class ReportParseResult {
  final List<ReportItem> items;
  final String? subject; // 受检者
  final String? age; // 年龄
  final String? samplingNote; // 采样条件
  final String? date; // 日期

  const ReportParseResult({
    required this.items,
    this.subject,
    this.age,
    this.samplingNote,
    this.date,
  });

  int get abnormalCount => items.where((i) => i.isAbnormal).length;
}

class ReportParser {
  /// 解析整段报告文本
  static ReportParseResult parse(String raw) {
    final lines = raw.split(RegExp(r'[\r\n]+'));
    String? subject, age, samplingNote, date;
    final items = <ReportItem>[];

    for (final line in lines) {
      final t = line.trim();
      if (t.isEmpty) continue;

      // 元信息行
      if (t.contains('受检者')) {
        subject = _afterColon(t);
        continue;
      }
      if (t.startsWith('年龄')) {
        age = _afterColon(t);
        continue;
      }
      if (t.startsWith('采样')) {
        samplingNote = _afterColon(t);
        continue;
      }
      if (t.startsWith('日期')) {
        date = _afterColon(t);
        continue;
      }
      // 跳过标题行 / 说明行
      if (t.startsWith('项目') && t.contains('结果')) continue;
      if (t.startsWith('演示期望') || t.startsWith('雪宝医生测试')) continue;
      if (t.contains('：') && !RegExp(r'\d').hasMatch(t.split('：').first)) {
        // "xxx：yyy" 形式的说明行，且冒号前无数字
        continue;
      }

      final item = _parseLine(t);
      if (item != null) items.add(item);
    }

    return ReportParseResult(
      items: items,
      subject: subject,
      age: age,
      samplingNote: samplingNote,
      date: date,
    );
  }

  static String? _afterColon(String t) {
    final idx = t.indexOf('：');
    if (idx < 0 || idx + 1 >= t.length) return null;
    return t.substring(idx + 1).trim();
  }

  /// 解析单行：用 2+ 空格/制表符切列
  static ReportItem? _parseLine(String t) {
    // 用 2 个以上连续空白或 Tab 切分
    final cols = t
        .split(RegExp(r'[ \t]{2,}|\t'))
        .where((s) => s.trim().isNotEmpty)
        .map((s) => s.trim())
        .toList();
    if (cols.length < 3) return null;

    // 找到第一个数值列作为 value（支持 146/92 这种复合血压值）
    final numRe = RegExp(r'^-?\d+(\.\d+)?(/-?\d+(\.\d+)?)?$');
    int valueIdx = -1;
    for (int i = 0; i < cols.length; i++) {
      if (numRe.hasMatch(cols[i])) {
        valueIdx = i;
        break;
      }
    }
    if (valueIdx <= 0 || valueIdx + 1 >= cols.length) return null;

    final name = cols.sublist(0, valueIdx).join(' ');
    // 复合值（146/92）取收缩压做数值，但保留原文展示
    final rawValue = cols[valueIdx];
    final isCompound = rawValue.contains('/');
    final value = double.tryParse(
      isCompound ? rawValue.split('/').first : rawValue,
    );
    if (value == null) return null;

    // value 后一列是单位，再后是参考区间，末尾可能有异常标记
    String unit = cols[valueIdx + 1];
    String refRange = '';
    String flag = '';

    if (cols.length > valueIdx + 2) {
      refRange = cols[valueIdx + 2];
    }
    if (cols.length > valueIdx + 3) {
      flag = _normalizeFlag(cols[valueIdx + 3]);
    }
    // 有时标记混在参考区间里（如 "0.45–1.70 ↑"），先从 refRange 剥离
    if (refRange.contains('↑') ||
        refRange.contains('↓') ||
        refRange.contains('偏高') ||
        refRange.contains('偏低')) {
      final stripped = _stripFlag(refRange);
      if (flag.isEmpty) flag = _extractFlag(refRange);
      refRange = stripped;
    }
    // 有时标记混在单位里（如 "mmHg 偏高"）
    if (unit.contains('偏高') ||
        unit.contains('偏低') ||
        unit.contains('↑') ||
        unit.contains('↓')) {
      if (flag.isEmpty) flag = _extractFlag(unit);
      unit = _stripFlag(unit);
    }
    if (flag.isEmpty) flag = _extractFlag(t); // 整行兜底

    // 血压如果 name 含"血压"且未单独标 ↑↓，按数值判断
    if (isCompound && flag.isEmpty) {
      final parts = rawValue
          .split('/')
          .map((s) => double.tryParse(s) ?? 0)
          .toList();
      if (parts.length == 2 && (parts[0] >= 140 || parts[1] >= 90)) {
        flag = '↑';
      }
    }

    return ReportItem(
      name: name,
      value: value,
      unit: unit,
      refRange: refRange,
      flag: flag,
      displayValue: isCompound ? rawValue : null,
    );
  }

  static String _stripFlag(String s) {
    return s
        .replaceAll('↑', '')
        .replaceAll('↓', '')
        .replaceAll('偏高', '')
        .replaceAll('偏低', '')
        .trim();
  }

  static String _normalizeFlag(String s) {
    final t = s.trim();
    if (t == '↑' || t.contains('↑')) return '↑';
    if (t == '↓' || t.contains('↓')) return '↓';
    if (t.contains('偏高')) return '↑';
    if (t.contains('偏低')) return '↓';
    return '';
  }

  static String _extractFlag(String s) {
    if (s.contains('↑')) return '↑';
    if (s.contains('↓')) return '↓';
    if (s.contains('偏高')) return '↑';
    if (s.contains('偏低')) return '↓';
    return '';
  }
}

/// 演示用：内置虚构体检报告（来自 测试数据/虚构体检报告_演示用.txt）
class DemoReport {
  static const String text = '''雪宝医生测试用体检报告（虚构数据，仅用于功能演示）

受检者：张先生
年龄：42岁
采样条件：空腹
日期：2026-07-11

项目                    结果        单位       参考区间
白细胞计数 WBC           6.2        ×10^9/L   3.5–9.5
血红蛋白 HGB             128        g/L       130–175   ↓
血小板 PLT               230        ×10^9/L   125–350
丙氨酸氨基转移酶 ALT     62         U/L       9–50      ↑
肌酐 CREA                88         μmol/L    57–111
空腹血糖 GLU             6.3        mmol/L    3.9–6.1   ↑
甘油三酯 TG              2.10       mmol/L    0.45–1.70 ↑
收缩压/舒张压            146/92     mmHg      报告标记偏高''';
}
