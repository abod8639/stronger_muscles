// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_size_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductSizeAdapter extends TypeAdapter<ProductSize> {
  @override
  final int typeId = 10;

  @override
  ProductSize read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductSize(
      size: fields[0] as String,
      price: fields[1] as double,
      discountPrice: fields[2] as double?,
      servings: fields[3] as int?,
      weight: fields[4] as String?,
      stockQuantity: fields[5] as int?,
      flavors: (fields[6] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, ProductSize obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.size)
      ..writeByte(1)
      ..write(obj.price)
      ..writeByte(2)
      ..write(obj.discountPrice)
      ..writeByte(3)
      ..write(obj.servings)
      ..writeByte(4)
      ..write(obj.weight)
      ..writeByte(5)
      ..write(obj.stockQuantity)
      ..writeByte(6)
      ..write(obj.flavors);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductSizeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductSizeImpl _$$ProductSizeImplFromJson(Map<String, dynamic> json) =>
    _$ProductSizeImpl(
      size: json['size'] as String,
      price: (json['price'] as num).toDouble(),
      discountPrice: (json['discount_price'] as num?)?.toDouble(),
      servings: (json['servings'] as num?)?.toInt(),
      weight: json['weight'] as String?,
      stockQuantity: (json['stock_quantity'] as num?)?.toInt(),
      flavors:
          (json['flavors'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );

Map<String, dynamic> _$$ProductSizeImplToJson(_$ProductSizeImpl instance) =>
    <String, dynamic>{
      'size': instance.size,
      'price': instance.price,
      'discount_price': instance.discountPrice,
      'servings': instance.servings,
      'weight': instance.weight,
      'stock_quantity': instance.stockQuantity,
      'flavors': instance.flavors,
    };
