// 家族群页（微信风格：群聊列表 → 聊天详情页）
// 多群聊切换 + AI主动问诊 + 家人互相提问 + 投票

import 'package:flutter/material.dart';
import 'app_bus.dart';
import 'member_manage_screen.dart';

class _Member {
  final String name;
  final Color color;
  final String role;
  final String? avatar;
  const _Member(this.name, this.color, this.role, [this.avatar]);
}

class _ChatMsg {
  final String? from;
  final Color? color;
  final String text;
  final String time;
  final bool me;
  final SharedMsg? card;
  final _Poll? poll;
  const _ChatMsg({
    this.from,
    this.color,
    required this.text,
    required this.time,
    this.me = false,
    this.card,
    this.poll,
  });
}

class _Poll {
  final String question;
  final List<String> options;
  int? selected;
  final List<int> votes;
  _Poll(this.question, this.options, {this.selected, required this.votes});
}

class _Group {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final List<_Member> members;
  final List<_ChatMsg> msgs;
  final String announce;
  int unread;
  _Group(this.id, this.name, this.icon, this.color, this.members, this.msgs, this.announce, {this.unread = 0});
}

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late final List<_Group> _groups;

  @override
  void initState() {
    super.initState();
    _groups = _initGroups();
    _consumePending();
    AppBus.instance.addListener(_onBus);
  }

  List<_Group> _initGroups() {
    return [
      _Group('family', '相亲相爱一家人', Icons.family_restroom, const Color(0xFF2E7CF6), [
        const _Member('爸爸', Color(0xFF2E7CF6), '管理员', '爸'),
        const _Member('妈妈', Color(0xFFE5484D), '管理员', '妈'),
        const _Member('爷爷', Color(0xFF8A5A00), '普通成员', '爷'),
        const _Member('奶奶', Color(0xFF22C55E), '普通成员', '奶'),
        const _Member('我', Color(0xFF7C4DFF), '普通成员', '我'),
      ], _familyMsgs, '本周日全家一起去社区医院做血压、血糖复查'),
      _Group('grandpa', '爷爷健康守护', Icons.elderly, const Color(0xFFE08E00), [
        const _Member('爷爷', Color(0xFF8A5A00), '普通成员', '爷'),
        const _Member('爸爸', Color(0xFF2E7CF6), '管理员', '爸'),
        const _Member('妈妈', Color(0xFFE5484D), '管理员', '妈'),
      ], _grandpaMsgs, '爷爷血压波动较大，本周每日早晚各测一次'),
      _Group('bp', '爸爸血压管理', Icons.favorite, const Color(0xFFE5484D), [
        const _Member('爸爸', Color(0xFF2E7CF6), '普通成员', '爸'),
        const _Member('妈妈', Color(0xFFE5484D), '管理员', '妈'),
        const _Member('雪宝医生', Color(0xFF22C55E), 'AI助手', '雪'),
      ], _bpMsgs, '爸爸降压药调整为缬沙坦80mg，晨起空腹'),
      _Group('square', '广场健康打卡群', Icons.public, const Color(0xFF22C55E), [
        const _Member('跑步老王', Color(0xFF22C55E), '普通成员', '王'),
        const _Member('健康达人·李姐', Color(0xFFE5484D), '普通成员', '李'),
        const _Member('营养师小张', Color(0xFF8A5A00), '普通成员', '张'),
        const _Member('我', Color(0xFF7C4DFF), '普通成员', '我'),
      ], _squareMsgs, '本周打卡主题"控压运动"，欢迎参与！'),
      _Group('doctor', '李医生在线问诊群', Icons.medical_services, const Color(0xFF168A5B), [
        const _Member('李明医生', Color(0xFF168A5B), '医生', '医'),
        const _Member('爸爸', Color(0xFF2E7CF6), '普通成员', '爸'),
        const _Member('妈妈', Color(0xFFE5484D), '普通成员', '妈'),
        const _Member('爷爷', Color(0xFF8A5A00), '普通成员', '爷'),
        const _Member('我', Color(0xFF7C4DFF), '普通成员', '我'),
      ], _doctorMsgs, '李明医生 · 心血管内科 · 周一至周五 9:00-17:00 在线'),
    ];
  }

  static final _familyMsgs = <_ChatMsg>[
    const _ChatMsg(from: '爸爸', color: Color(0xFF2E7CF6), text: '今天早上测了血压 146/92，雪宝医生说偏高，大家记得关注血压。', time: '08:32'),
    const _ChatMsg(from: '妈妈', color: Color(0xFFE5484D), text: '收到，你少喝酒、少盐，我晚上煮点杂粮粥。', time: '08:35'),
    const _ChatMsg(from: '奶奶', color: Color(0xFF22C55E), text: '我今天打了亲情卡，走了 6000 步 ✅', time: '09:10'),
    const _ChatMsg(from: '爷爷', color: Color(0xFF8A5A00), text: '空腹血糖 6.3，问诊助手提示需要持续观察，下周复查。', time: '09:18'),
    const _ChatMsg(from: '我', color: Color(0xFF7C4DFF), text: '收到，我周末带爷爷去医院复查。', time: '09:30', me: true),
  ];

  static final _grandpaMsgs = <_ChatMsg>[
    const _ChatMsg(from: '爷爷', color: Color(0xFF8A5A00), text: '今天感觉有点头晕，量了血压 150/95。', time: '07:45'),
    const _ChatMsg(from: '爸爸', color: Color(0xFF2E7CF6), text: '爷爷别动，我马上过来带你去医院。', time: '07:46'),
    const _ChatMsg(from: '雪宝医生', color: Color(0xFF22C55E), text: '👨‍⚕️ 爷爷今早血压偏高（150/95），建议：\n1. 静坐休息10分钟后再测一次\n2. 若仍≥160/100请立即就医\n3. 记录今日症状供医生参考', time: '07:47'),
    const _ChatMsg(from: '妈妈', color: Color(0xFFE5484D), text: '爷爷降压药今早吃了吗？', time: '07:50'),
    const _ChatMsg(from: '爷爷', color: Color(0xFF8A5A00), text: '吃了，7点吃的缬沙坦。', time: '07:52'),
  ];

  static final _bpMsgs = <_ChatMsg>[
    const _ChatMsg(from: '雪宝医生', color: Color(0xFF22C55E), text: '👨‍⚕️ 今日健康打卡提醒：\n爸爸，请记得测量并记录今日血压数据。连续监测有助于评估降压药效果。', time: '08:00'),
    const _ChatMsg(from: '爸爸', color: Color(0xFF2E7CF6), text: '今早 138/86，比上周降了一些。', time: '08:20'),
    const _ChatMsg(from: '雪宝医生', color: Color(0xFF22C55E), text: '✅ 血压有下降趋势，继续坚持：\n• 按时服药（缬沙坦 80mg 晨起空腹）\n• 低盐饮食（每日盐<5g）\n• 每日快走30分钟\n下周复查时可向医生展示趋势图。', time: '08:21'),
    const _ChatMsg(from: '妈妈', color: Color(0xFFE5484D), text: '饮食我在控制，今晚做芹菜炒瘦肉。', time: '08:25'),
  ];

  static final _squareMsgs = <_ChatMsg>[
    const _ChatMsg(from: '跑步老王', color: Color(0xFF22C55E), text: '早上好！今天打卡晨跑5公里 ✅', time: '06:30'),
    const _ChatMsg(from: '健康达人·李姐', color: Color(0xFFE5484D), text: '我也打卡了，今天带爸爸复查血压。', time: '08:00'),
    const _ChatMsg(from: '营养师小张', color: Color(0xFF8A5A00), text: '分享今日低盐食谱：杂粮粥+清蒸鱼+凉拌菠菜 🥗', time: '09:15'),
    const _ChatMsg(from: '我', color: Color(0xFF7C4DFF), text: '今天步数5400，继续加油！', time: '10:00', me: true),
  ];

  static final _doctorMsgs = <_ChatMsg>[
    const _ChatMsg(from: '李明医生', color: Color(0xFF168A5B), text: '👨‍⚕️ 各位家属好，我是李明医生，心血管内科主治医师。本周起我会在群里关注张爸爸和张爷爷的健康数据，有问题随时问我。', time: '09:00'),
    const _ChatMsg(from: '爸爸', color: Color(0xFF2E7CF6), text: '李医生好！我今早血压146/92，比上周高了一些，还有点头晕。', time: '09:05'),
    const _ChatMsg(from: '李明医生', color: Color(0xFF168A5B), text: '收到。爸爸，服药了吗？几点服的？头晕是持续还是间歇？', time: '09:06'),
    const _ChatMsg(from: '爸爸', color: Color(0xFF2E7CF6), text: '7点空腹吃的缬沙坦80mg。头晕是间歇性的，上午明显。', time: '09:08'),
    const _ChatMsg(from: '李明医生', color: Color(0xFF168A5B), text: '👨‍⚕️ 了解。初步判断：\n1. 血压偏高与头晕相关，需加强监测\n2. 继续当前用药方案，2周后复查\n3. 建议每日早晚各测一次血压并记录\n4. 若头晕加重或血压≥160/100，立即就医', time: '09:10'),
    const _ChatMsg(from: '妈妈', color: Color(0xFFE5484D), text: '好的李医生，我会监督他按时吃药和测血压。饮食我也在控制低盐。', time: '09:12'),
    const _ChatMsg(from: '爷爷', color: Color(0xFF8A5A00), text: '李医生，我空腹血糖6.3，需要调整用药吗？', time: '09:15'),
    const _ChatMsg(from: '李明医生', color: Color(0xFF168A5B), text: '👨‍⚕️ 爷爷，空腹6.3在边缘区间，暂不调整二甲双胍方案。下周复查糖化血红蛋白，若≥6.5%再考虑调整。近期注意控制主食量，增加绿叶蔬菜。', time: '09:17'),
    const _ChatMsg(from: '我', color: Color(0xFF7C4DFF), text: '谢谢李医生，我周末带爷爷去医院复查。', time: '09:20', me: true),
    const _ChatMsg(from: '李明医生', color: Color(0xFF168A5B), text: '👨‍⚕️ 好的。复查时记得带上近期血压和血糖记录，方便评估。有问题随时在群里@我。', time: '09:22'),
  ];

  @override
  void dispose() {
    AppBus.instance.removeListener(_onBus);
    super.dispose();
  }

  void _onBus() {
    _consumePending();
  }

  void _consumePending() {
    final pending = AppBus.instance.pendingFamily;
    if (pending.isEmpty) return;
    setState(() {
      final g = _groups.first;
      for (final m in pending) {
        g.msgs.add(_ChatMsg(text: '', time: _now(), card: m));
      }
      g.unread++;
    });
    AppBus.instance.consumeFamilyPending();
  }

  String _now() {
    final d = DateTime.now();
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  void _enterGroup(_Group g) {
    setState(() => g.unread = 0);
    Navigator.push(context, MaterialPageRoute(builder: (_) => _ChatPage(group: g)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      appBar: AppBar(
        title: const Text('家族群', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          ListenableBuilder(
            listenable: AppBus.instance,
            builder: (_, _) {
              final admin = AppBus.instance.role.isAdmin;
              return TextButton.icon(
                onPressed: () => AppBus.instance.switchRole(admin ? UserRole.member : UserRole.admin),
                icon: Icon(admin ? Icons.admin_panel_settings : Icons.person_outline, color: Colors.white, size: 16),
                label: Text(admin ? '管理员' : '普通成员', style: const TextStyle(color: Colors.white, fontSize: 12)),
                style: TextButton.styleFrom(
                  backgroundColor: admin ? Colors.white.withValues(alpha: 0.2) : Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.people_alt_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MemberManageScreen())),
            tooltip: '成员管理',
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: _groups.length,
        separatorBuilder: (_, _) => const Divider(height: 1, indent: 72, color: Color(0xFFE5E5E5)),
        itemBuilder: (_, i) => _groupTile(_groups[i]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _toast('正式版支持创建新群聊'),
        backgroundColor: const Color(0xFF2E7CF6),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ============ 群聊列表项（微信风格）============
  Widget _groupTile(_Group g) {
    final lastMsg = g.msgs.isNotEmpty ? g.msgs.last : null;
    String lastText;
    if (lastMsg == null) {
      lastText = '暂无消息';
    } else if (lastMsg.card != null) {
      lastText = '[${lastMsg.card!.title}]';
    } else if (lastMsg.poll != null) {
      lastText = '[投票] ${lastMsg.poll!.question}';
    } else {
      lastText = lastMsg.me ? '我: ${lastMsg.text}' : '${lastMsg.from}: ${lastMsg.text}';
    }
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => _enterGroup(g),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              // 群头像
              Stack(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(color: g.color, borderRadius: BorderRadius.circular(8)),
                    child: Icon(g.icon, color: Colors.white, size: 24),
                  ),
                  if (g.unread > 0)
                    Positioned(
                      right: -2, top: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(color: const Color(0xFFE5484D), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 1.5)),
                        child: Text('${g.unread}', style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              // 群名 + 最后消息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(g.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1F2733)), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Text(g.msgs.isNotEmpty ? g.msgs.last.time : '', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(lastText, style: const TextStyle(fontSize: 12, color: Color(0xFF9AA5B5)), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2), behavior: SnackBarBehavior.floating));
  }
}

// ============ 聊天详情页 ============
class _ChatPage extends StatefulWidget {
  final _Group group;
  const _ChatPage({required this.group});

  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final _ctl = TextEditingController();
  final _scroll = ScrollController();
  bool _checkedIn = false;

  @override
  void dispose() {
    _ctl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _after() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
      }
    });
  }

  String _now() {
    final d = DateTime.now();
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  void _send() {
    final t = _ctl.text.trim();
    if (t.isEmpty) return;
    setState(() {
      widget.group.msgs.add(_ChatMsg(from: '我', color: const Color(0xFF7C4DFF), text: t, time: _now(), me: true));
    });
    _ctl.clear();
    _after();
  }

  void _checkIn() {
    if (_checkedIn) return;
    setState(() {
      _checkedIn = true;
      widget.group.msgs.add(_ChatMsg(from: '我', color: const Color(0xFF7C4DFF), text: '完成今日亲情打卡 ✅（步数 5400）', time: _now(), me: true));
    });
    _after();
  }

  // ============ 快捷提问 ============
  void _showQuickQuestions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(padding: EdgeInsets.all(14), child: Text('快捷提问 · 健康互动', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            const Divider(height: 1),
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              childAspectRatio: 1.0,
              padding: const EdgeInsets.all(12),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _quickItem(Icons.medication, '提醒吃药', '该吃药啦，别忘了 💊', const Color(0xFFE08E00)),
                _quickItem(Icons.local_hospital, '约复查', '下周谁陪爷爷去医院复查？', const Color(0xFF2E7CF6)),
                _quickItem(Icons.favorite, '问候健康', '今天大家身体感觉怎么样？', const Color(0xFFE5484D)),
                _quickItem(Icons.directions_walk, '打卡挑战', '本周步数挑战，谁来PK？🏆', const Color(0xFF22C55E)),
                _quickItem(Icons.restaurant, '饮食建议', '今晚做什么低盐低脂餐？', const Color(0xFF8A5A00)),
                _quickItem(Icons.poll, '发起投票', '发起一个健康投票', const Color(0xFF7C4DFF)),
              ],
            ),
            const Padding(padding: EdgeInsets.all(10), child: Text('点击发送到群聊，家人会自动回复', style: TextStyle(fontSize: 11, color: Color(0xFF9AA5B5)), textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }

  Widget _quickItem(IconData icon, String title, String msg, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        if (title == '发起投票') {
          _showPollPicker();
        } else {
          _sendQuickQuestion(msg);
        }
      },
      child: Container(
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 24, color: color),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }

  void _sendQuickQuestion(String msg) {
    setState(() {
      widget.group.msgs.add(_ChatMsg(from: '我', color: const Color(0xFF7C4DFF), text: msg, time: _now(), me: true));
    });
    _after();
    Future.delayed(const Duration(milliseconds: 800), () {
      final responder = widget.group.members.where((m) => m.name != '我' && m.name != '雪宝医生').toList();
      if (responder.isEmpty) return;
      final r = responder[DateTime.now().millisecond % responder.length];
      final reply = _mockReply(msg);
      setState(() {
        widget.group.msgs.add(_ChatMsg(from: r.name, color: r.color, text: reply, time: _now()));
      });
      _after();
    });
  }

  String _mockReply(String question) {
    if (question.contains('吃药')) return '收到，我刚吃完药了 💊';
    if (question.contains('复查')) return '我陪爷爷去，周六上午有空。';
    if (question.contains('身体感觉')) return '我今天感觉不错，早上散步了半小时。';
    if (question.contains('步数') || question.contains('PK')) return '我来！今天已经 8000 步了 🏃';
    if (question.contains('饮食') || question.contains('低盐')) return '今晚做清蒸鱼配杂粮粥，低盐版。';
    return '收到，我会关注的 👍';
  }

  // ============ 家人互问投票 ============
  void _showPollPicker() {
    final polls = [
      _Poll('今天爷爷吃药了吗？', ['已服', '未服', '不确定'], votes: [1, 0, 0]),
      _Poll('本周家庭复查时间？', ['周六上午', '周日下午', '工作日去'], votes: [2, 1, 0]),
      _Poll('今晚谁做饭？', ['妈妈', '爸爸', '点外卖'], votes: [0, 0, 0]),
      _Poll('周末家庭活动？', ['公园散步', '去医院复查', '在家休息'], votes: [1, 1, 0]),
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(padding: EdgeInsets.all(14), child: Text('选择投票问题', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
            const Divider(height: 1),
            ...polls.map((p) => ListTile(
              leading: const Icon(Icons.poll, color: Color(0xFF7C4DFF), size: 20),
              title: Text(p.question, style: const TextStyle(fontSize: 13)),
              subtitle: Text('${p.options.length} 个选项', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
              onTap: () {
                Navigator.pop(context);
                _sendPoll(p);
              },
            )),
          ],
        ),
      ),
    );
  }

  void _sendPoll(_Poll poll) {
    setState(() {
      widget.group.msgs.add(_ChatMsg(from: '我', color: const Color(0xFF7C4DFF), text: poll.question, time: _now(), me: true, poll: poll));
    });
    _after();
    Future.delayed(const Duration(milliseconds: 1200), () {
      final responders = widget.group.members.where((m) => m.name != '我' && m.name != '雪宝医生').toList();
      if (responders.isEmpty) return;
      setState(() {
        final r = responders[DateTime.now().millisecond % responders.length];
        final optIdx = DateTime.now().second % poll.options.length;
        poll.votes[optIdx]++;
        widget.group.msgs.add(_ChatMsg(from: r.name, color: r.color, text: '我选：${poll.options[optIdx]}', time: _now()));
      });
      _after();
    });
  }

  void _votePoll(_Poll poll, int idx) {
    setState(() {
      if (poll.selected != null) poll.votes[poll.selected!]--;
      poll.selected = idx;
      poll.votes[idx]++;
    });
  }

  // ============ AI 主动问诊 ============
  void _triggerAiCheck() {
    final questions = [
      '👨‍⚕️ 爸爸，今天早上测量血压了吗？请回复数值（如 130/85）',
      '👨‍⚕️ 爷爷，今天有没有头晕、乏力等不适？回复"正常"或描述症状',
      '👨‍⚕️ 今日服药提醒：请确认以下药品已服用\n• 爷爷：二甲双胍 0.5g（早、晚）\n• 爸爸：缬沙坦 80mg（晨起）\n• 奶奶：钙片 1片（睡前）',
      '👨‍⚕️ 本周复查提醒：爷爷血糖复查、爸爸血压复查，请确认是否已预约',
    ];
    final q = questions[DateTime.now().millisecond % questions.length];
    setState(() {
      widget.group.msgs.add(_ChatMsg(from: '雪宝医生', color: const Color(0xFF22C55E), text: q, time: _now()));
    });
    _after();
    Future.delayed(const Duration(milliseconds: 1000), () {
      final responders = widget.group.members.where((m) => m.name != '我' && m.name != '雪宝医生').toList();
      if (responders.isEmpty) return;
      final r = responders[DateTime.now().millisecond % responders.length];
      String reply;
      if (q.contains('血压')) reply = '今早 138/86，比上周降了。';
      else if (q.contains('头晕')) reply = '今天没头晕，感觉还行。';
      else if (q.contains('服药')) reply = '爷爷和爸爸都吃了，奶奶睡前那顿还没到。';
      else if (q.contains('复查')) reply = '已约周六上午社区医院。';
      else reply = '收到，已关注。';
      setState(() {
        widget.group.msgs.add(_ChatMsg(from: r.name, color: r.color, text: reply, time: _now()));
      });
      _after();
    });
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.group;
    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(g.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            Text('${g.members.length} 人', style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        backgroundColor: g.color,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        actions: [
          IconButton(icon: const Icon(Icons.smart_toy_outlined, size: 20), onPressed: _triggerAiCheck, tooltip: 'AI健康问诊'),
          IconButton(icon: const Icon(Icons.more_horiz), onPressed: () => _showGroupInfo(g), tooltip: '群信息'),
        ],
      ),
      body: Column(
        children: [
          // 群公告
          Container(
            width: double.infinity,
            color: const Color(0xFFFFF4E5),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(children: [
              const Icon(Icons.campaign_outlined, size: 16, color: Color(0xFFE08E00)),
              const SizedBox(width: 6),
              Expanded(child: Text('公告：${g.announce}', style: const TextStyle(fontSize: 12, color: Color(0xFF8A5A00), height: 1.4), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
          ),
          // 消息列表
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              itemCount: g.msgs.length,
              itemBuilder: (_, i) {
                final m = g.msgs[i];
                if (m.card != null) return _cardBubble(m.card!);
                if (m.poll != null) return _pollBubble(m, m.poll!);
                return _bubble(m);
              },
            ),
          ),
          if (_checkedIn)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFFE8F8EE), borderRadius: BorderRadius.circular(8)),
              child: const Row(children: [
                Icon(Icons.check_circle, size: 14, color: Color(0xFF22C55E)),
                SizedBox(width: 6),
                Text('今日已打卡 · 感谢陪伴家人', style: TextStyle(fontSize: 12, color: Color(0xFF1A7E3D))),
              ]),
            ),
          // 输入栏
          Container(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 8),
            decoration: const BoxDecoration(color: Color(0xFFF7F7F7), border: Border(top: BorderSide(color: Color(0xFFD9D9D9)))),
            child: Row(children: [
              IconButton(onPressed: _showQuickQuestions, icon: const Icon(Icons.add_circle, color: Color(0xFF2E7CF6), size: 26), tooltip: '快捷提问'),
              if (!_checkedIn)
                IconButton(onPressed: _checkIn, icon: const Icon(Icons.favorite_border, color: Color(0xFFE5484D), size: 24), tooltip: '亲情打卡'),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                  child: TextField(
                    controller: _ctl,
                    decoration: const InputDecoration(
                      hintText: '对家人说点什么…',
                      hintStyle: TextStyle(color: Color(0xFF9AA5B5), fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      isDense: true,
                    ),
                    style: const TextStyle(fontSize: 14),
                    onSubmitted: (_) => _send(),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(onPressed: _send, icon: const Icon(Icons.send, color: Color(0xFF2E7CF6), size: 24)),
            ]),
          ),
        ],
      ),
    );
  }

  void _showGroupInfo(_Group g) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        minChildSize: 0.3,
        expand: false,
        builder: (_, controller) => Column(children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 8), decoration: BoxDecoration(color: const Color(0xFFE6EAF0), borderRadius: BorderRadius.circular(2))),
          Padding(padding: const EdgeInsets.all(14), child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: g.color, borderRadius: BorderRadius.circular(8)), child: Icon(g.icon, color: Colors.white, size: 20)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(g.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text('${g.members.length} 位成员', style: const TextStyle(fontSize: 12, color: Color(0xFF9AA5B5))),
            ])),
          ])),
          const Divider(height: 1),
          Expanded(child: ListView.builder(
            controller: controller,
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: g.members.length,
            itemBuilder: (_, i) => ListTile(
              leading: CircleAvatar(backgroundColor: g.members[i].color, child: Text(g.members[i].avatar ?? g.members[i].name.characters.first, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
              title: Text(g.members[i].name, style: const TextStyle(fontSize: 14)),
              trailing: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: g.members[i].role == '管理员' ? const Color(0xFFEAF1FF) : (g.members[i].role == 'AI助手' ? const Color(0xFFE8F8EE) : const Color(0xFFF5F7FA)), borderRadius: BorderRadius.circular(4)), child: Text(g.members[i].role, style: TextStyle(fontSize: 10, color: g.members[i].role == '管理员' ? const Color(0xFF2E7CF6) : (g.members[i].role == 'AI助手' ? const Color(0xFF22C55E) : const Color(0xFF9AA5B5))))),
            ),
          )),
        ]),
      ),
    );
  }

  // ============ 消息气泡 ============
  Widget _bubble(_ChatMsg m) {
    final isMe = m.me;
    final isAi = m.from == '雪宝医生';
    final isDoctor = m.from != null && m.from!.contains('医生');
    final isSpecial = isAi || isDoctor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) _avatar(m.color!, isAi ? '雪' : (m.from!.characters.first), isAi),
          if (!isMe) const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 2),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(m.from!, style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
                      if (isAi) ...[
                        const SizedBox(width: 4),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0), decoration: BoxDecoration(color: const Color(0xFF22C55E), borderRadius: BorderRadius.circular(3)), child: const Text('AI', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700))),
                      ],
                      if (isDoctor) ...[
                        const SizedBox(width: 4),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0), decoration: BoxDecoration(color: const Color(0xFF168A5B), borderRadius: BorderRadius.circular(3)), child: const Text('医生', style: TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700))),
                      ],
                    ]),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7),
                  decoration: BoxDecoration(
                    color: isMe ? const Color(0xFF95EC69) : (isSpecial ? const Color(0xFFE8F8EE) : Colors.white),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(4),
                      topRight: const Radius.circular(4),
                      bottomLeft: Radius.circular(isMe ? 4 : 0),
                      bottomRight: Radius.circular(isMe ? 0 : 4),
                    ),
                    border: isSpecial ? Border.all(color: (isDoctor ? const Color(0xFF168A5B) : const Color(0xFF22C55E)).withValues(alpha: 0.3)) : null,
                  ),
                  child: SelectableText(m.text, style: TextStyle(fontSize: 14, height: 1.5, color: isMe ? const Color(0xFF1F2733) : const Color(0xFF1F2733))),
                ),
              ],
            ),
          ),
          if (isMe) const SizedBox(width: 8),
          if (isMe) _avatar(const Color(0xFF7C4DFF), '我'),
        ],
      ),
    );
  }

  // ============ 投票卡片 ============
  Widget _pollBubble(_ChatMsg m, _Poll poll) {
    final total = poll.votes.fold(0, (a, b) => a + b);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _avatar(const Color(0xFF7C4DFF), '我'),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFD8C8FF))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: const BoxDecoration(color: Color(0xFFF3EDFF), borderRadius: BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(3))),
                    child: Row(children: [
                      const Icon(Icons.poll, size: 14, color: Color(0xFF7C4DFF)),
                      const SizedBox(width: 4),
                      const Text('家人投票', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF7C4DFF))),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(poll.question, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1F2733))),
                        const SizedBox(height: 8),
                        ...poll.options.asMap().entries.map((e) {
                          final i = e.key;
                          final opt = e.value;
                          final votes = poll.votes[i];
                          final pct = total > 0 ? (votes / total * 100).round() : 0;
                          final sel = poll.selected == i;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: GestureDetector(
                              onTap: () => _votePoll(poll, i),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                decoration: BoxDecoration(
                                  color: sel ? const Color(0xFFF3EDFF) : const Color(0xFFF5F7FA),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: sel ? const Color(0xFF7C4DFF) : Colors.transparent),
                                ),
                                child: Row(children: [
                                  Icon(sel ? Icons.check_circle : Icons.radio_button_unchecked, size: 16, color: sel ? const Color(0xFF7C4DFF) : const Color(0xFFB5BCC8)),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text(opt, style: TextStyle(fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.normal, color: const Color(0xFF1F2733)))),
                                  Text('$pct%', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
                                  const SizedBox(width: 4),
                                  Text('$votes票', style: const TextStyle(fontSize: 10, color: Color(0xFFB5BCC8))),
                                ]),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 4),
                        Text('共 $total 人参与', style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
                      ],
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

  /// 系统卡片气泡
  Widget _cardBubble(SharedMsg card) {
    final isAlert = card.type == SharedMsgType.healthAlert;
    final isReport = card.type == SharedMsgType.aiReport;
    final isWeekly = card.type == SharedMsgType.weeklyReport;
    final isConstitution = card.type == SharedMsgType.constitution;
    final isDoctorAdvice = card.type == SharedMsgType.doctorAdvice;
    final titleColor = isAlert ? const Color(0xFFE5484D) : (isReport ? const Color(0xFF2E7CF6) : (isWeekly ? const Color(0xFF168A5B) : (isConstitution ? const Color(0xFF7C4DFF) : (isDoctorAdvice ? const Color(0xFF168A5B) : const Color(0xFF8A5A00)))));
    final bg = isAlert ? const Color(0xFFFFF0F0) : (isReport ? const Color(0xFFEAF1FF) : (isWeekly ? const Color(0xFFE8F8EE) : (isConstitution ? const Color(0xFFF3EDFF) : (isDoctorAdvice ? const Color(0xFFE8F8EE) : const Color(0xFFFFF4E5)))));
    final borderColor = isAlert ? const Color(0xFFFFCDD2) : (isReport ? const Color(0xFFD6E4FF) : (isWeekly ? const Color(0xFFCBEFD8) : (isConstitution ? const Color(0xFFD8C8FF) : (isDoctorAdvice ? const Color(0xFFCBEFD8) : const Color(0xFFFFE0B2)))));
    final icon = isAlert ? Icons.warning_amber_rounded : (isReport ? Icons.smart_toy : (isWeekly ? Icons.insights_outlined : (isConstitution ? Icons.spa_outlined : (isDoctorAdvice ? Icons.medical_services : Icons.info_outline))));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _avatar(const Color(0xFF22C55E), '雪', true),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), border: Border.all(color: borderColor, width: 1)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(3))),
                    child: Row(children: [
                      Icon(icon, size: 14, color: titleColor),
                      const SizedBox(width: 4),
                      Expanded(child: Text(card.title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: titleColor))),
                      const Text('雪宝医生', style: TextStyle(fontSize: 10, color: Color(0xFF9AA5B5))),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.summary, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF1F2733))),
                        if (card.detail.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(card.detail, style: const TextStyle(fontSize: 11, height: 1.5, color: Color(0xFF6B7685))),
                        ],
                      ],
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

  Widget _avatar(Color c, String text, [bool isAi = false]) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: isAi ? const Color(0xFF22C55E) : c,
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}
