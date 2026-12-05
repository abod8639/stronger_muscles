import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stronger_muscles/core/components/components.dart';
import 'package:stronger_muscles/features/home/presentation/controllers/home_controller.dart';
import 'package:stronger_muscles/features/product/domain/entities/localized_string_entity.dart';
import 'package:stronger_muscles/features/product/domain/entities/product_entity.dart';
import 'package:stronger_muscles/features/product/presentation/widgets/app_product_card.dart';
import 'package:stronger_muscles/features/search/presentation/controllers/product_search_controller.dart';
import 'package:stronger_muscles/features/search/presentation/controllers/search_history_controller.dart';
import 'package:stronger_muscles/features/search/presentation/pages/search_page.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

class _FakeProductSearchController extends ProductSearchController {
  final List<ProductEntity> initialProducts;
  final bool initialHasSearched;
  final String? initialBrand;

  _FakeProductSearchController(
    this.initialProducts, {
    this.initialHasSearched = false,
    this.initialBrand,
  });

  @override
  bool get hasSearched => initialHasSearched;

  @override
  String? get selectedBrand => initialBrand;

  @override
  String get searchQuery => initialBrand ?? '';

  @override
  Future<List<ProductEntity>> build() async {
    return initialProducts;
  }
}

class _FakeSearchHistory extends SearchHistory {
  @override
  List<String> build() => [];
}

class _FakeHomeController extends HomeController {
  @override
  Future<List<ProductEntity>> build() async => [];
}

class _DynamicProductSearchController extends ProductSearchController {
  final List<ProductEntity> initialProducts;
  String? _brand;
  String _query;
  bool _searched;

  _DynamicProductSearchController(
    this.initialProducts, {
    bool initialHasSearched = false,
    String? initialBrand,
  }) : _searched = initialHasSearched,
       _brand = initialBrand,
       _query = initialBrand ?? '';

  @override
  bool get hasSearched => _searched;

  @override
  String? get selectedBrand => _brand;

  @override
  String get searchQuery => _query;

  @override
  void clearBrandFilter() {
    _brand = null;
    _query = '';
    _searched = false;
    state = AsyncData(initialProducts);
  }

  @override
  Future<List<ProductEntity>> build() async {
    return initialProducts;
  }
}

void main() {
  group('SearchPage Widget Tests', () {
    const sampleProduct = ProductEntity(
      id: 'p1',
      name: LocalizedStringEntity(en: 'Optimum Gold Whey'),
      price: 1200.0,
      brand: 'Optimum Nutrition',
    );

    testWidgets(
      'renders search grid with AppProductCard when products available',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              productSearchControllerProvider.overrideWith(
                () => _FakeProductSearchController([sampleProduct]),
              ),
              searchHistoryProvider.overrideWith(() => _FakeSearchHistory()),
              homeControllerProvider.overrideWith(() => _FakeHomeController()),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SearchPage(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.byType(SearchPage), findsOneWidget);
        expect(find.byType(AppProductCard), findsOneWidget);
        expect(find.byType(AppEmptyState), findsNothing);
      },
    );

    testWidgets('renders AppEmptyState when search has no results', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productSearchControllerProvider.overrideWith(
              () => _FakeProductSearchController([], initialHasSearched: true),
            ),
            searchHistoryProvider.overrideWith(() => _FakeSearchHistory()),
            homeControllerProvider.overrideWith(() => _FakeHomeController()),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SearchPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppEmptyState), findsOneWidget);
    });

    testWidgets('renders brand filter chip when brand search is active', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productSearchControllerProvider.overrideWith(
              () => _FakeProductSearchController(
                [sampleProduct],
                initialHasSearched: true,
                initialBrand: 'Optimum Nutrition',
              ),
            ),
            searchHistoryProvider.overrideWith(() => _FakeSearchHistory()),
            homeControllerProvider.overrideWith(() => _FakeHomeController()),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SearchPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.textContaining('Optimum Nutrition'), findsWidgets);
    });

    testWidgets(
      'removes brand chip and updates UI when delete icon is pressed',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              productSearchControllerProvider.overrideWith(
                () => _DynamicProductSearchController(
                  [sampleProduct],
                  initialHasSearched: true,
                  initialBrand: 'Optimum Nutrition',
                ),
              ),
              searchHistoryProvider.overrideWith(() => _FakeSearchHistory()),
              homeControllerProvider.overrideWith(() => _FakeHomeController()),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SearchPage(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.byType(InputChip), findsOneWidget);
        expect(find.textContaining('Optimum Nutrition'), findsWidgets);

        // Tap delete icon on InputChip
        final deleteBtn = find.descendant(
          of: find.byType(InputChip),
          matching: find.byType(InkWell),
        );
        if (deleteBtn.evaluate().isNotEmpty) {
          await tester.tap(deleteBtn.last);
        } else {
          await tester.tap(find.byType(InputChip));
        }
        await tester.pumpAndSettle();

        expect(find.byType(InputChip), findsNothing);
      },
    );
  });
}
