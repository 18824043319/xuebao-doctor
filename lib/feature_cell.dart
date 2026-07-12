// 微信风格功能分区组件
// FeatureGroup：白色卡片容器，承载一组 FeatureCell
// FeatureCell：图标 + 标题 + 副标题 + 右箭头，点击跳转
// 用法统一各 Tab 的功能入口样式，保持简洁清晰

import 'package:flutter/material.dart';

/// 一个功能分区（白色圆角卡片，内含多个 Cell）
class FeatureGroup extends StatelessWidget {
  final String? title; // 分区标题（可选）
  final List<Widget> children;
  final EdgeInsets margin;
  const FeatureGroup({
    super.key,
    this.title,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6, top: 8),
            child: Text(
              title!,
              style: const TextStyle(fontSize: 12, color: Color(0xFF9AA5B5), fontWeight: FontWeight.w600),
            ),
          ),
        Container(
          margin: margin,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1)
                  const Divider(height: 1, indent: 56, color: Color(0xFFF0F2F5)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// 单个功能项（微信风格 cell）
class FeatureCell extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Widget? trailing; // 自定义右侧（默认箭头）
  const FeatureCell({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: const TextStyle(fontSize: 11, color: Color(0xFF9AA5B5))),
      trailing: trailing ?? const Icon(Icons.chevron_right, size: 18, color: Color(0xFFB5BCC8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
    );
  }
}
