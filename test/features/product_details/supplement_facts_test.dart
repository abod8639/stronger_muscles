import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stronger_muscles/core/theme/app_theme.dart';
import 'package:stronger_muscles/features/product/domain/entities/supplement_facts_entity.dart';
import 'package:stronger_muscles/features/product/product_feature.dart';
import 'package:stronger_muscles/features/product_details/presentation/widgets/product_supplement_facts_section.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('SupplementFactsEntity', () {
    test('parses structured items, indent levels, and footnotes', () {
      final entity = SupplementFactsEntity.fromNutritionFactsMap({
        'serving_size': '1 Scoop (33g)',
        'servings_per_container': 'Approx. 28',
        'items': [
          {
            'name': 'Calories',
            'amount': '120',
            'daily_value': null,
            'indent': 0,
            'is_bold': true,
          },
          {
            'name': 'Total Fat',
            'amount': '2g',
            'daily_value': '3%*',
            'indent': 0,
            'is_bold': true,
          },
          {
            'name': 'Saturated Fat',
            'amount': '1.5g',
            'daily_value': '8%*',
            'indent': 1,
            'is_bold': false,
          },
          {
            'name': 'Includes 0g of Added Sugars',
            'amount': '',
            'daily_value': '0%*',
            'indent': 2,
            'is_bold': false,
          },
        ],
        'footnotes': [
          '* Percent Daily Values are based on a 2,000 calorie diet.',
          '† Daily Value not established.',
        ],
        'allergens': ['Milk', 'Soy'],
      });

      expect(entity, isNotNull);
      expect(entity!.servingSize, '1 Scoop (33g)');
      expect(entity.servingsPerContainer, 'Approx. 28');
      expect(entity.items.length, 4);
      expect(entity.items[2].indent, 1);
      expect(entity.items[3].indent, 2);
      expect(entity.items[3].dailyValue, '0%*');
      expect(entity.footnotes.length, 2);
      expect(entity.allergens, ['Milk', 'Soy']);
    });

    test('falls back cleanly for legacy flat nutrition_facts maps', () {
      final entity = SupplementFactsEntity.fromNutritionFactsMap({
        'calories': '120',
        'protein': '24g',
        'carbs': '2g',
        'fat': '1.5g',
        'sugar': '1g',
      });

      expect(entity, isNotNull);
      expect(entity!.items.map((e) => e.name), [
        'Calories',
        'Total Fat',
        'Total Carbohydrate',
        'Total Sugars',
        'Protein',
      ]);
      expect(entity.items.firstWhere((e) => e.name == 'Total Sugars').indent, 1);
    });

    test('returns null when map is null or empty', () {
      expect(SupplementFactsEntity.fromNutritionFactsMap(null), isNull);
      expect(SupplementFactsEntity.fromNutritionFactsMap({}), isNull);
    });

    test('translates Arabic allergens to English when locale is en', () {
      final enEntity = SupplementFactsEntity.fromNutritionFactsMap({
        'allergens': ['حليب', 'صويا', 'الحليب', 'فول الصويا'],
      }, locale: 'en');
      expect(enEntity!.allergens, ['Milk', 'Soy', 'Milk', 'Soy']);

      final arEntity = SupplementFactsEntity.fromNutritionFactsMap({
        'allergens': ['حليب', 'صويا'],
      }, locale: 'ar');
      expect(arEntity!.allergens, ['حليب', 'صويا']);
    });

    test('resolves localized allergen maps using active locale', () {
      final map = {
        'allergens': [
          {'ar': 'حليب', 'en': 'Milk'},
          {'ar': 'صويا', 'en': 'Soy'},
        ],
      };

      expect(
        SupplementFactsEntity.fromNutritionFactsMap(
          map,
          locale: 'en',
        )!.allergens,
        ['Milk', 'Soy'],
      );
      expect(
        SupplementFactsEntity.fromNutritionFactsMap(
          map,
          locale: 'ar',
        )!.allergens,
        ['حليب', 'صويا'],
      );
    });
  });

  group('ProductSupplementFactsSection', () {
    testWidgets('renders structured label in LTR even under Arabic locale', (
      tester,
    ) async {
      final product = ProductModel(
        id: 'p-1',
        servingSize: '1 Scoop (33g)',
        servingsPerContainer: 28,
        nutritionFacts: {
          'items': [
            {
              'name': 'Calories',
              'amount': '120',
              'daily_value': null,
              'indent': 0,
              'is_bold': true,
            },
            {
              'name': 'Total Fat',
              'amount': '2g',
              'daily_value': '3%*',
              'indent': 0,
              'is_bold': true,
            },
            {
              'name': 'Protein',
              'amount': '24g',
              'daily_value': '48%*',
              'indent': 0,
              'is_bold': true,
            },
          ],
          'footnotes': [
            '* Percent Daily Values are based on a 2,000 calorie diet.',
          ],
          'allergens': ['Milk'],
        },
      );

      await tester.pumpWidget(
        _wrap(
          ProductSupplementFactsSection(product: product),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الحقائق الغذائية'), findsOneWidget);
      expect(find.text('Supplement Facts'), findsOneWidget);
      expect(find.text('Amount Per Serving'), findsOneWidget);
      expect(find.text('% Daily Value'), findsOneWidget);
      expect(find.text('Serving Size: 1 Scoop (33g)'), findsOneWidget);
      expect(find.text('Servings Per Container: 28'), findsOneWidget);
      expect(find.text('Calories'), findsOneWidget);
      expect(find.text('Protein'), findsOneWidget);
      expect(find.text('48%*'), findsOneWidget);
      expect(find.text('Milk'), findsOneWidget);
    });

    testWidgets('updates serving header when selectedSize is provided', (
      tester,
    ) async {
      final product = ProductModel(
        id: 'p-2',
        servingSize: '30g',
        servingsPerContainer: 30,
        nutritionFacts: {'calories': '110', 'protein': '25g'},
      );

      await tester.pumpWidget(
        _wrap(
          ProductSupplementFactsSection(
            product: product,
            selectedSize: const ProductSizeEntity(
              size: '2.27kg',
              price: 3000,
              weight: '31g',
              servings: 73,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Serving Size: 31g'), findsOneWidget);
      expect(find.text('Servings Per Container: 73'), findsOneWidget);
    });

    testWidgets('hides section when product has no nutrition facts', (
      tester,
    ) async {
      final product = ProductModel(id: 'p-empty');
      await tester.pumpWidget(
        _wrap(ProductSupplementFactsSection(product: product)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Supplement Facts'), findsNothing);
    });

    testWidgets('displays Arabic allergens in English under en locale', (
      tester,
    ) async {
      final product = ProductModel(
        id: 'p-3',
        nutritionFacts: {
          'calories': '130',
          'protein': '24g',
          'allergens': ['حليب', 'صويا'],
        },
      );

      await tester.pumpWidget(
        _wrap(
          ProductSupplementFactsSection(product: product),
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Milk'), findsOneWidget);
      expect(find.text('Soy'), findsOneWidget);
      expect(find.text('حليب'), findsNothing);
      expect(find.text('صويا'), findsNothing);
    });
  });
}
