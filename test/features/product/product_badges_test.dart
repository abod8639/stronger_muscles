import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stronger_muscles/core/components/app_badge.dart';
import 'package:stronger_muscles/features/product/data/models/product_model.dart';
import 'package:stronger_muscles/features/product/domain/entities/product_entity.dart';
import 'package:stronger_muscles/features/product/presentation/widgets/product_badges.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

Widget _buildWrapper(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('ProductBadges Widget Tests', () {
    testWidgets('renders SizedBox.shrink when no badge flags are active', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildWrapper(const ProductBadges(stockQuantity: 5)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBadge), findsNothing);
    });

    testWidgets('renders discount badge when product has discount', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildWrapper(
          const ProductBadges(
            hasDiscount: true,
            discountPercentage: 20,
            stockQuantity: 5,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('20%'), findsOneWidget);
    });

    testWidgets('renders multiple badges (new, best seller, featured)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildWrapper(
          const ProductBadges(
            newArrival: true,
            bestSeller: true,
            featured: true,
            stockQuantity: 5,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBadge), findsNWidgets(3));
    });

    testWidgets('respects maxBadges limit', (tester) async {
      await tester.pumpWidget(
        _buildWrapper(
          const ProductBadges(
            hasDiscount: true,
            discountPercentage: 15,
            newArrival: true,
            bestSeller: true,
            featured: true,
            stockQuantity: 5,
            maxBadges: 2,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBadge), findsNWidgets(2));
    });

    testWidgets(
      'renders out of stock badge when stock <= 0 and showOutOfStock is true',
      (tester) async {
        await tester.pumpWidget(
          _buildWrapper(
            const ProductBadges(stockQuantity: 0, showOutOfStock: true),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBadge), findsOneWidget);
      },
    );

    testWidgets('hides out of stock badge when showOutOfStock is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildWrapper(
          const ProductBadges(stockQuantity: 0, showOutOfStock: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBadge), findsNothing);
    });

    testWidgets('instantiates correctly from domain ProductEntity', (
      tester,
    ) async {
      const entity = ProductEntity(
        id: '1',
        price: 100,
        discountPrice: 80,
        newArrival: true,
        stockQuantity: 10,
      );

      await tester.pumpWidget(
        _buildWrapper(ProductBadges.fromEntity(product: entity)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBadge), findsNWidgets(2));
      expect(ProductBadges.hasAnyBadge(entity), isTrue);
    });

    testWidgets('instantiates correctly from data ProductModel', (
      tester,
    ) async {
      const model = ProductModel(
        id: '2',
        price: 200,
        featured: true,
        bestSeller: true,
        stockQuantity: 10,
      );

      await tester.pumpWidget(
        _buildWrapper(ProductBadges.fromModel(model: model)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBadge), findsNWidgets(2));
      expect(ProductBadges.hasAnyModelBadge(model), isTrue);
    });
  });
}
