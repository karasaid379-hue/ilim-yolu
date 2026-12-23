/// Profil ekranındaki "Yapay zekâ avatarı" bölümü (B6-E3; plan §3, §4.1).
///
/// - Yalnız profil yaşı **18 ve üstü** iken görünür; 18 altında ve yaşı
///   bilinmeyen profilde hiç çizilmez ve hiçbir ağ çağrısı yapılmaz.
/// - Cihazdaki profillerden yaşı 18'in altına düşen her birinin avatar onayı
///   geri çekilir (etkin olmayanlar dahil).
/// - Varsayılan kapalıdır. Açmak bilgilendirmeyi ve açık onayı ister;
///   kapatmak tek dokunuştur ve onayı geri çeker (plan §3.2 sırası). Kayıt
///   silinemezse "Kapatılamadı, yeniden dene." görünür ve anahtar açık kalır;
///   yeniden dokunmak silmeyi yeniden dener.
/// - Bölüm görüntülenirken ağ çağrısı yapılmaz; yalnız cihazdaki kayıt
///   okunur.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';
import '../l10n/online_l10n_scope.dart';
import 'avatar_ai_consent_dialog.dart';

/// Bölümün anahtarı (testler).
const Key avatarAiSectionKey = ValueKey('yz-avatar-bolum');

/// Aç/kapa anahtarı (testler).
const Key avatarAiSwitchKey = ValueKey('yz-avatar-anahtar');

/// Durum notu (testler).
const Key avatarAiSectionNoteKey = ValueKey('yz-avatar-bolum-not');

/// "Açılamıyor" notu (testler).
const Key avatarAiSectionNoticeKey = ValueKey('yz-avatar-bolum-uyari');

/// "Yapay zekâ avatarı" bölümü.
class AvatarAiSection extends ConsumerStatefulWidget {
  /// Bölüm.
  const AvatarAiSection({required this.consent, super.key});

  /// Onay yöneticisi.
  final AvatarConsentManager consent;

  @override
  ConsumerState<AvatarAiSection> createState() => _AvatarAiSectionState();
}

enum _Notice { none, disabled, unavailable }

class _AvatarAiSectionState extends ConsumerState<AvatarAiSection> {
  ModuleProfile? _profile;

  /// `null`: kayıt henüz okunmadı.
  bool? _on;
  bool _busy = false;
  _Notice _notice = _Notice.none;

  @override
  void initState() {
    super.initState();
    widget.consent.addChangeListener(_reread);
    ref
      ..listenManual<ModuleProfile?>(
        moduleProfileProvider,
        (_, next) => unawaited(_sync(next)),
        fireImmediately: true,
      )
      ..listenManual<AsyncValue<List<ModuleProfile>>>(
        moduleDeviceProfilesProvider,
        (_, next) => unawaited(_revokeIneligible(next.value)),
        fireImmediately: true,
      );
  }

  @override
  void dispose() {
    widget.consent.removeChangeListener(_reread);
    super.dispose();
  }

  void _reread() {
    final profile = _profile;
    if (mounted && profile != null) unawaited(_read(profile));
  }

  Future<void> _revokeIneligible(List<ModuleProfile>? profiles) async {
    if (profiles == null) return;
    try {
      await widget.consent.revokeIneligible([
        for (final p in profiles) (profileKey: p.key, age: p.age),
      ]);
    } on Object catch (error) {
      debugPrint('Yapay zekâ avatarı: onay silinemedi (${error.runtimeType})');
    }
  }

  Future<void> _sync(ModuleProfile? profile) async {
    if (profile == _profile && _on != null) return;
    _profile = profile;
    if (mounted) {
      setState(() {
        _on = null;
        _notice = _Notice.none;
      });
    }
    if (profile == null) return;
    widget.consent.activate(profile.key);
    await _read(profile);
  }

  Future<void> _read(ModuleProfile profile) async {
    // 18 altında kayıt okunmaz bile: bölüm çizilmez.
    if (!avatarAgeAllows(profile.age)) return;
    var on = false;
    try {
      // Kayıt silinemediyse anahtar açık kalır: yeniden denenebilsin.
      on =
          widget.consent.removalFailed(profile.key) ||
          await widget.consent.record(profile.key) != null;
    } on Object catch (error) {
      debugPrint('Yapay zekâ avatarı: kayıt okunamadı (${error.runtimeType})');
    }
    if (mounted && _profile == profile) setState(() => _on = on);
  }

