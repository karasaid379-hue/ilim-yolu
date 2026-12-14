import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_l10n/ilim_l10n.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';
import 'shell_samples.dart';

Widget _card(
  IyQuizReadyVariant variant, {
  String? command,
  List<IyQuizReadyRow> rows = sampleRows,
  List<String> notes = const [],
  VoidCallback? onStart,
  VoidCallback? onChange,
  VoidCallback? onReport,
  bool reported = false,
  List<String> examples = const [],
  ValueChanged<String>? onExample,
  VoidCallback? onDismiss,
  String? suggestionLabel,
  VoidCallback? onSuggest,
}) => IyQuizReadyCard(
  variant: variant,
  command: command,
  rows: rows,
  notes: notes,
  onStart: onStart ?? () {},
  onChange: onChange ?? () {},
  onReport: onReport,
  reported: reported,
  examples: examples,
  onExample: onExample,
  onDismiss: onDismiss ?? () {},
  suggestionLabel: suggestionLabel,
  onSuggest: onSuggest ?? () {},
);

const _tries = [
  'Bana namazdan 20 soru sor.',
  'Yanlışlarımı tekrar et.',
  'Peygamberimizden kolay 10 soru.',
];

Widget _pad(Widget child) => Align(
  alignment: Alignment.topCenter,
  child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child),
);

