import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/common/custom_text.dart';
import '../../components/common/custom_text_field.dart';
import '../../components/transaction/transaction_details_dialog.dart';
import '../../components/transaction/transaction_filters.dart';
import '../../components/transaction/transaction_style.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/transaction_entry.dart';
import '../../models/transaction_type.dart';

// شاشة كل المعاملات
class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({
    super.key,
    required this.loadTransactions,
    required this.onEdit,
  });

  final Future<List<TransactionEntry>> Function() loadTransactions;
  final Future<bool> Function(TransactionEntry entry) onEdit;

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  final _searchController = TextEditingController();
  List<TransactionEntry> _entries = [];
  TransactionType? _selectedType;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // تحميل المعاملات
  Future<void> _load() async {
    if (!_loading) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    try {
      final entries = await widget.loadTransactions();
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  // المعاملات المطابقة للبحث والنوع المختار
  List<TransactionEntry> get _visibleEntries {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty && _selectedType == null) return _entries;
    return _entries.where((entry) {
      if (_selectedType != null && entry.transaction.type != _selectedType) {
        return false;
      }
      if (query.isEmpty) return true;
      return entry.customer.name.toLowerCase().contains(query) ||
          entry.transaction.description.toLowerCase().contains(query) ||
          entry.transaction.amount.contains(query);
    }).toList();
  }

  // تعديل المعاملة ثم تحديث القائمة
  Future<void> _edit(TransactionEntry entry) async {
    final changed = await widget.onEdit(entry);
    if (changed && mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _visibleEntries;
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(text: 'كل المعاملات'),
        toolbarHeight: AppSpacing.appBarHeight,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _failed
            ? _LoadError(onRetry: _load)
            : CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(child: _filters(entries.length)),
                  if (entries.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CustomText(
                          text: _entries.isEmpty
                              ? 'لا توجد معاملات مسجلة'
                              : 'لا توجد نتائج مطابقة',
                        ),
                      ),
                    )
                  else
                    // قائمة المعاملات مرتبة حسب اليوم
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal,
                        vertical: 12,
                      ),
                      sliver: SliverList.builder(
                        itemCount: entries.length,
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final date = entry.transaction.createdAt;
                          final newDay =
                              index == 0 ||
                              !DateUtils.isSameDay(
                                entries[index - 1].transaction.createdAt,
                                date,
                              );
                          return Column(
                            children: [
                              if (newDay) _dayHeader(date),
                              _TransactionRow(
                                entry: entry,
                                onEdit: () => _edit(entry),
                              ),
                              const Gap(16),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  // البحث والتصفية وعدد المعاملات
  Widget _filters(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        28,
        AppSpacing.pageHorizontal,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // خانة البحث
          CustomTextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            hint: 'ابحث عن عميل بالاسم',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'مسح البحث',
                    onPressed: () => setState(_searchController.clear),
                    icon: const Icon(Icons.close),
                  ),
          ),
          const Gap(14),
          // تصفية حسب نوع المعاملة
          TransactionFilters(
            selectedType: _selectedType,
            onChanged: (type) => setState(() => _selectedType = type),
          ),
          const Gap(8),
          Row(
            children: [
              const Expanded(
                child: CustomText(
                  text: 'عدد المعاملات',
                  style: AppTextStyles.fieldLabel,
                ),
              ),
              CustomText(text: '$count', style: AppTextStyles.sectionTitle),
            ],
          ),
        ],
      ),
    );
  }

  // عنوان اليوم والتاريخ
  Widget _dayHeader(DateTime date) {
    final today = DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    var label = '';
    if (DateUtils.isSameDay(date, today)) label = 'اليوم';
    if (DateUtils.isSameDay(date, yesterday)) label = 'أمس';
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: CustomText(text: label, style: AppTextStyles.sectionTitle),
          ),
          CustomText(
            text: DateFormatter.dayMonthYear(date),
            style: AppTextStyles.sectionTitle,
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
  }
}

// صف المعاملة في القائمة
class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.entry, required this.onEdit});

  final TransactionEntry entry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transaction = entry.transaction;
    final type = transaction.type;
    final color = TransactionStyle.reviewColor(type, theme.colorScheme);
    final sign = TransactionStyle.sign(type);
    final archived = entry.customer.isArchived;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // عرض تفاصيل المعاملة
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => TransactionDetailsDialog(
            customerName: entry.customer.name,
            transaction: transaction,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            children: [
              Container(width: 3, height: 30, color: color),
              const Gap(10),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: entry.customer.name,
                      style: AppTextStyles.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    CustomText(
                      text: transaction.description.isEmpty
                          ? '–'
                          : transaction.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              // زر تعديل المعاملة
              IconButton(
                tooltip: archived
                    ? 'استعد العميل من الأرشيف لتعديل معاملاته'
                    : 'تعديل المعاملة',
                onPressed: archived ? null : onEdit,
                icon: CircleAvatar(
                  radius: 13,
                  backgroundColor: archived
                      ? theme.colorScheme.surfaceContainer
                      : AppColors.mint,
                  child: Icon(
                    archived ? Icons.lock_outline : Icons.edit_outlined,
                    size: 16,
                    color: archived
                        ? theme.colorScheme.onSurfaceVariant
                        : AppColors.primary,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: CustomText(
                        text: '$sign${transaction.amount} ₪',
                        textDirection: TextDirection.ltr,
                        style: AppTextStyles.button,
                        color: color,
                      ),
                    ),
                    CustomText(
                      text: TransactionStyle.label(type, short: true),
                      weight: FontWeight.w600,
                      color: color,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// رسالة تعذّر التحميل
class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomText(text: 'تعذّر تحميل سجل المعاملات'),
          const Gap(12),
          CustomButton(text: 'إعادة المحاولة', onTap: onRetry),
        ],
      ),
    );
  }
}
