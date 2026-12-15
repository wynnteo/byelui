import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../i18n/s.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final _data = DataService();

  static const _methods = [
    PaymentMethod.cash,
    PaymentMethod.eWallet,
    PaymentMethod.bankTransfer,
    PaymentMethod.other,
  ];

  Future<void> _editMethod(PaymentMethod method) async {
    final controller = TextEditingController(text: _data.paymentMethodLabel(method));
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.primaryCharcoal,
        title: Text(S.isChinese ? '编辑付款方式' : 'Edit payment method', style: AppTheme.headingSmall),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          style: AppTheme.bodyLarge,
          decoration: InputDecoration(
            labelText: S.isChinese ? '显示名称' : 'Display name',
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
    if (updated == null || updated.trim().isEmpty) return;
    await _data.setPaymentMethodLabel(method, updated);
    if (mounted) setState(() {});
  }

  Future<void> _resetMethod(PaymentMethod method) async {
    await _data.resetPaymentMethodLabel(method);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryCharcoal,
      appBar: AppBar(
        title: Text(S.isChinese ? '付款方式' : 'Payment methods'),
        backgroundColor: AppTheme.primaryCharcoal,
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            itemCount: _methods.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final method = _methods[index];
              final label = _data.paymentMethodLabel(method);
              final defaultLabel = _data.paymentMethodDefaultLabel(method);
              final isCustomized = label != defaultLabel;
              return GlassCard(
                child: Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined, color: AppTheme.accentAmber),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: AppTheme.bodyLarge),
                          if (isCustomized)
                            Text(
                              S.isChinese ? '默认：$defaultLabel' : 'Default: $defaultLabel',
                              style: AppTheme.caption,
                            ),
                        ],
                      ),
                    ),
                    if (isCustomized)
                      IconButton(
                        tooltip: S.isChinese ? '恢复默认' : 'Reset to default',
                        icon: Icon(Icons.restart_alt, color: AppTheme.textSecondary),
                        onPressed: () => _resetMethod(method),
                      ),
                    IconButton(
                      tooltip: S.t.edit,
                      icon: Icon(Icons.edit_outlined, color: AppTheme.textSecondary),
                      onPressed: () => _editMethod(method),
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
