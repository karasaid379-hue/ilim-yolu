/// Profil düzenleme ve silme.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../common/controls.dart';
import '../common/ilim_dialog.dart';
import '../common/ilim_page.dart';
import '../common/labels.dart';
import '../data/data_providers.dart';
import '../module/avatar_tab_module.dart';
import '../module/module_profile.dart';
import '../routing/paths.dart';
import '../session/hooks.dart';
import '../session/profile_providers.dart';
import 'avatar/avatar_picker_slots.dart';
import 'profile_age_field.dart';

/// Ad alanının anahtarı (testler).
const Key profileEditNameKey = ValueKey('duzenle-ad');

/// Yaş alanının anahtarı (testler).
const Key profileEditAgeKey = ValueKey('duzenle-yas');

/// "Yaşı değiştir" düğmesinin anahtarı (testler).
const Key profileAgeChangeKey = ValueKey('duzenle-yas-degistir');

/// Kaydet düğmesinin anahtarı (testler).
const Key profileEditSaveKey = ValueKey('duzenle-kaydet');

/// "Profili sil" düğmesinin anahtarı (testler).
const Key profileDeleteKey = ValueKey('duzenle-sil');

/// Silme onayındaki "Sil" düğmesinin anahtarı (testler).
const Key profileDeleteConfirmKey = ValueKey('duzenle-sil-onay');

/// Silme onayında vazgeç düğmesinin anahtarı (testler).
const Key profileDeleteCancelKey = ValueKey('duzenle-sil-vazgec');

