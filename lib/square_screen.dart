// 健康社交广场页（Demo 可交互版）
// 动态流 + 点赞/评论交互 + 打卡排行榜 + 真实配图
// 静态数据；点赞可交互切换

import 'package:flutter/material.dart';
import 'profile_screen.dart';

class _Post {
  final String author;
  final Color avatarColor;
  final String avatarText;
  final String time;
  final String content;
  final String? imageUrl; // 真实配图（SDXL 文生图）
  final String? imageLabel; // 无图时色块占位
  final Color imageColor;
  int likes;
  final int comments;
  bool liked;
  _Post(
    this.author,
    this.avatarColor,
    this.avatarText,
    this.time,
    this.content,
    this.likes,
    this.comments,
    this.liked, {
    this.imageUrl,
    this.imageLabel,
    this.imageColor = const Color(0xFFEAF1FF),
  });
}

class _Ranker {
  final String name;
  final Color color;
  final String avatar;
  final int steps;
  final int days;
  const _Ranker(this.name, this.color, this.avatar, this.steps, this.days);
}

class SquareScreen extends StatefulWidget {
  const SquareScreen({super.key});

  @override
  State<SquareScreen> createState() => _SquareScreenState();
}

class _SquareScreenState extends State<SquareScreen> {
  final _posts = <_Post>[
    _Post(
      '健康达人·李姐',
      const Color(0xFFE5484D),
      '李',
      '10分钟前',
      '今天带爸爸复查了血压，医生夸我们记录得很规律。坚持家庭自测，真的很重要！💪',
      24,
      5,
      false,
      imageUrl:
          'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=blood%20pressure%20monitor%20device%20on%20wooden%20table%20soft%20morning%20light%20clean%20medical%20lifestyle%20photo&image_size=landscape_4_3',
      imageLabel: '家庭血压记录',
      imageColor: const Color(0xFFEAF1FF),
    ),
    _Post(
      '跑步老王',
      const Color(0xFF22C55E),
      '王',
      '32分钟前',
      '晨跑 5 公里完成，连续打卡 28 天 ✅ 血压也从 142 降到 128，运动真是最好的药。',
      58,
      12,
      false,
      imageUrl:
          'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=running%20shoes%20on%20park%20trail%20sunrise%20morning%20jogging%20fitness%20lifestyle%20photo&image_size=landscape_4_3',
    ),
    _Post(
      '营养师小张',
      const Color(0xFF8A5A00),
      '张',
      '1小时前',
      '给家里老人做低盐低脂餐的一周食谱：杂粮粥+清蒸鱼+凉拌菠菜，简单又健康。需要食谱的评论区扣 1。',
      36,
      18,
      false,
      imageUrl:
          'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=healthy%20low%20salt%20chinese%20meal%20steamed%20fish%20vegetables%20porridge%20on%20table%20top%20view%20food%20photography&image_size=landscape_4_3',
    ),
    _Post(
      '糖友家属',
      const Color(0xFF7C4DFF),
      '糖',
      '2小时前',
      '爷爷的糖化血红蛋白从 6.8 降到 6.2 了！三个月的饮食调整+每日散步见效，感谢雪宝医生的方案。',
      42,
      9,
      false,
      imageUrl:
          'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image?prompt=elderly%20man%20walking%20in%20park%20healthy%20lifestyle%20warm%20sunlight%20family%20care%20photo&image_size=landscape_4_3',
    ),
  ];

  final _rankers = const <_Ranker>[
    _Ranker('跑步老王', Color(0xFF22C55E), '王', 28450, 28),
    _Ranker('健康达人·李姐', Color(0xFFE5484D), '李', 22130, 25),
    _Ranker(' walker 陈', Color(0xFF2E7CF6), '陈', 19870, 22),
    _Ranker('糖友家属', Color(0xFF7C4DFF), '糖', 17640, 20),
    _Ranker('我', Color(0xFFE08E00), '我', 15400, 18),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8, top: 6, bottom: 6),
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF5B35E0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 18),
            ),
          ),
        ),
        title: const Text(
          '健康广场',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // 打卡排行榜卡
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E7CF6), Color(0xFF7C4DFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      color: Colors.white,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '本周健康打卡榜',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '更新于今日',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._rankers.asMap().entries.map((e) {
                  final i = e.key;
                  final r = e.value;
                  final medal = i == 0
                      ? '🥇'
                      : (i == 1 ? '🥈' : (i == 2 ? '🥉' : '${i + 1}'));
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 22,
                          child: Text(
                            medal,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        CircleAvatar(
                          radius: 11,
                          backgroundColor: r.color,
                          child: Text(
                            r.avatar,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            r.name,
                            style: TextStyle(
                              fontSize: 12,
                              color: r.name == '我'
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.9),
                              fontWeight: r.name == '我'
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '${r.steps}步',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '连续${r.days}天',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 6),
                Text(
                  '坚持记录健康数据，提升全家健康粘性 👨‍👩‍👧‍👦',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 动态流
          ..._posts.map((p) => _postCard(p)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.public, size: 14, color: Color(0xFF2E7CF6)),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Demo 为本地数据；正式版将支持图文发布、关注粉丝、评论互动、三端同步。',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF2E7CF6),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toastPublish,
        backgroundColor: const Color(0xFF2E7CF6),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit, size: 18),
        label: const Text('发布', style: TextStyle(fontSize: 13)),
      ),
    );
  }

  Widget _postCard(_Post p) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: p.avatarColor,
                child: Text(
                  p.avatarText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.author,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      p.time,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF9AA5B5),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.more_horiz, size: 16, color: Color(0xFFB5BCC8)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            p.content,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.6,
              color: Color(0xFF1F2733),
            ),
          ),
          if (p.imageUrl != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                p.imageUrl!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    height: 160,
                    width: double.infinity,
                    color: p.imageColor,
                    child: Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            p.avatarColor,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stack) => Container(
                  height: 160,
                  width: double.infinity,
                  color: p.imageColor,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.broken_image_outlined,
                          size: 28,
                          color: p.avatarColor.withValues(alpha: 0.6),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '图片加载失败',
                          style: TextStyle(
                            fontSize: 11,
                            color: p.avatarColor.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ] else if (p.imageLabel != null) ...[
            const SizedBox(height: 8),
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: p.imageColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_outlined,
                      size: 28,
                      color: p.avatarColor.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.imageLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        color: p.avatarColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    p.liked = !p.liked;
                    p.likes += p.liked ? 1 : -1;
                  });
                },
                child: Row(
                  children: [
                    Icon(
                      p.liked ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: p.liked
                          ? const Color(0xFFE5484D)
                          : const Color(0xFF9AA5B5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${p.likes}',
                      style: TextStyle(
                        fontSize: 12,
                        color: p.liked
                            ? const Color(0xFFE5484D)
                            : const Color(0xFF6B7685),
                        fontWeight: p.liked ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              const Icon(
                Icons.chat_bubble_outline,
                size: 16,
                color: Color(0xFF9AA5B5),
              ),
              const SizedBox(width: 4),
              Text(
                '${p.comments}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7685)),
              ),
              const Spacer(),
              const Icon(
                Icons.share_outlined,
                size: 16,
                color: Color(0xFF9AA5B5),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _toastPublish() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo 阶段暂未开放发布，正式版支持图文/运动/养生动态发布'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
