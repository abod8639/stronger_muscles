import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stronger_muscles/features/home/presentation/controllers/home_controller.dart';
import 'package:stronger_muscles/features/product/domain/entities/product_entity.dart';
import 'package:stronger_muscles/features/promo/domain/entities/promo_entity.dart';
import 'package:stronger_muscles/features/promo/presentation/controllers/promo_controller.dart';
import 'package:stronger_muscles/features/search/presentation/controllers/product_search_controller.dart';
import 'package:stronger_muscles/routes/routes.dart';

class _RecordingSearchController extends ProductSearchController {
  String? capturedBrand;
  String? capturedBrandId;

  @override
  Future<List<ProductEntity>> build() async => const [];

  @override
  void searchByBrand(String brand, {String? brandId}) {
    capturedBrand = brand;
    capturedBrandId = brandId;
  }
}

class _EmptyHomeController extends HomeController {
  @override
  Future<List<ProductEntity>> build() async => const [];
}

void main() {
  testWidgets(
    'tapping a brand promo passes targetName for display and targetId for brand_id search',
    (tester) async {
      final searchController = _RecordingSearchController();
      Map<String, dynamic>? pushedExtra;

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) => ElevatedButton(
                onPressed: () => ref
                    .read(promoControllerProvider.notifier)
                    .onPromoPressed(
                      context,
                      const PromoEntity(
                        id: 1,
                        imageUrl: 'https://example.com/dymatize.png',
                        targetType: 'brand',
                        targetId: '10',
                        targetName: 'Dymatize',
                      ),
                    ),
                child: const Text('Tap Promo'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (context, state) {
              pushedExtra = state.extra as Map<String, dynamic>?;
              return const Scaffold(body: Text('Search'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productSearchControllerProvider.overrideWith(() => searchController),
            homeControllerProvider.overrideWith(() => _EmptyHomeController()),
            promosProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.tap(find.text('Tap Promo'));
      await tester.pumpAndSettle();

      expect(searchController.capturedBrand, 'Dymatize');
      expect(searchController.capturedBrandId, '10');
      expect(pushedExtra?['brand'], 'Dymatize');
      expect(pushedExtra?['brandId'], '10');
      expect(pushedExtra?['query'], 'Dymatize');
    },
  );

  testWidgets(
    'tapping a legacy cached brand promo without targetName does not display numeric ID as brand name',
    (tester) async {
      final searchController = _RecordingSearchController();
      Map<String, dynamic>? pushedExtra;

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) => ElevatedButton(
                onPressed: () => ref
                    .read(promoControllerProvider.notifier)
                    .onPromoPressed(
                      context,
                      const PromoEntity(
                        id: 2,
                        imageUrl: 'https://example.com/legacy.png',
                        targetType: 'brand',
                        targetId: '10',
                        targetName: null,
                      ),
                    ),
                child: const Text('Tap Legacy Promo'),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (context, state) {
              pushedExtra = state.extra as Map<String, dynamic>?;
              return const Scaffold(body: Text('Search'));
            },
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productSearchControllerProvider.overrideWith(() => searchController),
            homeControllerProvider.overrideWith(() => _EmptyHomeController()),
            promosProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );

      await tester.tap(find.text('Tap Legacy Promo'));
      await tester.pumpAndSettle();

      expect(searchController.capturedBrand, '');
      expect(searchController.capturedBrandId, '10');
      expect(pushedExtra?['brand'], '');
      expect(pushedExtra?['brandId'], '10');
      expect(pushedExtra?['query'], '');
    },
  );
}
