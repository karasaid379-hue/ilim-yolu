/// Profil düzenlemede "Yapay zekâ" avatar sekmesi (B6-E3; plan §4.1, §5.4).
///
/// - Yalnız yaşı 18 ve üstü, kayıtlı profilde kurulur (kapı
///   `OnlineAvatarModule.avatarTab` içindedir).
/// - Açılışta yalnız cihazdaki onay kaydı okunur; **ağ çağrısı yapılmaz**.
///   Politika ancak kullanıcı "aç" ya da "öner" deyince sorulur.
/// - Metin yalnız bu widget'ın belleğindedir: `restorationId` yoktur,
///   klavyenin öğrenmesi, otomatik düzeltme ve yazım önerisi kapalıdır.
///   Sekme kapanınca, profil değişince ve onay geri çekilince silinir.
/// - Kişi türü ve metinden yakalanan görünüş tercihleri cihazda kalır.
/// - Öneri kendiliğinden uygulanmaz; "Seç" yalnız forma yazar, kayıt
///   formdaki Kaydet ile olur.
library;

import 'dart:async';

import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';
import 'avatar_ai_consent_dialog.dart';
import 'avatar_ai_labels.dart';
import 'avatar_ai_widgets.dart';

/// Açma düğmesi (testler).
const Key avatarAiEnableKey = ValueKey('yz-avatar-ac');

/// Metin alanı (testler).
const Key avatarAiTextKey = ValueKey('yz-avatar-metin');

/// Öneri düğmesi (testler).
const Key avatarAiSuggestKey = ValueKey('yz-avatar-oner');

/// Tercihleri açan düğme (testler).
const Key avatarAiPrefsKey = ValueKey('yz-avatar-tercihler');

/// Durum iletisi (testler).
const Key avatarAiMessageKey = ValueKey('yz-avatar-ileti');

/// [index] sırasındaki önerinin "Seç" düğmesi (testler).
Key avatarAiApplyKey(int index) => ValueKey('yz-avatar-uygula-$index');

enum _Status { loading, off, closed, on }

/// Sonuçlar bu metin ölçeğine kadar yan yana sütunlarda, üstünde satırlarda
/// gösterilir.
const double _columnsMaxTextScale = 1.3;

/// Yapay zekâ avatar sekmesi.
class AvatarAiTab extends StatefulWidget {
  /// Sekme.
  const AvatarAiTab({
    required this.consent,
    required this.service,
    required this.request,
    required this.profileKey,
    super.key,
  });

  /// Onay yöneticisi.
  final AvatarConsentManager consent;

  /// Öneri hizmeti.
  final AvatarSuggestService service;

  /// Formun isteği (yaş, seçili avatar, seçim bildirimi).
  final AvatarTabRequest request;

  /// Profil anahtarı; değişirse widget yeniden kurulmalıdır (anahtarla).
  final String profileKey;

  @override
  State<AvatarAiTab> createState() => _AvatarAiTabState();
}