  bool _current(ModuleProfile profile) =>
      mounted && ref.read(moduleProfileProvider) == profile;

  Future<void> _toggle(ModuleProfile profile, bool on) async {
    setState(() {
      _busy = true;
      _notice = _Notice.none;
    });
    try {
      if (on) {
        final result = await enableAvatarAi(
          context,
          consent: widget.consent,
          profileKey: profile.key,
          age: profile.age,
          stillCurrent: () => _current(profile),
        );
        if (!_current(profile)) return;
        setState(() {
          _notice = switch (result) {
            AvatarAiEnableResult.disabled => _Notice.disabled,
            AvatarAiEnableResult.unavailable => _Notice.unavailable,
            AvatarAiEnableResult.enabled ||
            AvatarAiEnableResult.cancelled => _Notice.none,
          };
        });
      } else {
        await widget.consent.withdraw(profile.key);
      }
      await _read(profile);
    } on Object catch (error) {
      debugPrint('Yapay zekâ avatarı: ayar yazılamadı (${error.runtimeType})');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(moduleProfileProvider);
    if (profile == null || !avatarAgeAllows(profile.age)) {
      return const SizedBox.shrink();
    }
    final on = _profile == profile ? _on : null;
    return OnlineL10nScope(
      child: Builder(builder: (context) => _body(context, profile, on)),
    );
  }

  Widget _body(BuildContext context, ModuleProfile profile, bool? on) {
    final iy = IyTheme.of(context);
    final l10n = OnlineLocalizations.of(context);
    final c = iy.colors;
    final checking = _busy && on == false;
    final closeFailed = on != null && widget.consent.removalFailed(profile.key);
    final note = closeFailed
        ? l10n.avatarAiCloseFailed
        : on == null
        ? l10n.avatarAiLoading
        : checking
        ? l10n.avatarAiChecking
        : on
        ? l10n.avatarAiSectionOn
        : l10n.avatarAiSectionOff;
    final noteText = Text(
      note,
      key: avatarAiSectionNoteKey,
      style: iy.type.caption.copyWith(color: c.textMuted),
    );
    final notice = switch (_notice) {
      _ when closeFailed => l10n.avatarAiCloseFailed,
      _Notice.none => null,
      _Notice.disabled => l10n.avatarAiClosed,
      _Notice.unavailable => l10n.avatarAiUnavailable,
    };
    return IySurface(
      key: avatarAiSectionKey,
      radius: BorderRadius.circular(iy.radii.tile),
      padding: EdgeInsets.symmetric(
        horizontal: iy.spacing.l,
        vertical: iy.spacing.m,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: iy.spacing.s,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: iy.spacing.m,
            children: [
              Padding(
                padding: EdgeInsets.only(top: iy.spacing.xxs),
                child: IyGlyphIcon(
                  IyGlyph.sparkle,
                  size: IyDetail.profileRowGlyphSize,
                  color: c.text,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.avatarAiSectionTitle,
                        style: iy.type.body.copyWith(
                          color: c.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // Bekleme notu duyurulur; öteki notlar anahtarın ipucu
                    // olarak okunur (iki kez okunmaz).
                    if (checking)
                      Semantics(liveRegion: true, child: noteText)
                    // Kapatılamadıysa ileti aşağıda duyurulur.
                    else if (!closeFailed)
                      ExcludeSemantics(child: noteText),
                  ],
                ),
              ),
              MergeSemantics(
                child: Semantics(
                  hint: checking ? null : note,
                  child: IySwitch(
                    key: avatarAiSwitchKey,
                    value: on ?? false,
                    onChanged: on == null || _busy
                        ? null
                        : (value) => unawaited(_toggle(profile, value)),
                    semanticLabel: l10n.avatarAiSectionTitle,
                  ),
                ),
              ),
            ],
          ),
          if (notice != null)
            Semantics(
              liveRegion: true,
              child: Text(
                notice,
                key: avatarAiSectionNoticeKey,
                style: iy.type.caption.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
