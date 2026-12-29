import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';
import 'package:stronger_muscles/features/product/domain/entities/product_size_entity.dart';

part 'product_size_model.freezed.dart';
part 'product_size_model.g.dart';

@freezed
@HiveType(typeId: 10, adapterName: 'ProductSizeAdapter')
class ProductSize with _$ProductSize {
  const factory ProductSize({
    @HiveField(0) @JsonKey(name: 'size') required String size,
    @HiveField(1) @JsonKey(name: 'price') required double price,
    @HiveField(2) @JsonKey(name: 'discount_price') double? discountPrice,
    @HiveField(3) @JsonKey(name: 'servings') int? servings,
    @HiveField(4) @JsonKey(name: 'weight') String? weight,
    @HiveField(5) @JsonKey(name: 'stock_quantity') int? stockQuantity,
    @HiveField(6) @JsonKey(name: 'flavors') List<String>? flavors,
  }) = _ProductSize;

  const ProductSize._();

  factory ProductSize.fromJson(Map<String, dynamic> json) =>
      _productSizeFromJson(json);

  double get effectivePrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((price - discountPrice!) / price * 100).roundToDouble();
  }

  ProductSizeEntity toEntity() => ProductSizeEntity(
    size: size,
    price: price,
    discountPrice: discountPrice,
    servings: servings,
    weight: weight,
    stockQuantity: stockQuantity,
    flavors: flavors,
  );

  static ProductSize fromEntity(ProductSizeEntity entity) {
    return ProductSize(
      size: entity.size,
      price: entity.price,
      discountPrice: entity.discountPrice,
      servings: entity.servings,
      weight: entity.weight,
      stockQuantity: entity.stockQuantity,
      flavors: entity.flavors,
    );
  }
}

ProductSize _productSizeFromJson(Map<String, dynamic> json) {
  final normalized = Map<String, dynamic>.from(json);
  if (!normalized.containsKey('servings') &&
      normalized.containsKey('servings_per_container')) {
    normalized['servings'] = normalized['servings_per_container'];
  }
  final rawServings = normalized['servings'];
  if (rawServings is String) {
    normalized['servings'] = int.tryParse(rawServings);
  } else if (rawServings is num) {
    normalized['servings'] = rawServings.toInt();
  }

  if (!normalized.containsKey('weight') &&
      normalized.containsKey('serving_size')) {
    normalized['weight'] = normalized['serving_size']?.toString();
  } else if (normalized['weight'] != null) {
    normalized['weight'] = normalized['weight'].toString();
  }

  final rawStock =
      normalized['stock_quantity'] ??
      normalized['stockQuantity'] ??
      normalized['stock'];
  if (rawStock is String) {
    normalized['stock_quantity'] = int.tryParse(rawStock);
  } else if (rawStock is num) {
    normalized['stock_quantity'] = rawStock.toInt();
  }

  if (normalized['flavors'] is List) {
    normalized['flavors'] = (normalized['flavors'] as List<dynamic>)
        .map((e) => e.toString())
        .toList();
  }

  return _$ProductSizeFromJson(normalized);
}
