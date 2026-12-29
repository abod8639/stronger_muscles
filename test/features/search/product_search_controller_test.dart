import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stronger_muscles/core/localization/language_controller.dart';
import 'package:stronger_muscles/features/home/presentation/controllers/home_controller.dart';
import 'package:stronger_muscles/features/product/domain/entities/localized_string_entity.dart';
import 'package:stronger_muscles/features/product/domain/entities/product_entity.dart';
import 'package:stronger_muscles/features/search/presentation/controllers/product_search_controller.dart';
import 'package:stronger_muscles/features/search/search_providers.dart';
import 'package:material_ui/material_ui.dart';

import 'search_usecases_test.dart';

class _StubHomeController extends HomeController {
  final List<ProductEntity> products;
  _StubHomeController(this.products);

  @override
  Future<List<ProductEntity>> build() async => products;
}

class _StubLanguageController extends LanguageController {
  @override
  Locale build() => const Locale('en');
}

void main() {
  const localVapor = ProductEntity(
    id: 'p1',
    name: LocalizedStringEntity(en: 'MuscleTech VaporX5'),
    price: 2200,
    brand: 'MuscleTech',
  );
  const localClear = ProductEntity(
    id: 'p2',
    name: LocalizedStringEntity(en: 'MuscleTech Clear Muscle'),
    price: 2975,
    brand: 'MuscleTech',
  );
  const remoteNitro = ProductEntity(
    id: 'p3',
    name: LocalizedStringEntity(en: 'MuscleTech Nitro-Tech'),
    price: 5000,
    brand: 'MuscleTech',
  );

  ProviderContainer createContainer({
    required List<ProductEntity> homeProducts,
    required List<ProductEntity> remoteProducts,
  }) {
    final repo = FakeSearchRepository(searchResults: remoteProducts);
    final container = ProviderContainer(
      overrides: [
        homeControllerProvider.overrideWith(
          () => _StubHomeController(homeProducts),
        ),
        languageControllerProvider.overrideWith(
          () => _StubLanguageController(),
        ),
        searchRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'searchByBrand does not activate a price filter or drop higher-priced remote products',
    () async {
      final container = createContainer(
        homeProducts: [localVapor, localClear],
        remoteProducts: [localVapor, localClear, remoteNitro],
      );

      await container.read(productSearchControllerProvider.future);
      final notifier = container.read(productSearchControllerProvider.notifier);

      notifier.searchByBrand('MuscleTech', brandId: '10');
      await Future<void>.delayed(Duration.zero);

      final results = container.read(productSearchControllerProvider).value;
      expect(notifier.isPriceFilterActive, isFalse);
      expect(notifier.filterMinPrice, 2200);
      expect(notifier.filterMaxPrice, 5000);
      expect(results?.map((p) => p.id).toList(), ['p1', 'p2', 'p3']);
    },
  );

  test(
    'searchByBrand works cleanly before home products finish loading (default 0..1000 bounds)',
    () async {
      final container = createContainer(
        homeProducts: const [],
        remoteProducts: [localVapor, localClear, remoteNitro],
      );

      await container.read(productSearchControllerProvider.future);
      final notifier = container.read(productSearchControllerProvider.notifier);

      notifier.searchByBrand('MuscleTech', brandId: '10');
      await Future<void>.delayed(Duration.zero);

      final results = container.read(productSearchControllerProvider).value;
      expect(notifier.isPriceFilterActive, isFalse);
      expect(results?.map((p) => p.id).toList(), ['p1', 'p2', 'p3']);
    },
  );

  test(
    'explicit applyPriceFilter activates chip, resetPriceFilter and searchByBrand clear it',
    () async {
      final container = createContainer(
        homeProducts: [localVapor, localClear, remoteNitro],
        remoteProducts: [localVapor, localClear, remoteNitro],
      );

      await container.read(productSearchControllerProvider.future);
      final notifier = container.read(productSearchControllerProvider.notifier);

      notifier.applyPriceFilter(2200, 3000);
      expect(notifier.isPriceFilterActive, isTrue);
      expect(
        container
            .read(productSearchControllerProvider)
            .value
            ?.map((p) => p.id)
            .toList(),
        ['p1', 'p2'],
      );

      notifier.resetPriceFilter();
      expect(notifier.isPriceFilterActive, isFalse);
      expect(
        container.read(productSearchControllerProvider).value?.length,
        3,
      );

      notifier.applyPriceFilter(2200, 3000);
      expect(notifier.isPriceFilterActive, isTrue);

      notifier.searchByBrand('MuscleTech', brandId: '10');
      await Future<void>.delayed(Duration.zero);
      expect(notifier.isPriceFilterActive, isFalse);
      expect(
        container.read(productSearchControllerProvider).value?.length,
        3,
      );
    },
  );
}
