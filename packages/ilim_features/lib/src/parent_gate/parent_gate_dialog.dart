/// Ebeveyn kapısının arayüzü.
///
/// Bu kapı kimlik doğrulaması değildir; çocukların ayarları yanlışlıkla
/// değiştirmesini zorlaştırır (`docs/09-gizlilik-ve-magaza.md` §5).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/labels.dart';
import '../session/hooks.dart';
import '../session/parent_gate_providers.dart';

/// Kapıdan geçildiğinin kanıtı.
///
/// Kurucusu bu kütüphaneye kapalıdır: kanıtı yalnızca kapı üretir
/// ([DialogParentGate.confirm], doğru cevaptan sonra). Taklit edilemez;
/// kapıyı atlayan bir yol derlenmez.
///
/// - Profil oluşturma ekranı ilk profilden sonra yalnızca
///   [ParentGateAction.newProfile] kanıtıyla açılır (yönlendirme yükü).
/// - Etkin profili değiştiren `ActiveProfile.select` yalnızca
///   [ParentGateAction.switchProfile] kanıtını kabul eder.
final class ParentGatePassed {
  const ParentGatePassed._(this.action);

  /// Yalnızca testler içindir; `lib/` altında kullanılmaz
  /// (`profile_switch_paths_test` tarar).
  @visibleForTesting
  const ParentGatePassed.forTesting(this.action);

  /// Geçilen işlem.
  final ParentGateAction action;
}

/// Kapıyı iletişim kutusu olarak gösteren [ParentGate]. Uygulama
/// `parentGateProvider`'ı bununla geçersiz kılar.
final class DialogParentGate implements ParentGate {
  /// Kapı.
  const DialogParentGate();

  @override
  Future<ParentGatePassed?> confirm(
    BuildContext context,
    ParentGateAction action,
  ) async {
    final passed = await showDialog<bool>(
      context: context,
      builder: (context) => ParentGateDialog(action: action),
    );
    return passed ?? false ? ParentGatePassed._(action) : null;
  }
}

/// Cevap alanının anahtarı (testler).
const Key parentGateAnswerKey = ValueKey('kapi-cevap');

/// Onayla düğmesinin anahtarı (testler).
const Key parentGateConfirmKey = ValueKey('kapi-onayla');

/// Vazgeç düğmesinin anahtarı (testler).
const Key parentGateCancelKey = ValueKey('kapi-vazgec');

/// Soru hazırlanamadığında "Yeniden dene" düğmesinin anahtarı (testler).
const Key parentGateRetryKey = ValueKey('kapi-yeniden');

/// Kapı: yazıyla sorulan çarpma ("on yedi çarpı dört kaç eder?"), cevap
/// sayı klavyesiyle. Doğruysa `true` ile kapanır. 3 yanlışta 30 sn
/// bekleme; kalan süre ekranda geri sayılır.
class ParentGateDialog extends ConsumerStatefulWidget {
  /// Kapı.
  const ParentGateDialog({required this.action, super.key});

  /// Kapının nedeni.
  final ParentGateAction action;