class _AvatarAiTabState extends State<AvatarAiTab> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  _Status _status = _Status.loading;
  bool _checking = false;
  bool _busy = false;
  bool _prefsOpen = false;

  /// Açma akışından kalan not (açılamadı, bilgilendirme güncellendi).
  String Function(OnlineLocalizations)? _notice;

  late AvatarKind _kind = _existingKind ?? AvatarKind.character;
  late String? _figure = _existing?.figureId;
  List<AvatarHobby> _hobbies = const [];
  List<AvatarColor> _colors = const [];
  AvatarStyle? _style;
  AvatarSuggestOutcome? _outcome;

  /// Geri çekmede ve tür değişince artar: süren işin sonucu atılır.
  int _generation = 0;

  /// Formda seçili birleşik karakter avatarı.
  CharacterSpec? get _existing => switch (widget.request.selected) {
    ComposedAvatar(spec: final CharacterSpec spec) => spec,
    _ => null,
  };

  AvatarKind? get _existingKind => switch (widget.request.selected) {
    ComposedAvatar(:final spec) => spec.kind,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    widget.consent.addListener(_onWithdraw);
    unawaited(_load());
  }

  @override
  void dispose() {
    widget.consent.removeListener(_onWithdraw);
    _text
      ..clear()
      ..dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    widget.consent.activate(widget.profileKey);
    AvatarConsentRecord? record;
    try {
      record = await widget.consent.record(widget.profileKey);
    } on Object catch (error) {
      debugPrint('Yapay zekâ avatarı: kayıt okunamadı (${error.runtimeType})');
    }
    if (!mounted) return;
    setState(() => _status = record == null ? _Status.off : _Status.on);
  }

  /// Onay geri çekildi: metin ve öneriler silinir.
  void _onWithdraw(String profileKey) {
    if (profileKey != widget.profileKey || !mounted) return;
    setState(() {
      _generation++;
      _text.clear();
      _outcome = null;
      _busy = false;
      _status = _Status.off;
    });
  }

  Future<void> _enable({String Function(OnlineLocalizations)? notice}) async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _notice = notice;
    });
    final result = await enableAvatarAi(
      context,
      consent: widget.consent,
      profileKey: widget.profileKey,
      age: widget.request.age,
      stillCurrent: () => mounted,
    );
    if (!mounted) return;
    setState(() {
      _checking = false;
      switch (result) {
        case AvatarAiEnableResult.enabled:
          _status = _Status.on;
          _notice = null;
        case AvatarAiEnableResult.cancelled:
          break;
        case AvatarAiEnableResult.disabled:
          _status = _Status.closed;
        case AvatarAiEnableResult.unavailable:
          _notice = (l10n) => l10n.avatarAiUnavailable;
      }
    });
  }

  Future<void> _suggest() async {
    if (_busy) return;
    _focus.unfocus();
    final generation = _generation;
    setState(() {
      _busy = true;
      _outcome = null;
    });
    AvatarSuggestOutcome outcome;
    try {
      outcome = await widget.service.suggest(
        profileKey: widget.profileKey,
        age: widget.request.age,
        kind: _kind,
        text: _text.text,
        preferences: AvatarPreferences(
          hobbies: _hobbies,
          colors: _colors,
          style: _style,
        ),
        session: AvatarLocalFields(
          figureId: _kind == AvatarKind.character ? _figure : null,
        ),
        existing: _existing,
      );
    } on Object catch (error) {
      debugPrint('Yapay zekâ avatarı: öneri alınamadı (${error.runtimeType})');
      outcome = const AvatarSuggestOutcome(
        AvatarSuggestionResult.rejected(AvatarSuggestReason.unavailable),
      );
    }
    if (!mounted) return;
    final reason = outcome.result.reason;
    // Onay eskidiyse hizmet onayı geri çekmiştir: politika yeniden sorulur
    // ve bilgilendirme gösterilir.
    if (reason == AvatarSuggestReason.disclosureOutdated) {
      setState(() {
        _busy = false;
        _status = _Status.off;
      });
      await _enable(notice: (l10n) => l10n.avatarAiOutdated);
      return;
    }
    if (generation != _generation) return;
    switch (reason) {
      case AvatarSuggestReason.disabled:
        setState(() {
          _busy = false;
          _status = _Status.closed;
        });
      case AvatarSuggestReason.consentRequired:
        setState(() {
          _busy = false;
          _status = _Status.off;
        });
        await _enable();
      case _:
        setState(() {
          _busy = false;
          _outcome = outcome;
        });
    }
  }

  void _append(String starter) {
    final current = _text.text.trimRight();
    final joint = current.isEmpty
        ? ''
        : (RegExp(r'[.!?,;:]$').hasMatch(current) ? ' ' : '. ');
    final next = '$current$joint$starter';
    if (next.characters.length > kAvatarMaxTextChars) return;
    _text.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    _focus.requestFocus();
  }

  void _selectKind(AvatarKind kind) {
    if (kind == _kind) return;
    setState(() {
      _kind = kind;
      // Süren isteğin sonucu eski türündür: atılır.
      _generation++;
      _busy = false;
      _outcome = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = OnlineLocalizations.of(context);
    final notice = _notice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: iy.spacing.m,
      children: switch (_status) {
        _Status.loading => [_note(l10n.avatarAiLoading)],
        _Status.off => [
          _note(l10n.avatarAiOffNote),
          if (notice != null) _message(notice(l10n)),
          if (_checking)
            Semantics(liveRegion: true, child: _note(l10n.avatarAiChecking)),
          IyButton(
            key: avatarAiEnableKey,
            label: l10n.avatarAiEnableButton,
            variant: IyButtonVariant.secondary,
            onCard: true,
            onPressed: _checking ? null : () => unawaited(_enable()),
          ),
        ],
        _Status.closed => [_message(l10n.avatarAiClosed)],
        _Status.on => _form(context, l10n),
      },
    );
  }

  Widget _note(String text) {
    final iy = IyTheme.of(context);
    return Text(
      text,
      style: iy.type.caption.copyWith(color: iy.colors.textMuted),
    );
  }

  /// Duyurulan durum iletisi.
  Widget _message(String text) {
    final iy = IyTheme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        key: avatarAiMessageKey,
        style: iy.type.label.copyWith(
          color: iy.colors.text,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  TextStyle get _headingStyle {
    final iy = IyTheme.of(context);
    return iy.type.label.copyWith(
      color: iy.colors.text,
      fontWeight: FontWeight.w800,
    );
  }

  Widget _heading(String text) =>
      Semantics(header: true, child: Text(text, style: _headingStyle));

  /// Başlık ve altındaki içerik.
  Widget _section(String title, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: IyTheme.of(context).spacing.s,
    children: [_heading(title), child],
  );

  Widget _chips<T>(
    Iterable<T> values, {
    required String Function(T) label,
    required bool Function(T) selected,
    required void Function(T, bool) onChanged,
  }) {
    final iy = IyTheme.of(context);
    return Wrap(
      spacing: iy.spacing.s,
      runSpacing: iy.spacing.s,
      children: [
        for (final value in values)
          IyChip(
            label: label(value),
            selected: selected(value),
            alwaysCheck: true,
            onChanged: (on) => setState(() => onChanged(value, on)),
          ),
      ],
    );
  }

  List<Widget> _form(BuildContext context, OnlineLocalizations l10n) {
    final iy = IyTheme.of(context);
    final outcome = _outcome;
    final kinds = [
      (AvatarKind.character, l10n.avatarAiKindCharacter),
      (AvatarKind.emblem, l10n.avatarAiKindEmblem),
    ];
    final figures = [
      for (final part in widget.service.catalog.partsIn(AvatarSlot.figure))
        part.id,
    ];
    return [
      _section(
        l10n.avatarAiKindLabel,
        AvatarAiChipPairs(
          labels: [for (final (_, label) in kinds) label],
          chipBuilder: (i) => IyChip(
            label: kinds[i].$2,
            selected: _kind == kinds[i].$1,
            alwaysCheck: true,
            centered: true,
            // Tek seçim: seçili hapa yeniden dokunmak değiştirmez.
            onChanged: (_) => _selectKind(kinds[i].$1),
          ),
        ),
      ),
      if (_kind == AvatarKind.character) ...[
        _section(
          l10n.avatarAiFigureTitle,
          AvatarAiChipPairs(
            labels: [for (final id in figures) figureLabel(l10n, id)],
            chipBuilder: (i) => IyChip(
              label: figureLabel(l10n, figures[i]),
              selected: _figure == figures[i],
              alwaysCheck: true,
              centered: true,
              onChanged: (_) => setState(() => _figure = figures[i]),
            ),
          ),
        ),
        _note(l10n.avatarAiDeviceNote),
      ],
      Text(
        l10n.avatarAiFieldNote,
        style: iy.type.body.copyWith(color: iy.colors.text),
      ),
      IyTextField(
        key: avatarAiTextKey,
        label: l10n.avatarAiFieldLabel,
        labelStyle: _headingStyle,
        hint: l10n.avatarAiFieldHint,
        controller: _text,
        focusNode: _focus,
        maxLength: kAvatarMaxTextChars,
        minLines: 3,
        maxLines: 6,
        textInputAction: TextInputAction.done,
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
      ),
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: _text,
        builder: (context, value, _) {
          final count = value.text.characters.length;
          return Text(
            l10n.avatarAiCounter(count, kAvatarMaxTextChars),
            textAlign: TextAlign.end,
            semanticsLabel: l10n.avatarAiCounterLabel(
              count,
              kAvatarMaxTextChars,
            ),
            style: iy.type.caption.copyWith(color: iy.colors.textMuted),
          );
        },
      ),
      _privacyBox(l10n),
      // Yalnız yazmaya yardım eder; öneri üretmez.
      _section(
        l10n.avatarAiStartTitle,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: iy.spacing.s,
          children: [
            for (final (label, starter) in [
              (l10n.avatarAiExampleJob, l10n.avatarAiStarterJob),
              (l10n.avatarAiExampleFreeTime, l10n.avatarAiStarterFreeTime),
              (l10n.avatarAiExampleColors, l10n.avatarAiStarterColors),
            ])
              AvatarAiStarterButton(
                label: label,
                onPressed: () => _append(starter),
              ),
          ],
        ),
      ),
      IyButton(
        key: avatarAiPrefsKey,
        label: _prefsOpen ? l10n.avatarAiPrefsHide : l10n.avatarAiPrefsShow,
        variant: IyButtonVariant.text,
        onCard: true,
        onPressed: () => setState(() => _prefsOpen = !_prefsOpen),
      ),
      if (_prefsOpen) ..._preferences(l10n),
      IyButton(
        key: avatarAiSuggestKey,
        label: l10n.avatarAiSuggest,
        onPressed: _busy ? null : () => unawaited(_suggest()),
      ),
      // Dönen gösterge yok: kısa ve duyurulan bir ileti ("hareketi azalt"
      // ayarında da aynı).
      if (_busy)
        Semantics(liveRegion: true, child: _note(l10n.avatarAiWorking)),
      if (outcome != null) ..._results(l10n, outcome),
    ];
  }

  Widget _privacyBox(OnlineLocalizations l10n) {
    final iy = IyTheme.of(context);
    final style = iy.type.caption.copyWith(color: iy.colors.text);
    return AvatarAiSoftBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: iy.spacing.s,
        children: [
          IyGlyphIcon(
            IyGlyph.lock,
            size: IyDetail.profileRowGlyphSize,
            color: iy.colors.text,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: iy.spacing.xs,
              children: [
                Text(l10n.avatarAiPrivacyNever, style: style),
                Text(l10n.avatarAiDialogDeviceOnly, style: style),
                Text(l10n.avatarAiDialogLimits, style: style),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _preferences(OnlineLocalizations l10n) => [
    _note(l10n.avatarAiPrefsNote),
    _heading(l10n.avatarAiHobbiesTitle),
    _chips<AvatarHobby>(
      AvatarHobby.values,
      label: (h) => hobbyLabel(l10n, h),
      selected: _hobbies.contains,
      onChanged: (h, on) =>
          _hobbies = on ? [..._hobbies, h] : ([..._hobbies]..remove(h)),
    ),
    _heading(l10n.avatarAiColorsTitle),
    _chips<AvatarColor>(
      AvatarColor.values,
      label: (color) => colorLabel(l10n, color),
      selected: _colors.contains,
      onChanged: (color, on) =>
          _colors = on ? [..._colors, color] : ([..._colors]..remove(color)),
    ),
    _heading(l10n.avatarAiStyleTitle),
    _chips<AvatarStyle>(
      AvatarStyle.values,
      label: (style) => styleLabel(l10n, style),
      selected: (style) => _style == style,
      onChanged: (style, on) => _style = on ? style : null,
    ),
  ];

  /// Normal metin ölçeğinde eşit sütunlar; büyük ölçekte ya da dar alanda
  /// satırlar.
  Widget _suggestionList(List<AvatarSuggestion> suggestions) {
    final iy = IyTheme.of(context);
    final fontSize = iy.type.label.fontSize!;
    final scale = MediaQuery.textScalerOf(context).scale(fontSize) / fontSize;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            scale <= _columnsMaxTextScale &&
            constraints.maxWidth >=
                suggestions.length * IyComposerSizes.cardPreview +
                    (suggestions.length - 1) * iy.spacing.s;
        final items = [
          for (final (index, suggestion) in suggestions.indexed)
            _Suggestion(
              index: index,
              suggestion: suggestion,
              chosen: switch (widget.request.selected) {
                ComposedAvatar(:final spec) => spec == suggestion.spec,
                _ => false,
              },
              column: columns,
              showSource: _sharedSource(suggestions) == null,
              onApply: () =>
                  widget.request.onSelected(ComposedAvatar(suggestion.spec)),
            ),
        ];
        if (columns) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: iy.spacing.s,
            children: [for (final item in items) Expanded(child: item)],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: iy.spacing.m,
          children: items,
        );
      },
    );
  }

  List<Widget> _results(
    OnlineLocalizations l10n,
    AvatarSuggestOutcome outcome,
  ) {
    final iy = IyTheme.of(context);
    final result = outcome.result;
    final suggestions = result.suggestions;
    final message = outcomeMessage(l10n, outcome);
    return [
      if (message != null) _message(message),
      if (outcome.keptOnDevice && suggestions.isNotEmpty)
        _note(l10n.avatarAiKeptOnDevice),
      if (suggestions.isNotEmpty) ...[
        // Ana düğmenin gölgesi başlığa değmesin.
        SizedBox(height: iy.spacing.xxs),
        _heading(l10n.avatarAiResultsTitle),
        // Kaynaklar aynıysa etiket bir kez yazılır.
        if (_sharedSource(suggestions) case final source?)
          _note(sourceLabel(l10n, source)),
        _suggestionList(suggestions),
        Text(
          l10n.avatarAiSaveNote,
          style: iy.type.caption.copyWith(color: iy.colors.textMuted),
        ),
        if (result.status == AvatarSuggestStatus.partial)
          _note(l10n.avatarAiPartial),
      ],
    ];
  }
}

AvatarSuggestionSource? _sharedSource(List<AvatarSuggestion> suggestions) =>
    suggestions.every((s) => s.source == suggestions.first.source)
    ? suggestions.first.source
    : null;

/// Bir öneri: avatar ve "Seç" / "Seçildi". [column] ise dikey (eşit
/// sütunlar), değilse satır. [showSource] kaynaklar farklıysa etiketi yazar.
class _Suggestion extends StatelessWidget {
  const _Suggestion({
    required this.index,
    required this.suggestion,
    required this.chosen,
    required this.onApply,
    required this.column,
    required this.showSource,
  });

  final int index;
  final AvatarSuggestion suggestion;
  final bool chosen;
  final VoidCallback onApply;
  final bool column;
  final bool showSource;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = OnlineLocalizations.of(context);
    final c = iy.colors;
    final number = index + 1;
    final avatar = IyAvatar(
      source: ComposedAvatar(suggestion.spec),
      size: IyComposerSizes.cardPreview,
      semanticLabel: l10n.avatarAiSuggestionLabel(number),
    );
    final source = showSource
        ? Text(
            sourceLabel(l10n, suggestion.source),
            textAlign: column ? TextAlign.center : TextAlign.start,
            style: iy.type.caption.copyWith(color: c.textMuted),
          )
        : null;
    final action = chosen
        ? ConstrainedBox(
            constraints: BoxConstraints(minHeight: iy.spacing.minTarget),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: iy.spacing.xs,
              children: [
                IyGlyphIcon(
                  IyGlyph.check,
                  size: IyDetail.profileRowGlyphSize,
                  color: c.text,
                ),
                Flexible(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.avatarAiApplied,
                      style: iy.type.label.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        : IyButton(
            key: avatarAiApplyKey(index),
            label: l10n.avatarAiApply,
            semanticLabel: l10n.avatarAiApplyLabel(number),
            variant: IyButtonVariant.secondary,
            size: IyButtonSize.compact,
            onCard: true,
            expand: column,
            onPressed: onApply,
          );
    if (column) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: iy.spacing.s,
        children: [avatar, action, ?source],
      );
    }
    return Row(
      spacing: iy.spacing.l,
      children: [
        avatar,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: iy.spacing.xs,
            children: [?source, action],
          ),
        ),
      ],
    );
  }
}