void main() {
  for (final palette in allPalettes) {
    final oyun = palette == IyPalette.oyun;
    final modern = palette == IyPalette.modern;
    group('IyQuizReadyCard · ${palette.name}', () {
      testWidgets('hazır: başlık, satırlar, "kayıtlı ayar" etiketi, düğmeler', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _pad(
            _card(
              IyQuizReadyVariant.ready,
              command: 'Bana namazdan 20 soru sor.',
            ),
          ),
          palette: palette,
        );
        final title = modern
            ? 'Yarışmanız hazır'
            : (oyun ? 'YARIŞMAN HAZIR!' : 'Yarışman Hazır!');
        expect(find.text(title), findsOneWidget);
        expect(find.text('Konular'), findsOneWidget);
        expect(find.text('Soru sayısı'), findsOneWidget);
        expect(find.text('Zorluk'), findsOneWidget);
        expect(find.text('Mod'), findsOneWidget);
        expect(find.text('Namaz'), findsOneWidget);
        expect(find.text('kayıtlı ayar'), findsNWidgets(2));
        expect(find.text(oyun ? 'BAŞLA' : 'Başla'), findsOneWidget);
        expect(find.text('Değiştir'), findsOneWidget);
        expect(
          find.text(
            modern
                ? 'Siz: “Bana namazdan 20 soru sor.”'
                : 'Sen: “Bana namazdan 20 soru sor.”',
          ),
          findsOneWidget,
        );
        // Yapay zekâ bağlantısı yalnızca onReport verilince.
        expect(find.text('Yanlış anladı'), findsNothing);
      });

      testWidgets('tekrar turu başlığı', (tester) async {
        await pumpIy(
          tester,
          _pad(_card(IyQuizReadyVariant.review)),
          palette: palette,
        );
        final title = modern
            ? 'Tekrar turunuz hazır'
            : (oyun ? 'TEKRAR TURUN HAZIR!' : 'Tekrar turun hazır!');
        expect(find.text(title), findsOneWidget);
      });

      testWidgets('Başla ve Değiştir geri çağrıları', (tester) async {
        var start = 0, change = 0;
        await pumpIy(
          tester,
          _pad(
            _card(
              IyQuizReadyVariant.ready,
              onStart: () => start++,
              onChange: () => change++,
            ),
          ),
          palette: palette,
        );
        await tester.tap(find.text(oyun ? 'BAŞLA' : 'Başla'));
        await tester.tap(find.text('Değiştir'));
        expect((start, change), (1, 1));
        expectMinTarget(tester);
      });

      testWidgets('metin ölçeği 1.6\'da Başla ve Değiştir alt alta dizilir', (
        tester,
      ) async {
        await pumpIy(
          tester,
          _pad(_card(IyQuizReadyVariant.ready)),
          palette: palette,
          textScale: 1.6,
        );
        final start = tester.getRect(find.text(oyun ? 'BAŞLA' : 'Başla'));
        final change = tester.getRect(find.text('Değiştir'));
        expect(change.top, greaterThan(start.bottom));
        expect(tester.takeException(), isNull);
        await pumpIy(
          tester,
          _pad(_card(IyQuizReadyVariant.ready)),
          palette: palette,
        );
        final s1 = tester.getRect(find.text(oyun ? 'BAŞLA' : 'Başla'));
        final c1 = tester.getRect(find.text('Değiştir'));
        expect((c1.center.dy - s1.center.dy).abs(), lessThan(2));
      });

      testWidgets('özel başlat etiketi ve uyarı satırları', (tester) async {
        await pumpIy(
          tester,
          _pad(
            IyQuizReadyCard(
              variant: IyQuizReadyVariant.ready,
              rows: sampleRows,
              notes: const ['Bu seçimde 12 soru var.'],
              startLabel: '12 soruyla başla',
              onStart: () {},
              onChange: () {},
            ),
          ),
          palette: palette,
        );
        expect(find.text('Bu seçimde 12 soru var.'), findsOneWidget);
        expect(
          find.text(oyun ? '12 SORUYLA BAŞLA' : '12 soruyla başla'),
          findsOneWidget,
        );
      });

      testWidgets(
        '"Yanlış anladı" yalnızca onReport ile; bildirimden sonra teşekkür',
        (tester) async {
          var reports = 0;
          await pumpIy(
            tester,
            _pad(_card(IyQuizReadyVariant.ready, onReport: () => reports++)),
            palette: palette,
          );
          expect(find.text('Yapay zekâ ile anlaşıldı ·'), findsOneWidget);
          await tester.tap(find.text('Yanlış anladı'));
          expect(reports, 1);
          await pumpIy(
            tester,
            _pad(
              _card(IyQuizReadyVariant.ready, onReport: () {}, reported: true),
            ),
            palette: palette,
          );
          expect(find.text('Yanlış anladı'), findsNothing);
          expect(
            find.text(
              modern
                  ? 'Teşekkürler, bildiriminiz alındı.'
                  : 'Teşekkürler, bildirimin alındı.',
            ),
            findsOneWidget,
          );
        },
      );

      testWidgets('anlaşılamadı: örnek istekler ve geri çağrı', (tester) async {
        final picked = <String>[];
        await pumpIy(
          tester,
          _pad(
            _card(
              IyQuizReadyVariant.unclear,
              command: 'asdfgh',
              examples: _tries,
              onExample: picked.add,
            ),
          ),
          palette: palette,
        );
        expect(find.text('Tam anlayamadım'), findsOneWidget);
        expect(
          find.text(
            modern ? 'Şöyle deneyebilirsiniz:' : 'Şöyle deneyebilirsin:',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('“Yanlışlarımı tekrar et.”'));
        expect(picked, ['Yanlışlarımı tekrar et.']);
        expectMinTarget(tester);
      });

      testWidgets('kapsam dışı', (tester) async {
        await pumpIy(
          tester,
          _pad(_card(IyQuizReadyVariant.outOfScope, examples: _tries)),
          palette: palette,
        );
        expect(
          find.text(
            modern ? 'Bu konuda yardımcı olamam' : 'Bunda yardımcı olamam',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            oyun
                ? 'Ben yalnızca soru bankasından yarışma kurarım.'
                : (modern
                      ? 'Yalnızca onaylı soru bankasından yarışma kurarım.'
                      : 'Ben yalnızca onaylı soru bankasından yarışma kurarım.'),
          ),
          findsOneWidget,
        );
      });

      testWidgets(
        'dinî hüküm reddi: sabit metin ve yönlendirme, soru önerisi yok',
        (tester) async {
          var dismissed = 0;
          await pumpIy(
            tester,
            _pad(
              _card(
                IyQuizReadyVariant.refusedRuling,
                command: 'Faizli kredi çekmek caiz mi?',
                onDismiss: () => dismissed++,
              ),
            ),
            palette: palette,
          );
          expect(find.text('Bu bir dinî hüküm sorusu'), findsOneWidget);
          final body = oyun
              ? 'Ben fetva vermem. Bunu bir hocamıza ya da anne babana sorabilirsin.'
              : 'Akıllı Rehber fetva vermez ve dinî hüküm bildirmez. Bu soruyu bir hocaya ya da Diyanet İşleri Başkanlığı’nın resmî kanallarına ${modern ? 'sorabilirsiniz' : 'sorabilirsin'}.';
          expect(find.text(body), findsOneWidget);
          // Hüküm bildiren hiçbir metin ya da konu önerisi yok.
          expect(find.text('Başla'), findsNothing);
          await tester.tap(find.text(oyun ? 'Tamam' : 'Anladım'));
          expect(dismissed, 1);
        },
      );

      testWidgets('bilgi sorusu reddi: konu önerisi düğmesi', (tester) async {
        var suggested = 0;
        await pumpIy(
          tester,
          _pad(
            _card(
              IyQuizReadyVariant.refusedKnowledge,
              command: 'Namaz kaç rekattır?',
              suggestionLabel: 'Namaz · 10 soru',
              onSuggest: () => suggested++,
            ),
          ),
          palette: palette,
        );
        expect(
          find.text(
            oyun ? 'Soruları ben cevaplamıyorum' : 'Sorulara cevap vermiyorum',
          ),
          findsOneWidget,
        );
        await tester.tap(find.text('Namaz · 10 soru'));
        expect(suggested, 1);
      });

      testWidgets('açılış durumu', (tester) async {
        await pumpIy(
          tester,
          _pad(_card(IyQuizReadyVariant.empty)),
          palette: palette,
        );
        expect(
          find.text(
            modern
                ? 'Nasıl bir yarışma istersiniz?'
                : (oyun
                      ? 'Konu, soru sayısı ya da zorluk yaz. Soruları onaylı soru bankasından seçerim; sen “Başla” demeden başlamaz.'
                      : 'Ne yarışması istersin?'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('başlıklar başlık olarak işaretlenir', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          _pad(_card(IyQuizReadyVariant.unclear, examples: _tries)),
          palette: palette,
        );
        final data = tester
            .getSemantics(find.bySemanticsLabel('Tam anlayamadım'))
            .getSemanticsData();
        expect(data.flagsCollection.isHeader, isTrue);
        handle.dispose();
      });

      testWidgets('her varyant metin ölçeği 1.6\'da taşmaz', (tester) async {
        for (final v in IyQuizReadyVariant.values) {
          await pumpIy(
            tester,
            _pad(
              IyQuizReadyCard(
                variant: v,
                command: 'Bana namazdan 20 soru sor.',
                rows: sampleRows,
                notes: const [
                  'Bu seçimde 12 soru var; 12 soruyla başlayabilirsin.',
                ],
                examples: _tries,
                suggestionLabel: 'Namaz · 10 soru',
                onReport: () {},
                onStart: () {},
                onChange: () {},
                onDismiss: () {},
                onSuggest: () {},
                onExample: (_) {},
              ),
            ),
            palette: palette,
            textScale: 1.6,
          );
          expect(tester.takeException(), isNull, reason: v.name);
        }
      });
    });
  }

  test('Nur\'un söyledikleri her varyant için tanımlı', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    for (final v in IyQuizReadyVariant.values) {
      expect(iyNurSays(l10n, v), isNotEmpty);
    }
  });

  for (final (name, build) in <(String, Widget Function())>[
    (
      'hazir',
      () => _card(
        IyQuizReadyVariant.ready,
        command: 'Bana namazdan 20 soru sor.',
        notes: const ['Bu seçimde 12 soru var; 12 soruyla başlayabilirsin.'],
        onReport: () {},
      ),
    ),
    (
      'tekrar',
      () =>
          _card(IyQuizReadyVariant.review, command: 'Yanlışlarımı tekrar et.'),
    ),
    (
      'anlasilamadi',
      () => _card(
        IyQuizReadyVariant.unclear,
        command: 'asdfgh',
        examples: _tries,
      ),
    ),
    (
      'reddedildi',
      () => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _card(
            IyQuizReadyVariant.refusedRuling,
            command: 'Faizli kredi çekmek caiz mi?',
          ),
          const SizedBox(height: 14),
          _card(
            IyQuizReadyVariant.refusedKnowledge,
            command: 'Namaz kaç rekattır?',
            suggestionLabel: 'Namaz · 10 soru',
          ),
        ],
      ),
    ),
    (
      'kapsam-disi',
      () => _card(IyQuizReadyVariant.outOfScope, examples: _tries),
    ),
  ]) {
    goldenMatrix('iy_quiz_ready_card_$name', (context) {
      final iy = IyTheme.of(context);
      return IyScene(
        children: [
          IyBox(
            look: iy.shell.panelBox,
            padding: EdgeInsets.all(iy.shell.panelPad),
            child: build(),
          ),
        ],
      );
    });
  }
}