  @override
  ConsumerState<ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends ConsumerState<ParentGateDialog> {
  final _answer = TextEditingController();
  ParentGateQuestion? _question;
  Timer? _ticker;
  bool _busy = false;

  /// Kapının kaydı okunamadı ya da yazılamadı: soru gösterilmez, kapı açılmaz.
  bool _loadFailed = false;

  /// Son yanlıştan sonra kalan deneme; yoksa `null`.
  int? _attemptsLeft;

  /// Bekleme başladığında kalan saniye; ekran okuyucu bunu bir kez duyurur.
  int? _lockAnnounced;

  ParentGateLogic get _logic => ref.read(parentGateLogicProvider);

  @override
  void initState() {
    super.initState();
    _answer.addListener(() => setState(() {}));
    unawaited(_begin());
  }

  Future<void> _begin() async {
    if (_loadFailed) setState(() => _loadFailed = false);
    final ParentGateQuestion question;
    try {
      question = await _logic.begin();
    } on Object catch (error) {
      _fail(error);
      return;
    }
    if (!mounted) return;
    setState(() {
      _question = question;
      _attemptsLeft = null;
      _lockAnnounced = null;
    });
    _syncLock();
  }

  void _fail(Object error) {
    debugPrint('Ebeveyn kapısı: soru hazırlanamadı (${error.runtimeType})');
    if (!mounted) return;
    setState(() {
      _loadFailed = true;
      _question = null;
      _attemptsLeft = null;
      _lockAnnounced = null;
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _answer.dispose();
    super.dispose();
  }

  void _syncLock() {
    if (!_logic.isLocked) return;
    _lockAnnounced ??= _seconds(_logic.remaining);
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  Future<void> _tick() async {
    if (!mounted) return;
    if (_logic.isLocked) {
      setState(() {});
      return;
    }
    _ticker?.cancel();
    _ticker = null;
    final ParentGateQuestion? question;
    try {
      question = await _logic.refresh();
    } on Object catch (error) {
      _fail(error);
      return;
    }
    if (!mounted) return;
    setState(() {
      _question = question ?? _question;
      _lockAnnounced = null;
      _attemptsLeft = null;
    });
  }

  static int _seconds(Duration d) => (d.inMilliseconds / 1000).ceil();

  Future<void> _submit() async {
    if (_busy || _answer.text.trim().isEmpty || _logic.isLocked) return;
    setState(() => _busy = true);
    final ParentGateOutcome outcome;
    try {
      outcome = await _logic.submit(_answer.text);
    } on Object catch (error) {
      // Kapı kaydı yazılamadıysa kutu kilitli kalmaz; yeniden denenir.
      debugPrint('Ebeveyn kapısı: cevap işlenemedi (${error.runtimeType})');
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (!mounted) return;
    switch (outcome) {
      case ParentGateOpened():
        Navigator.of(context).pop(true);
        return;
      case ParentGateWrong(:final attemptsLeft):
        _answer.clear();
        setState(() {
          _busy = false;
          _attemptsLeft = attemptsLeft;
          _question = _logic.question;
        });
      case ParentGateLocked():
        _answer.clear();
        setState(() {
          _busy = false;
          _attemptsLeft = null;
          _question = _logic.question;
        });
        _syncLock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final question = _question;
    final locked = _logic.isLocked;
    final reason = switch (widget.action) {
      ParentGateAction.newProfile => l10n.parentGateReasonNewProfile,
      ParentGateAction.deleteProfile => l10n.parentGateReasonDelete,
      ParentGateAction.editAge => l10n.parentGateReasonAge,
      ParentGateAction.switchProfile => l10n.parentGateReasonSwitch,
      ParentGateAction.startFresh => l10n.parentGateReasonStartFresh,
      ParentGateAction.removeData => l10n.parentGateReasonRemoveData,
    };

    final String? message;
    final String? announcement;
    if (locked) {
      message = l10n.parentGateLocked(_seconds(_logic.remaining));
      announcement = l10n.parentGateLocked(
        _lockAnnounced ?? _seconds(_logic.remaining),
      );
    } else if (_attemptsLeft != null) {
      message =
          '${l10n.parentGateWrong} ${l10n.parentGateAttemptsLeft(_attemptsLeft!)}';
      announcement = message;
    } else {
      message = null;
      announcement = null;
    }

    return IlimDialog(
      title: l10n.parentGateTitle,
      children: [
        Text(reason, style: iy.type.label.copyWith(color: c.text)),
        Text(l10n.parentGateBody, style: iy.type.body.copyWith(color: c.text)),
        if (question != null && !locked)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.parentGateQuestion(
                spellNumber(l10n, question.left),
                spellNumber(l10n, question.right),
              ),
              style: iy.type.question.copyWith(color: c.text),
            ),
          ),
        if (_loadFailed) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.parentGateLoadFailed,
              style: iy.type.body.copyWith(color: c.text),
            ),
          ),
          IyButton(
            key: parentGateRetryKey,
            label: l10n.dataErrorRetry,
            onPressed: _begin,
          ),
        ],
        if (!locked && !_loadFailed) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: IyDetail.parentGateAnswerWidth,
              child: IyTextField.numeric(
                key: parentGateAnswerKey,
                label: l10n.parentGateAnswerLabel,
                controller: _answer,
                maxLength: 3,
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
            ),
          ),
          Text(
            l10n.parentGateAnswerHint,
            style: iy.type.caption.copyWith(color: c.textMuted),
          ),
        ],
        // Hata ve bekleme metni değişince duyurulur; geri sayım her saniye
        // değişir ama duyuru yalnızca bekleme başlarken bir kez yapılır.
        if (message != null)
          Semantics(
            liveRegion: true,
            label: announcement,
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: iy.spacing.s,
                children: [
                  IyGlyphIcon(
                    locked ? IyGlyph.clockSimple : IyGlyph.info,
                    size: 18,
                    color: c.text,
                  ),
                  Expanded(
                    child: Text(
                      message,
                      style: iy.type.label.copyWith(color: c.text),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (locked)
          Text(
            l10n.parentGateLockedNote,
            style: iy.type.caption.copyWith(color: c.textMuted),
          ),
        if (!_loadFailed)
          IyButton(
            key: parentGateConfirmKey,
            label: l10n.parentGateConfirm,
            onPressed:
                !locked && !_busy && question != null && _answer.text.isNotEmpty
                ? _submit
                : null,
          ),
        IlimTextLink(
          key: parentGateCancelKey,
          label: l10n.cancel,
          onSurface: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
