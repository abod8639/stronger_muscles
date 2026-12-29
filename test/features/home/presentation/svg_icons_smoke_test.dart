import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stronger_muscles/core/components/components.dart';
import 'package:stronger_muscles/core/constants/app_assets.dart';
import 'package:stronger_muscles/core/theme/app_theme.dart';
import 'package:stronger_muscles/features/cart/cart_feature.dart';
import 'package:stronger_muscles/features/home/presentation/widgets/main_bottom_nav_bar.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

class _FakeCartController extends CartController {
  @override
  Future<List<CartItemEntity>> build() async => const [];
}

Widget _wrapWithApp(Widget child, {ThemeData? theme}) {
  return ProviderScope(
    overrides: [
      cartControllerProvider.overrideWith(_FakeCartController.new),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('All registered SVG icon assets load and parse cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(
        Wrap(
          children: [
            for (final asset in AppAssets.allSvgIcons)
              AppSvgIcon(asset, size: 24, color: Colors.white),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SvgPicture), findsNWidgets(AppAssets.allSvgIcons.length));
  });

  testWidgets('AppIconTile and AppCircleIconButton render SVG icons properly', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrapWithApp(
        Column(
          children: [
            const AppIconTile(
              svgAsset: AppAssets.catProtein,
              circular: true,
              iconSize: 26,
              padding: 15,
            ),
            AppCircleIconButton(
              svgAsset: AppAssets.icNotification,
              badgeCount: 5,
              onPressed: () => tapped = true,
            ),
            const AppSearchField(),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('5'), findsOneWidget);
    expect(find.byType(AppSvgIcon), findsNWidgets(3));

    await tester.tap(find.byType(IconButton));
    expect(tapped, isTrue);
  });

  testWidgets('MainBottomNavigationBar renders four SVG navigation tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithApp(const MainBottomNavigationBar()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppSvgIcon), findsNWidgets(4));
  });
}