/// Profil düzenleme.
///
/// - Ad ve avatar kapısızdır; tema Görünüm sayfasındadır (kapısız).
/// - Yaş ve silme ebeveyn kapısından geçer. Yaş değişince seviye depoda
///   yeniden hesaplanır; tema "Otomatik" ise yaşa göre yeniden seçilir.
/// - Silme, onaydan sonra profili ve ona bağlı verileri bu cihazdaki
///   veritabanından kaldırır.
class ProfileEditScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const ProfileEditScreen({required this.profileId, super.key});

  /// Düzenlenen profil.
  final int profileId;

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  Profile? _profile;

  /// Kullanıcının bu ekranda **açıkça** seçtiği avatar (yerleşik ya da elle
  /// kurulmuş); `null` = avatara dokunulmadı (kayıttaki ham değer aynen
  /// kalır).
  AvatarSource? _picked;

  /// Bu ekranda son kurulan birleşik avatar; `null` ise kayıttaki geçerlidir.
  /// Başka bir avatar seçilse de oluşturucu buradan açılır.
  AvatarSpec? _built;
  bool _ageUnlocked = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(_changed);
    _age.addListener(_changed);
    _load();
  }

  void _changed() => setState(() {});

  Future<void> _load() async {
    final profile = await ref
        .read(profileRepositoryProvider)
        .byId(widget.profileId);
    if (!mounted) return;
    if (profile == null) {
      context.go(profilePath);
      return;
    }
    setState(() {
      _profile = profile;
      _name.text = profile.name;
      _age.text = '${profile.age}';
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  int? get _ageValue {
    final value = int.tryParse(_age.text);
    return value != null && AgeRules.isValidAge(value) ? value : null;
  }

  bool get _valid =>
      _profile != null &&
      AgeRules.checkName(_name.text) == null &&
      _ageValue != null;

  Future<void> _unlockAge() async {
    final passed = await ref
        .read(parentGateProvider)
        .confirm(context, ParentGateAction.editAge);
    if (passed != null && mounted) setState(() => _ageUnlocked = true);
  }

  /// Çakışmadan sonra profili yeniden yükler; yazılan ad ve yaş korunur,
  /// avatar seçimi sıfırlanır (kullanıcı yeni değeri görüp yeniden seçer).
  Future<void> _reloadAfterConflict() async {
    final fresh = await ref
        .read(profileRepositoryProvider)
        .byId(widget.profileId);
    if (!mounted) return;
    if (fresh == null) {
      context.go(profilePath);
      return;
    }
    setState(() {
      _profile = fresh;
      _picked = null;
      _built = null;
    });
  }

  /// Kayıttaki avatarın seçicideki karşılığı; okunamayan kayıtta `null`
  /// (hiçbir hücre seçili değildir).
  static AvatarSource? _stored(Profile profile) {
    final stored = StoredAvatar.parse(profile.avatarId);
    return stored is StoredUnreadable ? null : stored.toDisplaySource();
  }

  /// Kayıttaki birleşik avatarın ham belirtimi; yoksa `null`.
  static AvatarSpec? _storedSpec(Profile profile) =>
      switch (StoredAvatar.parse(profile.avatarId)) {
        StoredComposed(:final spec) => spec,
        _ => null,
      };

  /// Seçimin saklanacak değeri; yazılamıyorsa `null`. Kayıttaki kaldırılmış
  /// parçalar korunabilir.
  static String? _encode(AvatarSource source, Profile profile) =>
      switch (source) {
        BuiltInAvatar(:final id) => id.slug,
        ComposedAvatar(:final spec) => encodeComposedForWrite(
          spec,
          keeping: _storedSpec(profile),
        ),
        ImageAvatar() => null,
      };

  void _pick(AvatarSource source) {
    // Seçim, ekran kapandıktan sonra (oluşturucu ya da modül sekmesinden)
    // gelebilir.
    if (!mounted) return;
    setState(() {
      _picked = source;
      if (source case ComposedAvatar(:final spec)) _built = spec;
    });
  }

  /// "Kurduğun avatarı kullan": kayıttaki avatara dönüş yazma gerektirmez.
  void _reuseBuilt() {
    if (!mounted) return;
    final built = _built;
    setState(() => _picked = built == null ? null : ComposedAvatar(built));
  }

  /// Seçilen yeni avatarı yazar. Başarısızsa kullanıcıya haber verir ve
  /// `false` döner; hiçbir şey kaydedilmez, mevcut avatar ve ham değer
  /// değişmez.
  Future<bool> _saveAvatar(
    Profile profile,
    String next,
    AppLocalizations l10n,
    ScaffoldMessengerState messenger,
  ) async {
    final result = await ref
        .read(activeProfileProvider.notifier)
        .updateAvatar(profile.id, expected: profile.avatarId, next: next);
    if (!mounted) return false;
    switch (result) {
      case AvatarUpdateResult.updated:
        // Sonraki adım (ad kaydı) başarısız olsa da ekran tutarlı kalsın:
        // beklenen ham değer artık yeni değerdir.
        setState(() {
          _profile = profile.copyWith(avatarId: next);
          _picked = null;
        });
        return true;
      case AvatarUpdateResult.conflict:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.profileAvatarConflict)),
        );
        await _reloadAfterConflict();
      case AvatarUpdateResult.notFound:
      case AvatarUpdateResult.invalid:
        messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaveError)));
    }
    return false;
  }

  Future<void> _save() async {
    final profile = _profile;
    final age = _ageValue;
    if (!_valid || profile == null || age == null || _busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      var current = profile;
      final picked = _picked;
      // Avatar yalnız kullanıcı açıkça seçtiyse ve değer farklıysa yazılır; ad
      // ve yaş kaydı avatara dokunmaz. Avatar yazılamazsa hiçbir şey
      // kaydedilmez (ad değişikliği dahil).
      if (picked != null) {
        final next = _encode(picked, profile);
        if (next == null) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.profileSaveError)),
          );
          setState(() => _busy = false);
          return;
        }
        if (next != profile.avatarId) {
          if (!await _saveAvatar(profile, next, l10n, messenger)) {
            if (mounted) setState(() => _busy = false);
            return;
          }
          current = _profile ?? profile;
        }
      }
      await ref
          .read(activeProfileProvider.notifier)
          .save(
            current.copyWith(
              name: _name.text,
              // Yaş yalnızca kapıdan geçildiyse değişir.
              age: _ageUnlocked ? age : current.age,
            ),
          );
      if (!mounted) return;
      context.canPop() ? context.pop() : context.go(profilePath);
    } on Object catch (error) {
      // Ad ve yaş loglanmaz; yalnızca hata türü.
      debugPrint('Profil kaydedilemedi (${error.runtimeType})');
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaveError)));
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final profile = _profile;
    if (profile == null || _busy) return;
    final passed = await ref
        .read(parentGateProvider)
        .confirm(context, ParentGateAction.deleteProfile);
    if (passed == null || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _DeleteDialog(name: profile.name),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    var deleted = false;
    try {
      await runGuarded(context, () async {
        await ref.read(activeProfileProvider.notifier).delete(profile.id);
        deleted = true;
      });
    } finally {
      if (mounted && !deleted) setState(() => _busy = false);
    }
    if (!deleted || !mounted) return;
    // Profil kalmadıysa yönlendirme profil oluşturmayı açar (ilk profil
    // kapısızdır).
    context.go(
      ref.read(activeProfileProvider) == null ? profileCreatePath : profilePath,
    );
  }

  Widget _picker(BuildContext context, Profile profile) {
    final selected = _picked ?? _stored(profile);
    final moduleTab = moduleAvatarTab(
      context,
      ref,
      AvatarTabRequest(
        age: profile.age,
        profileId: profile.id,
        profileKey: moduleProfileKey(profile),
        selected: selected,
        onSelected: _pick,
      ),
    );
    return IyAvatarPicker(
      selectedSource: selected,
      onSourceSelected: _pick,
      composerBuilder: (context, tab) => avatarComposerTab(
        context,
        tab,
        built: _built ?? _storedSpec(profile),
        onReuse: _reuseBuilt,
      ),
      extraTabBuilderWithContext: moduleTab == null
          ? null
          : (context, tab) => moduleTab,
    );
  }

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final gutter = pageGutter(context);
    final profile = _profile;
    final formal = isFormal(context);

    return IlimPage(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.l, gutter, gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: iy.spacing.l,
          children: [
            IlimPageHeader(
              title: l10n.profileEditTitle,
              back: const IlimBackButton(),
            ),
            if (profile != null) ...[
              IySurface(
                padding: EdgeInsets.all(iy.spacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: iy.spacing.l,
                  children: [
                    IyTextField(
                      key: profileEditNameKey,
                      label: formal
                          ? l10n.profileNameLabelFormal
                          : l10n.profileNameLabel,
                      controller: _name,
                      maxLength: AgeRules.maxNameLength,
                      textInputAction: TextInputAction.done,
                      // Çocuğun adı klavyenin sözlüğüne alınmaz.
                      enableIMEPersonalizedLearning: false,
                    ),
                    if (AgeRules.checkName(_name.text) != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          formal
                              ? l10n.profileNameEmptyFormal
                              : l10n.profileNameEmpty,
                          style: iy.type.caption.copyWith(
                            color: iy.colors.textMuted,
                          ),
                        ),
                      ),
                    if (_ageUnlocked)
                      ProfileAgeField(
                        controller: _age,
                        age: _ageValue,
                        fieldKey: profileEditAgeKey,
                      )
                    else
                      _LockedAge(profile: profile, onChange: _unlockAge),
                    _picker(context, profile),
                  ],
                ),
              ),
              IyButton(
                key: profileDeleteKey,
                label: l10n.profileDelete,
                variant: IyButtonVariant.secondary,
                onPressed: _busy ? null : _delete,
              ),
            ],
          ],
        ),
      ),
      bottom: Padding(
        padding: EdgeInsets.fromLTRB(gutter, iy.spacing.s, gutter, gutter),
        child: IyButton(
          key: profileEditSaveKey,
          label: l10n.profileEditSave,
          onPressed: _valid && !_busy ? _save : null,
        ),
      ),
    );
  }
}

