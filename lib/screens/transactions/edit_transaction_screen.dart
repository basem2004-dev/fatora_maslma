import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/common/feedback_snack_bar.dart';
import '../../components/transaction/transaction_amount_field.dart';
import '../../components/transaction/transaction_description_field.dart';
import '../../components/transaction/transaction_type_selector.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/shekel.dart';
import '../../models/customer_model.dart';
import '../../models/transaction_model.dart';
import '../../models/transaction_type.dart';
import '../../repositories/fatora_repository.dart';
import '../../components/common/custom_text.dart';

enum TransactionEditResult { updated, deleted }

// شاشة تعديل المعاملة
class EditTransactionScreen extends StatefulWidget {
  const EditTransactionScreen({
    super.key,
    required this.customer,
    required this.transaction,
    required this.repository,
  });

  final CustomerModel customer;
  final TransactionModel transaction;
  final FatoraRepository repository;

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  late TransactionType _type;
  late DateTime _date;
  bool _saving = false;
  bool _deleting = false;

  bool get _busy => _saving || _deleting;

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.transaction.amount;
    _descriptionController.text = widget.transaction.description;
    _type = widget.transaction.type;
    _date = widget.transaction.createdAt;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // اختيار تاريخ المعاملة
  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _date.isBefore(DateTime(2000)) ? _date : DateTime(2000),
      lastDate: _date.isAfter(DateTime(2100)) ? _date : DateTime(2100),
      helpText: 'تاريخ المعاملة',
    );
    if (selected == null || !mounted) return;
    setState(
      () => _date = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _date.hour,
        _date.minute,
        _date.second,
        _date.millisecond,
      ),
    );
  }

  // حفظ التعديلات
  Future<void> _save() async {
    if (_busy || widget.customer.isArchived) return;
    FocusScope.of(context).unfocus();
    final amount = Shekel.parse(_amountController.text);
    if (amount == null || amount <= 0) {
      showErrorSnackBar(context, 'أدخل مبلغًا صحيحًا أكبر من صفر');
      return;
    }
    final updated = TransactionModel(
      id: widget.transaction.id,
      type: _type,
      amount: Shekel.format(amount),
      description: _descriptionController.text.trim(),
      createdAt: _date,
      balanceAfter: widget.transaction.balanceAfter,
    );

    final repository = widget.repository;
    setState(() => _saving = true);
    try {
      await repository.updateTransaction(widget.customer, updated);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(
        context,
        'تعذّر تعديل المعاملة. حاول مرة أخرى.',
        error: error,
      );
      return;
    }
    if (mounted) {
      Navigator.pop(context, TransactionEditResult.updated);
    }
  }

  // حذف المعاملة بعد التأكيد
  Future<void> _delete() async {
    if (_busy || widget.customer.isArchived) return;
    FocusScope.of(context).unfocus();
    final repository = widget.repository;
    final id = widget.transaction.id;
    if (id == null || id.isEmpty) {
      showErrorSnackBar(context, 'تعذّر تحديد المعاملة المطلوب حذفها.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const CustomText(text: 'حذف المعاملة؟'),
        content: CustomText(
          text:
              'سيتم حذف معاملة ${widget.customer.name} بقيمة ${widget.transaction.amount} ₪ نهائيًا. لا يمكن التراجع عن الحذف.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const CustomText(text: 'إلغاء'),
          ),
          CustomButton(
            text: 'حذف',
            onTap: () => Navigator.pop(context, true),
            color: Theme.of(context).colorScheme.error,
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _busy) return;
    setState(() => _deleting = true);
    try {
      await repository.deleteTransaction(id);
    } catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      showErrorSnackBar(
        context,
        'تعذّر حذف المعاملة. حاول مرة أخرى.',
        error: error,
      );
      return;
    }
    if (!mounted) return;
    Navigator.pop(context, TransactionEditResult.deleted);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_busy,
      child: AbsorbPointer(
        absorbing: _busy,
        child: Scaffold(
          appBar: AppBar(
            title: const CustomText(text: 'تعديل معاملة'),
            toolbarHeight: AppSpacing.appBarHeight,
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                20,
                AppSpacing.pageHorizontal,
                32,
              ),
              children: [
                const CustomText(
                  text: 'العميل',
                  style: AppTextStyles.fieldLabel,
                ),
                const Gap(10),
                // العميل، ولا يمكن تغييره هنا
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.mint,
                          child: CustomText(
                            text: widget.customer.name.characters.first,
                          ),
                        ),
                        const Gap(14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CustomText(
                                text: widget.customer.name,
                                style: AppTextStyles.customerName,
                              ),
                              CustomText(
                                text: 'لا يمكن تغيير العميل',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap(24),
                // اختيار نوع المعاملة
                TransactionTypeSelector(
                  selectedType: _type,
                  onChanged: (type) => setState(() => _type = type),
                ),
                const Gap(22),
                // خانة المبلغ
                TransactionAmountField(controller: _amountController),
                const Gap(20),
                // خانة الوصف
                TransactionDescriptionField(
                  controller: _descriptionController,
                  type: _type,
                ),
                const Gap(20),
                const CustomText(
                  text: 'تاريخ المعاملة',
                  style: AppTextStyles.fieldLabel,
                ),
                const Gap(10),
                // زر اختيار التاريخ
                CustomButton(
                  text: DateFormatter.dayMonthYear(_date),
                  onTap: _selectDate,
                  outlined: true,
                  icon: Icons.calendar_today_outlined,
                  height: AppSpacing.controlHeight,
                ),
                const Gap(34),
                // زر حفظ التعديلات
                CustomButton(
                  text: _saving ? 'جارٍ الحفظ…' : 'حفظ التعديلات',
                  onTap: _busy || widget.customer.isArchived ? null : _save,
                  height: AppSpacing.controlHeight,
                ),
                const Gap(12),
                // زر حذف المعاملة
                CustomButton(
                  text: _deleting ? 'جارٍ الحذف…' : 'حذف المعاملة',
                  onTap: _busy || widget.customer.isArchived ? null : _delete,
                  icon: Icons.delete_outline,
                  outlined: true,
                  textColor: colors.error,
                  height: AppSpacing.controlHeight,
                  side: BorderSide(color: colors.error),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
