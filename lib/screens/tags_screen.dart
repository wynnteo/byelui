import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../i18n/s.dart';

class TagsScreen extends StatefulWidget {
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  final _data = DataService();

  Future<void> _editTag(String tag) async {
    final controller = TextEditingController(text: tag);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.primaryCharcoal,
        title: Text(S.isChinese ? '编辑标签' : 'Edit tag', style: AppTheme.headingSmall),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          style: AppTheme.bodyLarge,
          decoration: InputDecoration(
            labelText: S.isChinese ? '标签名称' : 'Tag name',
          ),
          onSubmitted: (value) => Navigator.pop(ctx, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(S.t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(S.t.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated == null) return;
    if (updated.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.isChinese ? '标签名称不能为空' : 'Tag name cannot be empty')),
        );
      }
      return;
    }
    await _data.renameTag(tag, updated);
    if (mounted) setState(() {});
  }

  Future<void> _deleteTag(String tag) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.primaryCharcoal,
        title: Text(S.isChinese ? '删除标签？' : 'Delete tag?', style: AppTheme.headingSmall),
        content: Text(
          S.isChinese
              ? '删除“$tag”会从所有交易和定期交易中移除这个标签。'
              : 'Remove “$tag” from all transactions and recurring transactions?',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.t.delete, style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _data.deleteTag(tag);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tags = _data.getAllTags();
    return Scaffold(
      backgroundColor: AppTheme.primaryCharcoal,
      appBar: AppBar(
        title: Text(S.isChinese ? '管理标签' : 'Manage tags'),
        backgroundColor: AppTheme.primaryCharcoal,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: tags.isEmpty
              ? Center(
                  child: Text(
                    S.isChinese ? '还没有标签' : 'No tags yet',
                    style: AppTheme.bodyMedium,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  itemCount: tags.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final tag = tags[index];
                    return GlassCard(
                      child: Row(
                        children: [
                          Icon(Icons.sell_outlined, color: AppTheme.accentAmber),
                          const SizedBox(width: 12),
                          Expanded(child: Text(tag, style: AppTheme.bodyLarge)),
                          IconButton(
                            tooltip: S.t.edit,
                            icon: Icon(Icons.edit_outlined, color: AppTheme.textSecondary),
                            onPressed: () => _editTag(tag),
                          ),
                          IconButton(
                            tooltip: S.t.delete,
                            icon: Icon(Icons.delete_outline, color: AppTheme.errorColor),
                            onPressed: () => _deleteTag(tag),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
