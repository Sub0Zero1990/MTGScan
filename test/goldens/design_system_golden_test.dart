@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mtg_scanner/core/domain/domain.dart';
import 'package:mtg_scanner/core/theme/app_theme.dart';
import 'package:mtg_scanner/core/widgets/widgets.dart';

import '../fakes/fakes.dart';

/// Catalogo visivo dei widget condivisi (riferimento per tutti i package).
class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        const ScreenTitle(title: 'Inventario', trailing: '355 carte'),
        const SizedBox(height: AppSpacing.l),
        const AppSearchField(hint: 'Cerca una carta'),
        const SizedBox(height: AppSpacing.m),
        const Row(
          children: [
            AppChip(label: 'Tutte', selected: true),
            SizedBox(width: AppSpacing.s),
            AppChip(label: 'Da vendere'),
            SizedBox(width: AppSpacing.s),
            AppChip(label: 'In mazzo'),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        AppListRow(
          leading: CardThumbnail(cardPrint: DemoData.rhysticStudy),
          title: 'Rhystic Study',
          subtitle: 'WOT · EN · NM · Binder 2, p. 14',
          trailing: const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('38,50 €', style: AppTextStyles.rowTitle),
              SizedBox(height: AppSpacing.xs),
              StatusBadge(status: ItemStatus.toSell),
            ],
          ),
        ),
        AppListRow(
          leading: CardThumbnail(cardPrint: DemoData.lightningBoltIt),
          title: 'Lightning Bolt',
          titleSuffix: '×3',
          subtitle: 'CLB · IT · NM · Scatola blu',
          trailing: const StatusBadge(status: ItemStatus.inDeck),
        ),
        AppListRow(
          leading: CardThumbnail(cardPrint: DemoData.lightningGreaves),
          title: 'Lightning Greaves',
          subtitle: 'Serve ad Atraxa Superfriends',
          subtitleColor: AppColors.inDeck,
          trailing: const StatusBadge(status: ItemStatus.toKeep),
          showChevron: true,
          divider: false,
        ),
        const SizedBox(height: AppSpacing.l),
        AppSegmentedControl<int>(
          segments: const [
            AppSegment(value: 0, label: 'Rapida'),
            AppSegment(value: 1, label: 'Mercato'),
            AppSegment(value: 2, label: 'Massimo'),
          ],
          selected: 1,
          onChanged: (_) {},
        ),
        const SizedBox(height: AppSpacing.m),
        AppSegmentedControl<bool>(
          segments: const [
            AppSegment(value: true, label: 'Vendi'),
            AppSegment(value: false, label: 'Tieni'),
          ],
          selected: true,
          selectedColor: AppColors.accent,
          selectedTextColor: AppColors.textOnAccent,
          onChanged: (_) {},
        ),
        const SizedBox(height: AppSpacing.l),
        const SegmentedProgressBar(
          segments: [
            ProgressSegment(value: 47, color: AppColors.accent),
            ProgressSegment(value: 212, color: AppColors.keep),
            ProgressSegment(value: 96, color: AppColors.inDeck),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        const AppProgressBar(value: 0.92),
        const SizedBox(height: AppSpacing.m),
        const Row(
          children: [
            ColorDots(colors: MtgColor.values),
            SizedBox(width: AppSpacing.m),
            IconTile(icon: Icons.document_scanner_outlined),
            SizedBox(width: AppSpacing.m),
            IconTile(
              icon: Icons.layers_outlined,
              color: AppColors.inDeck,
              background: AppColors.inDeckMuted,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        const InfoBanner(
          text: '96 carte dei tuoi mazzi restano fuori dagli annunci.',
          iconInTile: true,
        ),
        const SizedBox(height: AppSpacing.l),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(label: 'Correggi', onPressed: () {}),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              flex: 2,
              child: PrimaryButton(
                label: 'Conferma',
                icon: Icons.check,
                onPressed: () {},
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        AppTextButton(
          label: 'Esporta file per Cardmarket',
          icon: Icons.ios_share,
          onPressed: () {},
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('design system', (tester) async {
    usePhoneSurface(tester, size: const Size(407, 1000));
    await pumpLocalized(tester, const _Gallery());
    await expectLater(
      find.byType(_Gallery),
      matchesGoldenFile('goldens/design_system.png'),
    );
  });
}
