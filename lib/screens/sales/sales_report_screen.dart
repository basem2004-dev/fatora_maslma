import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../components/common/custom_button.dart';
import '../../components/common/custom_text.dart';
import '../../components/transaction/transaction_filters.dart';
import '../../components/transaction/transaction_style.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/shekel.dart';
import '../../models/transaction_entry.dart';
import '../../models/transaction_type.dart';

// شاشة كشف المبيعات
class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key, required this.loadTransactions});

  final Future<List<TransactionEntry>> Function() loadTransactions;

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  List<TransactionEntry> _entries = [];
  DateTime _date = DateTime.now();
  TransactionType? _selectedType;
  bool _byMonth = false;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  // تحميل المعاملات
  Future<void> _load() async {
    try {
      _entries = await widget.loadTransactions();
      _failed = false;
    } catch (_) {
      _failed = true;
    }
    if (mounted) setState(() => _loading = false);
  }

  // الانتقال إلى اليوم أو الشهر السابق أو التالي
  void _movePeriod(int step) {
    setState(() {
      _date = _byMonth
          ? DateTime(_date.year, _date.month + step)
          : DateTime(_date.year, _date.month, _date.day + step);
    });
  }

  // معاملات الفترة والنوع المختارين
  List<TransactionEntry> get _visibleEntries {
    return _entries.where((entry) {
      final transaction = entry.transaction;
      if (_selectedType != null && transaction.type != _selectedType) {
        return false;
      }
      return _byMonth
          ? DateUtils.isSameMonth(transaction.createdAt, _date)
          : DateUtils.isSameDay(transaction.createdAt, _date);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const CustomText(text: 'كشف المبيعات'),
        toolbarHeight: AppSpacing.appBarHeight,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _failed
            ? _buildError()
            : LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: SizedBox(
                    height: math.max(constraints.maxHeight, 600),
                    child: _buildReport(),
                  ),
                ),
              ),
      ),
    );
  }

  // محتوى الكشف
  Widget _buildReport() {
    final entries = _visibleEntries;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        28,
        AppSpacing.pageHorizontal,
        20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // زر حسب اليوم وزر حسب الشهر
          Row(
            children: [
              Expanded(child: _periodButton('حسب اليوم', false)),
              const Gap(12),
              Expanded(child: _periodButton('حسب الشهر', true)),
            ],
          ),
          const Gap(16),
          _buildNavigator(),
          const Gap(12),
          // تصفية حسب نوع المعاملة
          TransactionFilters(
            selectedType: _selectedType,
            onChanged: (type) => setState(() => _selectedType = type),
          ),
          const Gap(12),
          _buildSummary(entries),
          const Gap(16),
          if (entries.isEmpty)
            const Expanded(
              child: Center(
                child: CustomText(text: 'لا توجد معاملات في هذه الفترة'),
              ),
            )
          else
            Flexible(
              // جدول المبيعات
              child: _SalesTable(entries: entries, showDate: _byMonth),
            ),
        ],
      ),
    );
  }

  // زر اختيار الفترة
  Widget _periodButton(String text, bool byMonth) {
    final colors = Theme.of(context).colorScheme;
    final selected = _byMonth == byMonth;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: CustomButton(
        text: text,
        onTap: () => setState(() => _byMonth = byMonth),
        height: AppSpacing.controlHeight,
        textStyle: AppTextStyles.sectionTitle,
        color: selected ? colors.primary : colors.surface,
        textColor: selected ? colors.onPrimary : colors.onSurface,
        outlined: true,
        side: BorderSide(
          color: selected ? colors.primary : colors.outline,
          width: 0.5,
        ),
      ),
    );
  }

  // شريط التاريخ مع سهمي السابق والتالي
  Widget _buildNavigator() {
    final localizations = MaterialLocalizations.of(context);
    final today = DateTime.now();
    final isCurrent = _byMonth
        ? DateUtils.isSameMonth(_date, today)
        : DateUtils.isSameDay(_date, today);
    return Card(
      child: SizedBox(
        height: AppSpacing.controlHeight,
        child: Row(
          children: [
            IconButton(
              tooltip: _byMonth ? 'الشهر السابق' : 'اليوم السابق',
              onPressed: () => _movePeriod(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: CustomText(
                  text: _byMonth
                      ? localizations.formatMonthYear(_date)
                      : localizations.formatFullDate(_date),
                  style: AppTextStyles.sectionTitle,
                ),
              ),
            ),
            IconButton(
              tooltip: _byMonth ? 'الشهر التالي' : 'اليوم التالي',
              onPressed: isCurrent ? null : () => _movePeriod(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }

  // عدد العمليات والمجموع
  Widget _buildSummary(List<TransactionEntry> entries) {
    var total = 0;
    for (final entry in entries) {
      final amount = Shekel.parse(entry.transaction.amount) ?? 0;
      // الصافي هو الديون ناقص الدفعات
      total += _selectedType == null
          ? Shekel.change(entry.transaction.type, amount)
          : amount;
    }
    final type =
        _selectedType ??
        (total > 0 ? TransactionType.debt : TransactionType.payment);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: CustomText(
                text: 'عدد العمليات: ${entries.length}',
                style: AppTextStyles.fieldLabel,
              ),
            ),
            CustomText(
              text: _selectedType == null ? 'الصافي:' : 'المجموع:',
              style: AppTextStyles.fieldLabel,
            ),
            const Gap(6),
            CustomText(
              text: '${Shekel.format(total)} ₪',
              textDirection: TextDirection.ltr,
              style: AppTextStyles.sectionTitle,
              color: TransactionStyle.reviewColor(
                type,
                Theme.of(context).colorScheme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // رسالة تعذّر التحميل
  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomText(text: 'تعذّر تحميل كشف المبيعات'),
          const Gap(12),
          CustomButton(
            text: 'إعادة المحاولة',
            onTap: () {
              setState(() => _loading = true);
              _load();
            },
          ),
        ],
      ),
    );
  }
}

// جدول المبيعات
class _SalesTable extends StatefulWidget {
  const _SalesTable({required this.entries, required this.showDate});

  final List<TransactionEntry> entries;
  final bool showDate;

  @override
  State<_SalesTable> createState() => _SalesTableState();
}

class _SalesTableState extends State<_SalesTable> {
  static const _minWidth = 504.0;
  static const _customerWidth = 124.0;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Scrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: math.max(constraints.maxWidth, _minWidth),
                    child: _buildRows(),
                  ),
                ),
              ),
            ),
          ),
          if (constraints.maxWidth < _minWidth) ...[
            const Gap(10),
            CustomText(
              text: 'مرّر يمينًا أو يسارًا لعرض كل الأعمدة',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  // عناوين الأعمدة ثم صفوف المعاملات
  Widget _buildRows() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row([
            for (final title in [
              'العميل',
              'المبلغ',
              widget.showDate ? 'التاريخ' : 'الوقت',
              'النوع',
              'ملاحظات',
            ])
              CustomText(text: title, style: AppTextStyles.fieldLabel),
          ]),
          const Divider(height: 1),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: widget.entries.length,
              itemBuilder: (context, index) => _entryRow(widget.entries[index]),
            ),
          ),
        ],
      ),
    );
  }

  // صف معاملة واحدة
  Widget _entryRow(TransactionEntry entry) {
    final transaction = entry.transaction;
    final date = transaction.createdAt;
    final color = TransactionStyle.reviewColor(
      transaction.type,
      Theme.of(context).colorScheme,
    );
    return _row([
      CustomText(
        text: entry.customer.name,
        weight: FontWeight.w600,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      CustomText(
        text: '${transaction.amount} ₪',
        textDirection: TextDirection.ltr,
        weight: FontWeight.w700,
        color: color,
      ),
      CustomText(
        text: widget.showDate
            ? DateFormatter.dayMonthYear(date)
            : TimeOfDay.fromDateTime(date).format(context),
      ),
      CustomText(
        text: TransactionStyle.label(transaction.type, short: true),
        weight: FontWeight.w600,
        color: color,
      ),
      CustomText(
        text: transaction.description.isEmpty ? '–' : transaction.description,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ]);
  }

  // شكل الصف في الجدول
  Widget _row(List<Widget> cells) {
    const widths = [5, 5, 4, 7];
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            _customerWidth + 12,
            10,
            8,
            10,
          ),
          child: Row(
            children: [
              for (var i = 1; i < cells.length; i++)
                Expanded(
                  flex: widths[i - 1],
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: i == cells.length - 1
                          ? cells[i]
                          : FittedBox(fit: BoxFit.scaleDown, child: cells[i]),
                    ),
                  ),
                ),
            ],
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: _customerWidth,
          child: AnimatedBuilder(
            animation: _scrollController,
            // عمود العميل يبقى ثابتًا عند تمرير الجدول
            builder: (context, child) => Transform.translate(
              offset: Offset(-_scrollController.offset, 0),
              child: child,
            ),
            child: Container(
              alignment: AlignmentDirectional.centerStart,
              padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
              decoration: BoxDecoration(
                color: colors.surface,
                border: BorderDirectional(
                  end: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: cells.first,
            ),
          ),
        ),
      ],
    );
  }
}
