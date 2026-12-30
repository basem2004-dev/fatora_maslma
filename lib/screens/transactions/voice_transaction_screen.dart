import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../components/common/custom_button.dart';
import '../../components/common/custom_text.dart';
import '../../components/common/custom_text_field.dart';
import '../../components/transaction/voice_indicator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/internet_checker.dart';

// مراحل التسجيل: تجهيز، استماع، تحويل إلى نص، مراجعة، فشل
enum VoiceStage { preparing, listening, processing, review, failed }

// شاشة التسجيل بالصوت
class VoiceTransactionScreen extends StatefulWidget {
  const VoiceTransactionScreen({
    super.key,
    this.descriptionOnly = false,
    this.checkInternet = InternetChecker.isConnected,
  });

  final bool descriptionOnly;
  final Future<bool> Function() checkInternet;

  // الإلغاء يرجع null، والتسجيل اليدوي يرجع وصفًا فارغًا
  static Future<String?> show(
    BuildContext context, {
    bool descriptionOnly = false,
  }) {
    FocusScope.of(context).unfocus();
    return Navigator.push<String>(
      context,
      MaterialPageRoute<String>(
        builder: (_) =>
            VoiceTransactionScreen(descriptionOnly: descriptionOnly),
      ),
    );
  }

  @override
  State<VoiceTransactionScreen> createState() => _VoiceTransactionScreenState();
}

