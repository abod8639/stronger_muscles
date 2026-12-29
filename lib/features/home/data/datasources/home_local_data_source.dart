import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:stronger_muscles/features/home/data/models/selection_model.dart';
import 'package:stronger_muscles/features/product/product_feature.dart';

/// Local data source contract for Home feature caching.
abstract class HomeLocalDataSource {
  Future<List<SelectionsModel>> getCachedShortcuts({String langCode = 'ar'});
  Future<void> cacheShortcuts(
    List<SelectionsModel> shortcuts, {
    String langCode = 'ar',
  });

  Future<List<ProductModel>> getCachedProducts({String? categoryId});
  Future<void> cacheProducts(List<ProductModel> products);

  List<SelectionsModel> getDefaultShortcuts(String langCode);
  Future<void> clearCache();
}

/// Concrete Hive implementation of [HomeLocalDataSource] with robust in-memory fallback
/// and delegation to [ProductLocalDataSource] for product caching.
class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  static const String boxName = 'home_box';
  static const String _shortcutsKey = 'cached_shortcuts';

  String _shortcutsCacheKey(String langCode) {
    final normalized = langCode.trim().toLowerCase();
    return normalized.isEmpty ? _shortcutsKey : '${_shortcutsKey}_$normalized';
  }

  Box? _box;
  final Map<String, dynamic> _inMemoryFallback = {};
  bool _hiveFailed = false;
  final ProductLocalDataSource _productLocalDataSource;

  HomeLocalDataSourceImpl([
    Box? box,
    ProductLocalDataSource? productLocalDataSource,
  ]) : _box = box,
       _productLocalDataSource =
           productLocalDataSource ?? ProductLocalDataSource();

  Future<Box?> _getBoxSafe() async {
    if (_box != null && _box!.isOpen) return _box;
    if (_hiveFailed) return null;
    try {
      if (Hive.isBoxOpen(boxName)) {
        _box = Hive.box(boxName);
      } else {
        _box = await Hive.openBox(boxName);
      }
      return _box;
    } catch (e) {
      _hiveFailed = true;
      debugPrint('[HomeLocalDataSource] Hive storage fallback active: $e');
      return null;
    }
  }

  @override
  Future<List<SelectionsModel>> getCachedShortcuts({
    String langCode = 'ar',
  }) async {
    final cacheKey = _shortcutsCacheKey(langCode);
    try {
      final box = await _getBoxSafe();
      dynamic raw;
      if (box != null) {
        raw = box.get(cacheKey);
      } else {
        raw = _inMemoryFallback[cacheKey];
      }

      if (raw is List) {
        return raw.map((item) {
          if (item is SelectionsModel) return item;
          if (item is Map) {
            return SelectionsModel.fromJson(
              Map<String, dynamic>.from(item),
              langCode: langCode,
            );
          }
          return SelectionsModel.fromJson(item, langCode: langCode);
        }).toList();
      }
      return const [];
    } catch (e) {
      debugPrint('[HomeLocalDataSource] Error getting cached shortcuts: $e');
      return const [];
    }
  }

  @override
  Future<void> cacheShortcuts(
    List<SelectionsModel> shortcuts, {
    String langCode = 'ar',
  }) async {
    final cacheKey = _shortcutsCacheKey(langCode);
    try {
      final serialized = shortcuts.map((s) => s.toJson()).toList();
      final box = await _getBoxSafe();
      if (box != null) {
        await box.put(cacheKey, serialized);
      }
      _inMemoryFallback[cacheKey] = serialized;
    } catch (e) {
      debugPrint('[HomeLocalDataSource] Error caching shortcuts: $e');
      _inMemoryFallback[cacheKey] = shortcuts
          .map((s) => s.toJson())
          .toList();
    }
  }

  @override
  Future<List<ProductModel>> getCachedProducts({String? categoryId}) async {
    return _productLocalDataSource.getCachedProducts(categoryId: categoryId);
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    await _productLocalDataSource.cacheProducts(products);
  }

  @override
  List<SelectionsModel> getDefaultShortcuts(String langCode) {
    return const [
      SelectionsModel(id: '', label: 'categoryHome', iconKey: 'home'),
      SelectionsModel(id: 'offers', label: 'categoryOffers', iconKey: 'offers'),
      SelectionsModel(
        id: 'protein',
        label: 'categoryProtein',
        iconKey: 'protein',
      ),
      SelectionsModel(
        id: 'creatine',
        label: 'categoryCreatine',
        iconKey: 'creatine',
      ),
      SelectionsModel(id: 'amino', label: 'categoryAmino', iconKey: 'amino'),
      SelectionsModel(id: 'bcaa', label: 'categoryBcaa', iconKey: 'bcaa'),
      SelectionsModel(
        id: 'preworkout',
        label: 'categoryPreWorkout',
        iconKey: 'preworkout',
      ),
      SelectionsModel(
        id: 'massgainer',
        label: 'categoryMassGainer',
        iconKey: 'massgainer',
      ),
      SelectionsModel(
        id: 'vitamins',
        label: 'categoryVitamins',
        iconKey: 'vitamins',
      ),
      SelectionsModel(
        id: 'accessories',
        label: 'categoryAccessories',
        iconKey: 'accessories',
      ),
    ];
  }

  @override
  Future<void> clearCache() async {
    try {
      final box = await _getBoxSafe();
      if (box != null) {
        await box.delete(_shortcutsKey);
        await box.delete(_shortcutsCacheKey('ar'));
        await box.delete(_shortcutsCacheKey('en'));
      }
      _inMemoryFallback.clear();
      await _productLocalDataSource.clearCache();
    } catch (e) {
      debugPrint('[HomeLocalDataSource] Error clearing cache: $e');
      _inMemoryFallback.clear();
    }
  }
}