/// Kilitli yaş: değer, yaş bandı ve kapıyı açan "Yaşı değiştir".
class _LockedAge extends StatelessWidget {
  const _LockedAge({required this.profile, required this.onChange});

  final Profile profile;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    final c = iy.colors;
    final rules = AgeRules.forAge(profile.age);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: iy.spacing.s,
      children: [
        IlimRowLabel(
          title: l10n.profileAgeValue(profile.age),
          note: l10n.profileBandAndAge(
            bandLabel(l10n, rules.band),
            profile.age,
          ),
        ),
        Text(
          l10n.profileAgeLockedNote,
          style: iy.type.caption.copyWith(color: c.textMuted),
        ),
        IyButton(
          key: profileAgeChangeKey,
          label: l10n.profileAgeChange,
          variant: IyButtonVariant.secondary,
          onPressed: onChange,
        ),
      ],
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final iy = IyTheme.of(context);
    final l10n = AppLocalizations.of(context);
    return IlimDialog(
      title: l10n.profileDeleteTitle,
      children: [
        Text(
          l10n.profileDeleteBody(name),
          style: iy.type.body.copyWith(color: iy.colors.text),
        ),
        // Yıkıcı eylem birincil değildir: birincil düğme vazgeçmektir.
        IyButton(
          key: profileDeleteCancelKey,
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        IyButton(
          key: profileDeleteConfirmKey,
          label: l10n.profileDeleteConfirm,
          variant: IyButtonVariant.secondary,
          onCard: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
