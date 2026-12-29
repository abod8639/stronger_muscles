import 'package:material_ui/material_ui.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'promo_model.freezed.dart';
part 'promo_model.g.dart';

@freezed
class PromoModel with _$PromoModel {
  @HiveType(typeId: 10)
  const factory PromoModel({
    @HiveField(0) required int id,
    @HiveField(1) String? title,
    @HiveField(2) String? subtitle,
    @HiveField(3) @JsonKey(name: 'image_url') required String imageUrl,
    @HiveField(4)
    @JsonKey(name: 'button_text', defaultValue: 'عرض الآن')
    required String buttonText,
    @HiveField(5)
    @JsonKey(name: 'background_color', defaultValue: '#FFFFFF')
    required String hexBackgroundColor,
    @HiveField(6)
    @JsonKey(name: 'target_type', defaultValue: 'none')
    required String targetType,
    @HiveField(7) @JsonKey(name: 'target_id') String? targetId,
    @HiveField(8) @JsonKey(name: 'target_name') String? targetName,
  }) = _PromoModel;

  const PromoModel._();

  factory PromoModel.fromJson(Map<String, dynamic> json) =>
      _$PromoModelFromJson(json);

  Color get backgroundColor {
    try {
      final hex = hexBackgroundColor.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return Colors.white;
    }
  }
}