class _VoiceTransactionScreenState extends State<VoiceTransactionScreen> {
  final _speech = SpeechToText();
  final _text = TextEditingController();
  final _levels = ValueNotifier(List<double>.filled(13, 0));
  late final AppLifecycleListener _lifecycle;
  VoiceStage _stage = VoiceStage.preparing;
  String _error = '';
  bool _offline = false;
  String? _locale;
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onPause: _stop);
    _start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _endSession();
    _levels.dispose();
    _text.dispose();
    super.dispose();
  }

  // إيقاف الميكروفون عند الانتهاء أو الخروج
  Future<void> _endSession() async {
    _timeout?.cancel();
    if (_speech.statusListener != _onStatus) return;
    _speech.statusListener = null;
    _speech.errorListener = null;
    try {
      await _speech.cancel();
    } on Exception {}
  }

  // اختيار اللهجة العربية المتوفرة على الجهاز
  Future<String> _arabicLocale() async {
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    final preferred = device.languageCode == 'ar'
        ? device.toLanguageTag()
        : 'ar-PS';
    try {
      final locales = await _speech.locales().timeout(
        const Duration(seconds: 2),
      );
      String? arabic;
      for (final locale in locales) {
        final tag = locale.localeId.replaceAll('_', '-').toLowerCase();
        if (tag == preferred.toLowerCase()) return locale.localeId;
        if (tag == 'ar-ps' ||
            (arabic == null && tag.split('-').first == 'ar')) {
          arabic = locale.localeId;
        }
      }
      return arabic ?? preferred;
    } on Exception {
      return preferred;
    }
  }

  // بدء التسجيل
  Future<void> _start() async {
    if (_stage == VoiceStage.review) FocusScope.of(context).unfocus();
    setState(() => _stage = VoiceStage.preparing);
    _text.clear();
    _levels.value = List<double>.filled(13, 0);
    // التسجيل بالصوت يحتاج إلى الإنترنت
    final connected = await widget.checkInternet();
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    if (!connected) {
      _fail('error_network');
      return;
    }
    try {
      final ready = await _speech.initialize(
        options: [SpeechToText.androidNoBluetooth],
      );
      if (!mounted) return;
      if (!ready) {
        _fail(await _speech.hasPermission ? 'unavailable' : 'error_permission');
        return;
      }
      _locale ??= await _arabicLocale();
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      final lifecycle = WidgetsBinding.instance.lifecycleState;
      if (lifecycle == AppLifecycleState.paused ||
          lifecycle == AppLifecycleState.hidden) {
        _fail('interrupted');
        return;
      }

      _speech.statusListener = _onStatus;
      _speech.errorListener = (error) => _fail(error.errorMsg);
      _timeout = Timer(const Duration(seconds: 6), () => _fail('unavailable'));
      // الاستماع مدة 30 ثانية، ويتوقف بعد 3 ثوانٍ من الصمت
      await _speech.listen(
        onSoundLevelChange: _updateWave,
        listenOptions: SpeechListenOptions(
          localeId: _locale,
          listenMode: ListenMode.dictation,
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
        ),
        onResult: (result) {
          if (!mounted || !_acceptingResults) return;
          setState(() => _text.text = result.recognizedWords);
          if (result.finalResult) _review();
        },
      );
    } on Exception {
      _fail('unavailable');
    }
  }

  bool get _acceptingResults =>
      _stage == VoiceStage.listening || _stage == VoiceStage.processing;

  // تحريك الموجة حسب ارتفاع الصوت
  void _updateWave(double level) {
    if (!mounted || _stage != VoiceStage.listening || !level.isFinite) return;
    final apple =
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
    final amplitude = apple ? (level + 50) / 50 : (level + 2) / 12;
    _levels.value = [
      ..._levels.value.skip(1),
      amplitude.clamp(0.0, 1.0).toDouble(),
    ];
  }

  // متابعة حالة الميكروفون
  void _onStatus(String status) {
    if (!mounted) return;
    if (status == SpeechToText.listeningStatus &&
        _stage == VoiceStage.preparing) {
      _timeout?.cancel();
      setState(() => _stage = VoiceStage.listening);
    } else if (status == SpeechToText.notListeningStatus ||
        status == SpeechToText.doneStatus) {
      _waitForResult();
    }
  }

  // انتظار النص الأخير بعد توقف الميكروفون
  void _waitForResult() {
    if (_stage != VoiceStage.listening) return;
    setState(() => _stage = VoiceStage.processing);
    _timeout = Timer(const Duration(seconds: 3), _review);
  }

  // إيقاف التسجيل
  Future<void> _stop() async {
    if (_stage != VoiceStage.listening) return;
    _waitForResult();
    try {
      await _speech.stop();
    } on Exception {
      _fail('unavailable');
    }
  }

  // الانتقال إلى مراجعة النص
  void _review() {
    if (!mounted || !_acceptingResults) return;
    if (_text.text.trim().isEmpty) {
      _fail('error_no_match');
      return;
    }
    _endSession();
    setState(() => _stage = VoiceStage.review);
  }

  // عرض سبب فشل التسجيل
  void _fail(String code) {
    if (!mounted ||
        _stage == VoiceStage.review ||
        _stage == VoiceStage.failed) {
      return;
    }
    _endSession();
    _offline = code.startsWith('error_network');
    if (code == 'error_permission') {
      _error = 'اسمح للتطبيق باستخدام الميكروفون والتعرّف على الكلام من إعدادات الجهاز.';
    } else if (code == 'interrupted') {
      _error = 'توقّف الإملاء عند مغادرة التطبيق. اضغط إعادة المحاولة للبدء.';
    } else if (code == 'error_no_match' || code == 'error_speech_timeout') {
      _error = 'لم نسمع كلامًا واضحًا. اقترب من الميكروفون وحاول مرة أخرى.';
    } else if (_offline) {
      _error = 'التسجيل بالصوت يحتاج إلى الإنترنت.\nيمكنك تسجيل المعاملة يدويًا بدون إنترنت.';
    } else if (code.startsWith('error_language')) {
      _error = 'فعّل اللغة العربية في إعدادات التعرّف على الكلام على جهازك.';
    } else {
      _error =
          'تأكد من توفر خدمة التعرّف على الكلام ومن أن الميكروفون غير مشغول.';
    }
    setState(() => _stage = VoiceStage.failed);
  }

  @override
  Widget build(BuildContext context) {
    final result = _stage == VoiceStage.review || _stage == VoiceStage.failed;
    return PopScope<String>(
      onPopInvokedWithResult: (didPop, value) {
        if (didPop) _endSession();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const CustomText(
            text: 'تسجيل بالصوت',
            style: AppTextStyles.screenTitle,
          ),
          toolbarHeight: AppSpacing.appBarHeight,
          titleSpacing: 0,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(
              Icons.chevron_right_rounded,
              textDirection: TextDirection.ltr,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: LayoutBuilder(
                builder: (context, size) => SingleChildScrollView(
                  key: ValueKey(result),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: size.maxHeight),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.maxWidth < 360
                            ? 20
                            : AppSpacing.pageHorizontal,
                      ),
                      child: result
                          ? _buildResult()
                          : _buildRecording(size.maxHeight),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // واجهة الاستماع
  Widget _buildRecording(double height) {
    final colors = Theme.of(context).colorScheme;
    final listening = _stage == VoiceStage.listening;
    final preparing = _stage == VoiceStage.preparing;
    final compact = height < 660;
    final diameter = (height - 465).clamp(140.0, 246.0).toDouble();
    return Padding(
      padding: EdgeInsets.only(top: compact ? 16 : 48, bottom: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              CustomText(
                text: widget.descriptionOnly
                    ? 'أملِ وصف المعاملة'
                    : 'أملِ المعاملة كاملة',
                style: AppTextStyles.screenTitle,
                textAlign: TextAlign.center,
              ),
              const Gap(8),
              CustomText(
                text: widget.descriptionOnly
                    ? 'مثلاً، كيس طحين وعلبتين حليب'
                    : 'مثلاً، سجّل على أبو أحمد 35 شيكل سكر',
                textAlign: TextAlign.center,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: compact ? 8 : 16),
            // رسم الميكروفون وموجة الصوت
            child: VoiceIndicator(
              diameter: diameter,
              levels: _levels,
              status: listening
                  ? 'جاري الاستماع'
                  : preparing
                  ? 'جارٍ تجهيز الميكروفون…'
                  : 'جارٍ تحويل الصوت إلى نص…',
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      // الكلام الذي سمعه التطبيق
                      text: 'ما سمعه التطبيق',
                      color: colors.onSurfaceVariant,
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 92),
                      child: SingleChildScrollView(
                        reverse: true,
                        child: CustomText(
                          text: _text.text.isEmpty ? '…' : _text.text,
                          style: AppTextStyles.sectionTitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Gap(compact ? 16 : 28),
              // زر إيقاف التسجيل
              if (listening)
                CustomButton(
                  text: 'إيقاف التسجيل',
                  height: AppSpacing.controlHeight,
                  color: AppColors.stopRecording,
                  onTap: _stop,
                )
              else
                const SizedBox(
                  height: AppSpacing.controlHeight,
                  child: Center(child: CircularProgressIndicator()),
                ),
              const Gap(6),
              _cancelButton(),
            ],
          ),
        ],
      ),
    );
  }

  // واجهة مراجعة النص أو رسالة الفشل
  Widget _buildResult() {
    final failed = _stage == VoiceStage.failed;
    final offline = failed && _offline;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: failed ? colors.primaryContainer : colors.primary,
            child: Icon(
              offline
                  ? Icons.wifi_off_rounded
                  : failed
                  ? Icons.mic_off_outlined
                  : Icons.check_rounded,
              size: 60,
              color: failed ? colors.onPrimaryContainer : colors.onPrimary,
            ),
          ),
          const Gap(22),
          CustomText(
            text: offline
                ? 'لا يوجد اتصال بالإنترنت'
                : failed
                ? 'تعذّر التسجيل الصوتي'
                : 'راجع نص التسجيل',
            style: AppTextStyles.screenTitle,
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          CustomText(
            text: failed
                ? _error
                : widget.descriptionOnly
                ? 'يمكنك تعديل النص قبل إضافته إلى وصف المعاملة'
                : 'يمكنك تعديل النص قبل تعبئة بيانات المعاملة',
            textAlign: TextAlign.center,
          ),
          const Gap(24),
          if (!failed) ...[
            // النص المسجل ويمكن تعديله
            CustomTextField(
              controller: _text,
              label: 'ما قلته',
              minLines: 2,
              maxLines: 5,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
            const Gap(24),
          ],
          // الزر الأساسي: استخدام النص أو إعادة المحاولة
          CustomButton(
            text: offline
                ? 'تسجيل معاملة يدويًا'
                : failed
                ? 'إعادة المحاولة'
                : 'استخدام النص',
            height: AppSpacing.controlHeight,
            onTap: offline
                ? () => Navigator.pop(context, '')
                : failed
                ? _start
                : _text.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, _text.text.trim()),
          ),
          const Gap(14),
          // الزر الثاني: إعادة التسجيل أو التسجيل اليدوي
          CustomButton(
            text: offline
                ? 'إعادة المحاولة'
                : failed
                ? 'تسجيل معاملة يدويًا'
                : 'إعادة التسجيل',
            onTap: failed && !offline
                ? () => Navigator.pop(context, '')
                : _start,
            color: colors.primaryContainer,
            textColor: colors.onPrimaryContainer,
          ),
          if (!failed)
            TextButton(
              onPressed: () => Navigator.pop(context, ''),
              child: const CustomText(text: 'تسجيل معاملة يدويًا'),
            ),
          _cancelButton(),
        ],
      ),
    );
  }

  // زر الإلغاء
  Widget _cancelButton() {
    return TextButton(
      onPressed: () => Navigator.pop(context),
      child: CustomText(
        text: 'إلغاء',
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
