import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:ilim_core/ilim_core.dart';
import 'package:ilim_ui/ilim_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/expectations.dart';
import '../helpers/golden_matrix.dart';
import '../helpers/scene.dart';

AvatarSpec _spec() => CharacterSpec(
  figureId: 'figure.erkek',
  hairColorId: 'haircolor.koyu_kahve',
  skinToneId: 'skin.t3',
  hairId: 'hair.kisa',
  headwearId: 'headwear.yok',
  facialHairId: 'beard.yok',
  faceId: 'face.sakin',
  outfitId: 'outfit.tisort',
  paletteId: 'pal.turkuaz',
  backgroundId: 'bg.duz',
);

void main() {
  for (final palette in allPalettes) {
    group('IyAvatarPicker · ${palette.name}', () {
      testWidgets('Karakter sekmesi 10, Amblem sekmesi 6 avatar gösterir', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (_) {}),
          palette: palette,
        );
        expect(find.byType(IyAvatar), findsNWidgets(10));
        await tester.tap(find.text('Amblem'));
        await tester.pump();
        expect(find.byType(IyAvatar), findsNWidgets(6));
        await tester.tap(find.text('Karakter'));
        await tester.pump();
        expect(find.byType(IyAvatar), findsNWidgets(10));
      });

      testWidgets('seçili avatar amblemse Amblem sekmesi açılır', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: AvatarId.amblemHilal, onSelected: (_) {}),
          palette: palette,
        );
        expect(find.byType(IyAvatar), findsNWidgets(6));
      });

      testWidgets('dokununca seçilen kimlik bildirilir', (tester) async {
        AvatarId? picked;
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (id) => picked = id),
          palette: palette,
        );
        await tester.tap(find.byType(IyAvatar).at(2));
        expect(picked, AvatarId.characters[2]);
      });

      testWidgets('seçim Semantics.selected ve onay işaretiyle bildirilir', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpIy(
          tester,
          IyAvatarPicker(selected: AvatarId.nine, onSelected: (_) {}),
          palette: palette,
        );
        final selected = tester
            .getSemantics(find.bySemanticsLabel('Nine'))
            .getSemanticsData();
        final other = tester
            .getSemantics(find.bySemanticsLabel('Dede'))
            .getSemanticsData();
        expect(selected.flagsCollection.isSelected, Tristate.isTrue);
        expect(selected.flagsCollection.isButton, isTrue);
        expect(other.flagsCollection.isSelected, Tristate.isFalse);
        // Renkten bağımsız ikinci ipucu: yalnızca seçili hücrede onay işareti.
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.byType(IyAvatar).at(1),
              matching: find.byType(IyPressable),
            ),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && w.size.width < 30,
            ),
          ),
          findsWidgets,
        );
        handle.dispose();
      });

      testWidgets('her hücrenin dokunma hedefi en az 48 dp', (tester) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (_) {}),
          palette: palette,
        );
        expectMinTarget(tester);
      });

      testWidgets('ek sekme yuvası Dal 1\'de gizli', (tester) async {
        await pumpIy(
          tester,
          IyAvatarPicker(selected: null, onSelected: (_) {}),
          palette: palette,
        );
        expect(find.text('Yapay zekâ'), findsNothing);
        expect(find.byType(IySegmented<int>), findsOneWidget);
        final seg = tester.widget<IySegmented<int>>(
          find.byType(IySegmented<int>),
        );
        expect(seg.segments, hasLength(2));
      });

      testWidgets('yuva null döndürürse de gizli kalır', (tester) async {
        await pumpIy(
          tester,
          IyAvatarPicker(
            selected: null,
            onSelected: (_) {},
            extraTabBuilder: (_) => null,
          ),
          palette: palette,
        );
        final seg = tester.widget<IySegmented<int>>(
          find.byType(IySegmented<int>),
        );
        expect(seg.segments, hasLength(2));
      });

      testWidgets('yuva doluysa üçüncü sekme görünür ve içeriğini çizer', (
        tester,
      ) async {
        await pumpIy(
          tester,
          IyAvatarPicker(
            selected: null,
            onSelected: (_) {},
            extraTabBuilder: (context) => IyAvatarExtraTab(
              label: 'Ek',
              builder: (context) => const Text('ek içerik'),
            ),
          ),
          palette: palette,
        );
        expect(find.text('Ek'), findsOneWidget);
        expect(find.text('ek içerik'), findsNothing);
        await tester.tap(find.text('Ek'));
        await tester.pump();
        expect(find.text('ek içerik'), findsOneWidget);
        expect(find.byType(IyAvatar), findsNothing);
        await tester.tap(find.text('Amblem'));
        await tester.pump();
        expect(find.text('ek içerik'), findsNothing);
        expect(find.byType(IyAvatar), findsNWidgets(6));
      });

      group('yeni sekme yuvaları', () {
        List<String> labels(WidgetTester tester) => [
          for (final seg
              in tester
                  .widget<IySegmented<int>>(find.byType(IySegmented<int>))
                  .segments)
            seg.label,
        ];

        Widget composerBody(BuildContext context, IyAvatarTabContext tab) =>
            TextButton(
              onPressed: () => tab.onSelected(ComposedAvatar(_spec())),
              child: Text('oluşturucu ${tab.selected?.runtimeType}'),
            );

        testWidgets('composerBuilder verilmezse "Elle oluştur" gizli', (
          tester,
        ) async {
          await pumpIy(
            tester,
            IyAvatarPicker(
              selectedSource: const BuiltInAvatar(AvatarId.dede),
              onSourceSelected: (_) {},
            ),
            palette: palette,
          );
          expect(labels(tester), ['Karakter', 'Amblem']);
          expect(find.text('Elle oluştur'), findsNothing);
        });

        testWidgets(
          'composerBuilder verilince sekme görünür ve içerik açılır',
          (tester) async {
            await pumpIy(
              tester,
              IyAvatarPicker(
                selectedSource: const BuiltInAvatar(AvatarId.dede),
                onSourceSelected: (_) {},
                composerBuilder: composerBody,
              ),
              palette: palette,
            );
            expect(labels(tester), ['Karakter', 'Amblem', 'Elle oluştur']);
            expect(find.text('oluşturucu BuiltInAvatar'), findsNothing);
            await tester.tap(find.text('Elle oluştur'));
            await tester.pump();
            // Bağlam o anki seçili kaynağı taşır; ızgara gizlenir.
            expect(find.text('oluşturucu BuiltInAvatar'), findsOneWidget);
            expect(find.byType(IyAvatar), findsNothing);
            await tester.tap(find.text('Karakter'));
            await tester.pump();
            expect(find.text('oluşturucu BuiltInAvatar'), findsNothing);
            expect(find.byType(IyAvatar), findsNWidgets(10));
          },
        );

        testWidgets('sekme içeriği seçimi onSourceSelected ile bildirir', (
          tester,
        ) async {
          final picked = <AvatarSource>[];
          final pickedIds = <AvatarId>[];
          await pumpIy(
            tester,
            IyAvatarPicker(
              selectedSource: const BuiltInAvatar(AvatarId.dede),
              onSourceSelected: picked.add,
              onSelected: pickedIds.add,
              composerBuilder: composerBody,
            ),
            palette: palette,
          );
          await tester.tap(find.text('Elle oluştur'));
          await tester.pump();
          await tester.tap(find.textContaining('oluşturucu'));
          expect(picked, [ComposedAvatar(_spec())]);
          // Elle kurulmuş avatarın AvatarId karşılığı yoktur.
          expect(pickedIds, isEmpty);
        });

        testWidgets(
          'ızgara seçimi hem onSelected hem onSourceSelected çağırır',
          (tester) async {
            final picked = <AvatarSource>[];
            final pickedIds = <AvatarId>[];
            await pumpIy(
              tester,
              IyAvatarPicker(
                onSourceSelected: picked.add,
                onSelected: pickedIds.add,
              ),
              palette: palette,
            );
            await tester.tap(find.byType(IyAvatar).at(1));
            expect(pickedIds, [AvatarId.characters[1]]);
            expect(picked, [BuiltInAvatar(AvatarId.characters[1])]);
          },
        );

        testWidgets('yalnız onSourceSelected verilince de çalışır', (
          tester,
        ) async {
          AvatarSource? picked;
          await pumpIy(
            tester,
            IyAvatarPicker(onSourceSelected: (s) => picked = s),
            palette: palette,
          );
          await tester.tap(find.byType(IyAvatar).at(0));
          expect(picked, BuiltInAvatar(AvatarId.characters[0]));
        });

        testWidgets('selectedSource selected\'a baskındır', (tester) async {
          final handle = tester.ensureSemantics();
          await pumpIy(
            tester,
            IyAvatarPicker(
              selected: AvatarId.dede,
              selectedSource: const BuiltInAvatar(AvatarId.nine),
              onSelected: (_) {},
            ),
            palette: palette,
          );
          expect(
            tester
                .getSemantics(find.bySemanticsLabel('Nine'))
                .getSemanticsData()
                .flagsCollection
                .isSelected,
            Tristate.isTrue,
          );
          expect(
            tester
                .getSemantics(find.bySemanticsLabel('Dede'))
                .getSemanticsData()
                .flagsCollection
                .isSelected,
            Tristate.isFalse,
          );
          handle.dispose();
        });

        testWidgets('amblem seçili kaynak Amblem sekmesini açar', (
          tester,
        ) async {
          await pumpIy(
            tester,
            IyAvatarPicker(
              selectedSource: const BuiltInAvatar(AvatarId.amblemHilal),
              composerBuilder: composerBody,
            ),
            palette: palette,
          );
          expect(find.byType(IyAvatar), findsNWidgets(6));
        });

        testWidgets(
          'elle kurulmuş seçili kaynak oluşturucu sekmesini açar (yuva varsa)',
          (tester) async {
            await pumpIy(
              tester,
              IyAvatarPicker(
                selectedSource: ComposedAvatar(_spec()),
                composerBuilder: composerBody,
              ),
              palette: palette,
            );
            expect(find.text('oluşturucu ComposedAvatar'), findsOneWidget);
            expect(find.byType(IyAvatar), findsNothing);
          },
        );

        testWidgets(
          'oluşturucu yuvası yoksa elle kurulmuş seçimde ızgara açılır',
          (tester) async {
            await pumpIy(
              tester,
              IyAvatarPicker(selectedSource: ComposedAvatar(_spec())),
              palette: palette,
            );
            expect(find.byType(IyAvatar), findsNWidgets(10));
            expect(
              find.byWidgetPredicate(
                (w) => w is IyAvatar && w.source is ComposedAvatar,
              ),
              findsNothing,
            );
          },
        );

        testWidgets(
          'bağlamlı ek sekme seçili kaynağı alır ve eskiye baskındır',
          (tester) async {
            AvatarSource? seen;
            var oldCalled = false;
            await pumpIy(
              tester,
              IyAvatarPicker(
                selectedSource: const BuiltInAvatar(AvatarId.nine),
                onSourceSelected: (_) {},
                extraTabBuilder: (_) {
                  oldCalled = true;
                  return IyAvatarExtraTab(
                    label: 'Eski',
                    builder: (_) => const Text('eski'),
                  );
                },
                extraTabBuilderWithContext: (context, tab) {
                  seen = tab.selected;
                  return IyAvatarExtraTab(
                    label: 'Yeni',
                    builder: (_) => const Text('yeni içerik'),
                  );
                },
              ),
              palette: palette,
            );
            expect(seen, const BuiltInAvatar(AvatarId.nine));
            expect(oldCalled, isFalse);
            expect(labels(tester), ['Karakter', 'Amblem', 'Yeni']);
            await tester.tap(find.text('Yeni'));
            await tester.pump();
            expect(find.text('yeni içerik'), findsOneWidget);
          },
        );

        testWidgets('bağlamlı yuva null döndürürse ek sekme gizli', (
          tester,
        ) async {
          await pumpIy(
            tester,
            IyAvatarPicker(
              onSourceSelected: (_) {},
              extraTabBuilderWithContext: (_, _) => null,
            ),
            palette: palette,
          );
          expect(labels(tester), ['Karakter', 'Amblem']);
        });

        testWidgets('ek sekme içeriği de seçimi bağlamdan bildirebilir', (
          tester,
        ) async {
          AvatarSource? picked;
          await pumpIy(
            tester,
            IyAvatarPicker(
              onSourceSelected: (s) => picked = s,
              extraTabBuilderWithContext: (context, tab) => IyAvatarExtraTab(
                label: 'Ek',
                builder: (_) => TextButton(
                  onPressed: () =>
                      tab.onSelected(const BuiltInAvatar(AvatarId.gencKiz)),
                  child: const Text('seç'),
                ),
              ),
            ),
            palette: palette,
          );
          await tester.tap(find.text('Ek'));
          await tester.pump();
          await tester.tap(find.text('seç'));
          expect(picked, const BuiltInAvatar(AvatarId.gencKiz));
        });

        testWidgets('seçili sekme kaybolursa Karakter sekmesine döner', (
          tester,
        ) async {
          final withComposer = ValueNotifier<bool>(true);
          addTearDown(withComposer.dispose);
          await pumpIy(
            tester,
            ValueListenableBuilder<bool>(
              valueListenable: withComposer,
              builder: (context, on, _) => IyAvatarPicker(
                onSourceSelected: (_) {},
                composerBuilder: on ? composerBody : null,
              ),
            ),
            palette: palette,
          );
          await tester.tap(find.text('Elle oluştur'));
          await tester.pump();
          expect(find.byType(IyAvatar), findsNothing);
          withComposer.value = false;
          await tester.pump();
          expect(find.byType(IyAvatar), findsNWidgets(10));
        });

        for (final scale in [1.0, 1.6]) {
          testWidgets(
            '4 sekme · metin ×$scale: segment taşmaz, hedefler ≥ 44 dp',
            (tester) async {
              final handle = tester.ensureSemantics();
              await pumpIy(
                tester,
                IyAvatarPicker(
                  selectedSource: const BuiltInAvatar(AvatarId.dede),
                  onSourceSelected: (_) {},
                  composerBuilder: composerBody,
                  extraTabBuilderWithContext: (context, tab) =>
                      IyAvatarExtraTab(
                        label: 'Yapay zekâ',
                        builder: (_) => const Text('ek içerik'),
                      ),
                ),
                palette: palette,
                textScale: scale,
              );
              // Taşma (RenderFlex overflow) istisna olarak raporlanır.
              expect(tester.takeException(), isNull);
              expect(labels(tester), [
                'Karakter',
                'Amblem',
                'Elle oluştur',
                'Yapay zekâ',
              ]);
              final seg = find.byType(IySegmented<int>);
              final segRect = tester.getRect(seg);
              expect(segRect.left, greaterThanOrEqualTo(0));
              expect(segRect.right, lessThanOrEqualTo(390));
              final pickerRect = tester.getRect(find.byType(IyAvatarPicker));
              // Eşit hücreler; ölçek 1.0'da 2×2, sığmazsa tek sütun.
              final cells = tester
                  .renderObjectList<RenderBox>(
                    find.descendant(
                      of: seg,
                      matching: find.byType(IyPressable),
                    ),
                  )
                  .map((b) => b.localToGlobal(Offset.zero) & b.size)
                  .toList();
              expect(cells, hasLength(4));
              for (final cell in cells) {
                expect(cell.width, moreOrLessEquals(cells.first.width));
                expect(cell.height, moreOrLessEquals(cells.first.height));
              }
              final twoByTwo = cells[1].top == cells[0].top;
              if (scale == 1.0) expect(twoByTwo, isTrue);
              if (twoByTwo) {
                expect(cells[2].top, greaterThan(cells[0].top));
                expect(cells[3].top, cells[2].top);
                expect(cells[2].left, cells[0].left);
                expect(cells[3].left, cells[1].left);
              } else {
                for (var i = 1; i < 4; i++) {
                  expect(cells[i].top, greaterThan(cells[i - 1].top));
                  expect(cells[i].left, cells[0].left);
                }
              }
              for (final e
                  in find
                      .descendant(of: seg, matching: find.byType(IyPressable))
                      .evaluate()) {
                final r = tester.getRect(
                  find.byElementPredicate((x) => x == e),
                );
                expect(r.left, greaterThanOrEqualTo(pickerRect.left - 0.5));
                expect(r.right, lessThanOrEqualTo(pickerRect.right + 0.5));
                expect(r.width, greaterThanOrEqualTo(44));
                expect(r.height, greaterThanOrEqualTo(44));
              }
              // Ekran okuyucu: her sekme etiketiyle ve düğme olarak duyurulur.
              for (final label in labels(tester)) {
                final data = tester
                    .getSemantics(find.bySemanticsLabel(label).first)
                    .getSemanticsData();
                expect(data.flagsCollection.isButton, isTrue, reason: label);
              }
              handle.dispose();
            },
          );
        }

        testWidgets('profil kartı genişliğinde ×1.6: sekmeler 2×2 kalır', (
          tester,
        ) async {
          await pumpIy(
            tester,
            Center(
              child: SizedBox(
                // 390 dp ekran, sayfa ve kart boşlukları düşülmüş.
                width: 310,
                child: IyAvatarPicker(
                  onSourceSelected: (_) {},
                  composerBuilder: composerBody,
                  extraTabBuilderWithContext: (context, tab) =>
                      IyAvatarExtraTab(
                        label: 'Yapay zekâ',
                        builder: (_) => const Text('ek içerik'),
                      ),
                ),
              ),
            ),
            palette: palette,
            textScale: 1.6,
          );
          double top(String label) =>
              tester.getTopLeft(find.bySemanticsLabel(label).first).dy;
          expect(top('Amblem'), top('Karakter'));
          expect(top('Yapay zekâ'), top('Elle oluştur'));
          expect(tester.takeException(), isNull);
        });

        testWidgets('4 sekmede ızgara hücreleri hâlâ ≥ 48 dp', (tester) async {
          await pumpIy(
            tester,
            IyAvatarPicker(
              onSourceSelected: (_) {},
              composerBuilder: composerBody,
              extraTabBuilderWithContext: (context, tab) => IyAvatarExtraTab(
                label: 'Yapay zekâ',
                builder: (_) => const Text('ek içerik'),
              ),
            ),
            palette: palette,
            textScale: 1.6,
          );
          expectMinTarget(tester, min: 44);
          expect(tester.takeException(), isNull);
        });
      });
    });
  }

  goldenMatrix(
    'iy_avatar_picker',
    (context) => IyScene(
      children: [
        IyAvatarPicker(selected: AvatarId.erkekKivircik, onSelected: (_) {}),
      ],
    ),
  );

  goldenMatrix(
    'iy_avatar_picker_emblem',
    (context) => IyScene(
      children: [
        IyAvatarPicker(selected: AvatarId.amblemKitap, onSelected: (_) {}),
      ],
    ),
  );

  // Yeni yuvalar açıkken (Karakter, Amblem, Elle oluştur, ek sekme); yuvalar
  // kapalıyken yukarıdaki golden'lar değişmez.
  goldenMatrix(
    'iy_avatar_picker_slots',
    (context) => IyScene(
      children: [
        IyAvatarPicker(
          selectedSource: const BuiltInAvatar(AvatarId.erkekKivircik),
          onSourceSelected: (_) {},
          composerBuilder: (context, tab) => const SizedBox.shrink(),
          extraTabBuilderWithContext: (context, tab) => IyAvatarExtraTab(
            label: 'Yapay zekâ',
            builder: (context) => const SizedBox.shrink(),
          ),
        ),
      ],
    ),
  );
}
