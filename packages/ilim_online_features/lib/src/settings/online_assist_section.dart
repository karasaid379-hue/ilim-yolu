/// Profil ekranındaki "Çevrimiçi anlama" bölümü (ADR 0023 §1–§3).
///
/// - Yalnız profil yaşı **18 ve üstü** iken görünür. 18 altında ve yaşı
///   bilinmeyen profilde bölüm hiç çizilmez; saklı bir onay varsa silinir.
/// - Varsayılan kapalıdır. Açmak için sunucu politikası alınır (sağlayıcının
///   adı ve güncel bilgilendirme sürümü), onay diyaloğu gösterilir ve
///   kullanıcı açıkça onaylarsa açılır. Politika alınamaz ya da izin
///   vermezse açılmaz ve kısa bir not gösterilir.
/// - Kapatmak tek dokunuştur; onay sorulmaz.
/// - Ayar okunana kadar "açık" ya da "kapalı" denmez; politika beklenirken
///   bekleme notu gösterilir ve ekran okuyucuya duyurulur.
/// - Bölüm görüntülenirken ağ çağrısı yapılmaz; yalnız açma dokunuşunda
///   politika istenir.
/// - Onay diyaloğu bu istemcinin ARB metnidir ([kClientDisclosureVersion]).
///   Sunucunun bilgilendirme sürümü ya da sağlayıcı adı bu metinle
///   uyuşmazsa açma kullanılamaz ve onay kaydedilmez.
/// - Onay, diyalogda gösterilen sağlayıcının görünen adıyla birlikte
///   saklanır (yönetici kararı 2026-12-20). Sunucunun sağlayıcısı sonradan
///   değişirse onay eskir: ilk Rehber isteğinde ayar kapanır ve yeniden
///   açmak yeni onay ister.
/// - Cihazdaki profillerden yaşı 18'in altına düşen ya da yaşı bilinmeyen
///   her birinin (etkin olmayanlar dahil) saklı onayı silinir.
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_features/module_api.dart';
import 'package:ilim_online_contracts/ilim_online_contracts.dart';
import 'package:ilim_online_data/ilim_online_data.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/online_localizations.dart';
import '../l10n/online_l10n_scope.dart';
import 'online_assist_consent_dialog.dart';

/// Bölümün anahtarı (testler).
const Key onlineAssistSectionKey = ValueKey('cevrimici-anlama');

/// Aç/kapa anahtarının anahtarı (testler).
const Key onlineAssistSwitchKey = ValueKey('cevrimici-anlama-anahtar');

/// Durum notunun anahtarı (testler).
const Key onlineAssistNoteKey = ValueKey('cevrimici-anlama-not');

/// "Açılamıyor" notunun anahtarı (testler).
const Key onlineAssistUnavailableKey = ValueKey('cevrimici-anlama-yok');

/// Geliştirici önizlemesi bağlantısının anahtarı (testler).
const Key onlineAssistDevPreviewKey = ValueKey('cevrimici-anlama-onizleme');

/// "Çevrimiçi anlama" bölümü.
class OnlineAssistSection extends ConsumerStatefulWidget {
  /// Bölüm. [devPreviewPath] verilirse (yalnız debug) önizleme bağlantısı
  /// görünür.
  /// [disclosedProviders] verilmezse yapıya göre izin listesi kullanılır
  /// ([clientDisclosedProviders], `kDebugMode`).
  const OnlineAssistSection({
    required this.store,
    required this.api,
    this.devPreviewPath,
    this.disclosedProviders,
    super.key,
  });

  /// Profil başına ayar.
  final OnlineAssistSettingsStore store;

  /// Sunucu politikası için uç.
  final AssistantApi api;

  /// Geliştirici önizlemesinin yolu; `null` ise bağlantı yok.
  final String? devPreviewPath;

  /// İstemcinin bilgilendirmesinde adı geçebilen sağlayıcılar.
  final Set<String>? disclosedProviders;

  @override
  ConsumerState<OnlineAssistSection> createState() =>
      _OnlineAssistSectionState();
}

class _OnlineAssistSectionState extends ConsumerState<OnlineAssistSection> {
  ModuleProfile? _profile;
  OnlineAssistSettings? _settings;
  bool _busy = false;
  bool _unavailable = false;

