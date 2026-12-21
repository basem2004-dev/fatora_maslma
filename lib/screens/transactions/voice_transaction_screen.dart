import 'package:flutter/material.dart';

import '../../components/transaction/transaction_command_input.dart';
import '../../components/transaction/voice_indicator.dart';
import '../../components/transaction/voice_transaction_review.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/customer_model.dart';
import '../../models/transaction_type.dart';
import '../../models/voice_transaction.dart';

enum _Stage { listening, correction, review }

class VoiceTransactionScreen extends StatefulWidget {
  const VoiceTransactionScreen({
    super.key,
    required this.customer,
    required this.description,
  });

  final CustomerModel customer;
  final String description;

  @override
  State<VoiceTransactionScreen> createState() => _VoiceTransactionScreenState();
}

class _VoiceTransactionScreenState extends State<VoiceTransactionScreen> {
  _Stage _stage = _Stage.listening;
  final _scroll = ScrollController();
  late final TextEditingController _command;
  late final VoiceTransaction _draft;

  @override
  void initState() {
    super.initState();
    _draft = VoiceTransaction(
      customer: widget.customer,
      type: TransactionType.debt,
      amount: '120',
    );
    _command = TextEditingController(text: _example);
  }

  String get _example => '${widget.customer.name} دين ${_draft.amount} شيكل';

  void _showStage(_Stage stage) {
    FocusScope.of(context).unfocus();
    if (stage == _Stage.listening) _command.text = _example;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() => _stage = stage);
  }

  void _finish({required bool confirmed}) {
    Navigator.pop<VoiceResult>(
      context,
      VoiceResult(draft: _draft, confirmed: confirmed),
    );
  }

  @override
  void dispose() {
    _command.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reviewing = _stage == _Stage.review;
    final correcting = _stage == _Stage.correction;
    final listening = _stage == _Stage.listening;
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final muted = dark
        ? theme.colorScheme.onSurfaceVariant
        : AppColors.settledAmount;
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل بالصوت'),
        toolbarHeight: AppSpacing.appBarHeight,
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            reviewing ? 64 : 44,
            AppSpacing.pageHorizontal,
            24,
          ),
          child: reviewing
              ? VoiceTransactionReview(
                  draft: _draft,
                  transcript: _command.text.trim(),
                  description: widget.description,
                  onConfirm: () => _finish(confirmed: true),
                  onEdit: () => _finish(confirmed: false),
                  onRetry: () => _showStage(_Stage.listening),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      correcting ? 'راجع نص المعاملة' : 'معاينة التسجيل الصوتي',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.screenTitle,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'الميكروفون غير مفعّل في هذه المعاينة',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(color: muted),
                    ),
                    const SizedBox(height: 28),
                    if (correcting)
                      TransactionCommandInput(
                        controller: _command,

                        onReview: () => _showStage(_Stage.review),
                        onRetry: () => _showStage(_Stage.listening),
                      )
                    else ...[
                      VoiceIndicator(
                        listening: listening,
                        status: 'محاكاة الاستماع',
                      ),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: dark
                              ? theme.colorScheme.surface
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مثال على نص المعاملة',
                              style: AppTextStyles.navigationLabel.copyWith(
                                color: muted,
                              ),
                            ),
                            Text(_example, style: AppTextStyles.sectionTitle),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () => _showStage(_Stage.correction),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.stopRecording,
                          minimumSize: const Size(0, AppSpacing.controlHeight),
                        ),
                        child: const Text('إيقاف المعاينة'),
                      ),
                    ],
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'إلغاء',
                        style: AppTextStyles.body.copyWith(color: muted),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