  @override
  void initState() {
    super.initState();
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

  /// Etkin olmayanlar dahil, yaşı 18'in altına düşen profillerin onayını
  /// siler (ADR 0023 §2).
  Future<void> _revokeIneligible(List<ModuleProfile>? profiles) async {
    if (profiles == null) return;
    try {
      await OnlineAssistPolicy.revokeIneligible(widget.store, [
        for (final p in profiles) (profileKey: p.key, age: p.age),
      ]);
    } on Object catch (error) {
      debugPrint('Çevrimiçi anlama: onay silinemedi (${error.runtimeType})');
    }
  }

  /// Etkin profil değişince ayarı yeniden okur; yaş 18'in altındaysa saklı
  /// onayı siler (ADR 0023 §2).
  Future<void> _sync(ModuleProfile? profile) async {
    if (profile == _profile && _settings != null) return;
    _profile = profile;
    if (mounted) {
      setState(() {
        _settings = null;
        _unavailable = false;
      });
    }
    if (profile == null) return;
    final settings = await OnlineAssistPolicy.readChecked(
      widget.store,
      profileKey: profile.key,
      age: profile.age,
    );
    if (!mounted || _profile != profile) return;
    setState(() => _settings = settings);
  }

  bool _current(ModuleProfile profile) =>
      mounted && ref.read(moduleProfileProvider) == profile;

  Future<void> _toggle(ModuleProfile profile, bool on) async {
    setState(() {
      _busy = true;
      _unavailable = false;
    });
    try {
      if (on) {
        await _enable(profile);
      } else {
        await widget.store.disable(profile.key);
      }
      if (!_current(profile)) return;
      final settings = await OnlineAssistPolicy.readChecked(
        widget.store,
        profileKey: profile.key,
        age: profile.age,
      );
      if (_current(profile)) setState(() => _settings = settings);
    } on Object catch (error) {
      // Ayrıntı loglanmaz; yalnız tür.
      debugPrint('Çevrimiçi anlama: ayar yazılamadı (${error.runtimeType})');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _enable(ModuleProfile profile) async {
    final call = await widget.api.policy();
    if (!_current(profile)) return;
    final server = call is AssistantCallOk<AssistantPolicy> ? call.value : null;
    final providers =
        widget.disclosedProviders ??
        clientDisclosedProviders(debug: kDebugMode);
    // Yeni onayla açılsaydı izin verilir miydi: dar olan kural.
    // Diyalog bu istemcinin metnidir: sunucu başka bir sürüm ya da sağlayıcı
    // bildiriyorsa onay alınmaz.
    final allowed =
        server != null &&
        clientSupportsDisclosure(server, providers: providers) &&
        OnlineAssistPolicy.decide(
          age: profile.age,
          settings: OnlineAssistSettings(
            enabled: true,
            acceptedDisclosureVersion: server.disclosureVersion,
            acceptedProviderName: server.providerDisplayName,
          ),
          server: server,
          providers: providers,
        ).isAllowed;
    if (!allowed) {
      setState(() => _unavailable = true);
      return;
    }
    if (!mounted) return;
    final accepted = await showOnlineAssistConsent(
      context,
      providerName: server.providerDisplayName,
    );
    if (!accepted || !_current(profile)) return;
    // Onay, diyalogda adı gösterilen sağlayıcıya bağlıdır.
    await widget.store.enable(
      profile.key,
      disclosureVersion: kClientDisclosureVersion,
      providerName: server.providerDisplayName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(moduleProfileProvider);
    if (profile == null || !OnlineAssistPolicy.ageAllows(profile.age)) {
      return const SizedBox.shrink();
    }
    final settings = _settings;
    final loaded = settings != null && _profile == profile;
    final on = loaded && settings.enabled && settings.hasConsent;
    final state = !loaded
        ? _SectionState.loading
        : _busy
        ? _SectionState.checking
        : on
        ? _SectionState.on
        : _SectionState.off;
    return OnlineL10nScope(
      child: _SectionBody(
        state: state,
        onChanged: !loaded || _busy
            ? null
            : (value) => unawaited(_toggle(profile, value)),
        unavailable: _unavailable,
        devPreviewPath: widget.devPreviewPath,
      ),
    );
  }
}

/// Bölümün görünen durumu.
enum _SectionState {
  /// Ayar henüz okunmadı: açık ya da kapalı denmez.
  loading,

  /// Açma dokunuşundan sonra sunucu politikası bekleniyor.
  checking,

  /// Açık.
  on,

  /// Kapalı.
  off,
}

class _SectionBody extends StatelessWidget {
  const _SectionBody({
    required this.state,
    required this.onChanged,
    required this.unavailable,
    required this.devPreviewPath,
  });

  final _SectionState state;
  final ValueChanged<bool>? onChanged;
  final bool unavailable;
  final String? devPreviewPath;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = OnlineLocalizations.of(context);
    final c = iy.colors;
    final path = devPreviewPath;
    final note = switch (state) {
      _SectionState.loading => l10n.onlineAssistLoadingNote,
      _SectionState.checking => l10n.onlineAssistCheckingNote,
      _SectionState.on => l10n.onlineAssistOnNote,
      _SectionState.off => l10n.onlineAssistOffNote,
    };
    final noteText = Text(
      note,
      key: onlineAssistNoteKey,
      style: iy.type.caption.copyWith(color: c.textMuted),
    );
    return IySurface(
      key: onlineAssistSectionKey,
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
              // Simge başlığın ilk satırıyla hizalı (üstten).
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
                        l10n.onlineAssistTitle,
                        style: iy.type.body.copyWith(
                          color: c.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // Bekleme notu ekran okuyucuya duyurulur; öteki notlar
                    // anahtarın ipucu olarak okunur (iki kez okunmaz).
                    if (state == _SectionState.checking)
                      Semantics(liveRegion: true, child: noteText)
                    else
                      ExcludeSemantics(child: noteText),
                  ],
                ),
              ),
              MergeSemantics(
                child: Semantics(
                  hint: state == _SectionState.checking ? null : note,
                  child: IySwitch(
                    key: onlineAssistSwitchKey,
                    value: state == _SectionState.on,
                    onChanged: onChanged,
                    semanticLabel: l10n.onlineAssistTitle,
                  ),
                ),
              ),
            ],
          ),
          if (unavailable)
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.onlineAssistUnavailable,
                key: onlineAssistUnavailableKey,
                style: iy.type.caption.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (path != null)
            IyButton(
              key: onlineAssistDevPreviewKey,
              label: l10n.onlineAssistDevPreviewLink,
              variant: IyButtonVariant.secondary,
              size: IyButtonSize.compact,
              onPressed: () => unawaited(GoRouter.of(context).push(path)),
            ),
        ],
      ),
    );
  }
}
