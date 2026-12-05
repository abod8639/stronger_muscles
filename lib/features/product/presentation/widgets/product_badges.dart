import 'package:material_ui/material_ui.dart';
import 'package:stronger_muscles/core/components/app_badge.dart';
import 'package:stronger_muscles/core/constants/app_colors.dart';
import 'package:stronger_muscles/core/constants/app_dimens.dart';
import 'package:stronger_muscles/features/product/data/models/product_model.dart';
import 'package:stronger_muscles/features/product/domain/entities/product_entity.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

/// Promo and status badges for a product (discount, new arrival, best seller, featured, out of stock).
///
/// Follows Clean Architecture by directly supporting pure domain [ProductEntity],
/// while also offering a [ProductBadges.fromModel] factory for backward compatibility
/// with legacy [ProductModel] callers.
class ProductBadges extends StatelessWidget {
  final bool hasDiscount;
  final double discountPercentage;
  final bool newArrival;
  final bool bestSeller;
  final bool featured;
  final int stockQuantity;
  final double alpha;
  final bool showOutOfStock;
  final bool showFeatured;
  final bool showDiscount;
  final bool showNew;
  final bool showBestSeller;
  final double spacing;
  final double runSpacing;
  final Axis direction;
  final WrapAlignment alignment;
  final Color? textColor;
  final int? maxBadges;

  const ProductBadges({
    super.key,
    this.hasDiscount = false,
    this.discountPercentage = 0.0,
    this.newArrival = false,
    this.bestSeller = false,
    this.featured = false,
    this.stockQuantity = 1,
    this.alpha = 0.4,
    this.showOutOfStock = true,
    this.showFeatured = true,
    this.showNew = true,
    this.showBestSeller = true,
    this.showDiscount = true,
    this.spacing = AppDimens.spacingSm,
    this.runSpacing = AppDimens.spacingSm,
    this.direction = Axis.horizontal,
    this.alignment = WrapAlignment.start,
    this.textColor,
    this.maxBadges,
  });

  /// Instantiates [ProductBadges] from a pure domain [ProductEntity].
  ProductBadges.fromEntity({
    super.key,
    required ProductEntity product,
    this.alpha = 0.4,
    this.showOutOfStock = true,
    this.showFeatured = true,
    this.showNew = true,
    this.showBestSeller = true,
    this.showDiscount = true,
    this.spacing = AppDimens.spacingSm,
    this.runSpacing = AppDimens.spacingSm,
    this.direction = Axis.horizontal,
    this.alignment = WrapAlignment.start,
    this.textColor,
    this.maxBadges,
  }) : hasDiscount = product.hasDiscount,
       discountPercentage = product.discountPercentage,
       newArrival = product.newArrival,
       bestSeller = product.bestSeller,
       featured = product.featured,
       stockQuantity = product.stockQuantity;

  /// Instantiates [ProductBadges] from a data layer [ProductModel].
  ProductBadges.fromModel({
    super.key,
    required ProductModel model,
    this.alpha = 0.4,
    this.showOutOfStock = true,
    this.showFeatured = true,
    this.showNew = true,
    this.showBestSeller = true,
    this.showDiscount = true,
    this.spacing = AppDimens.spacingSm,
    this.runSpacing = AppDimens.spacingSm,
    this.direction = Axis.horizontal,
    this.alignment = WrapAlignment.start,
    this.textColor,
    this.maxBadges,
  }) : hasDiscount = model.hasDiscount,
       discountPercentage = model.discountPercentage,
       newArrival = model.newArrival,
       bestSeller = model.bestSeller,
       featured = model.featured,
       stockQuantity = model.stockQuantity;

  /// Checks whether a given [ProductEntity] has any badges to display.
  static bool hasAnyBadge(ProductEntity product, {bool checkStock = true}) {
    return product.hasDiscount ||
        product.newArrival ||
        product.bestSeller ||
        product.featured ||
        (checkStock && product.stockQuantity <= 0);
  }

  /// Checks whether a given [ProductModel] has any badges to display.
  static bool hasAnyModelBadge(ProductModel model, {bool checkStock = true}) {
    return model.hasDiscount ||
        model.newArrival ||
        model.bestSeller ||
        model.featured ||
        (checkStock && model.stockQuantity <= 0);
  }

  /// Whether this widget instance has at least one badge condition met.
  bool get hasBadges =>
      (hasDiscount && discountPercentage > 0) ||
      newArrival ||
      bestSeller ||
      featured ||
      (showOutOfStock && stockQuantity <= 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null || !hasBadges) return const SizedBox.shrink();

    final effectiveTextColor =
        textColor ?? Theme.of(context).colorScheme.onPrimary;

    final badges = <Widget>[
      if (showDiscount && hasDiscount && discountPercentage > 0)
        _buildBadge(
          label: '${discountPercentage.toInt()}% ${l10n.percentOff}',
          color: AppColors.error,
          textColor: effectiveTextColor,
        ),
      if (showNew && newArrival)
        _buildBadge(
          label: l10n.newArrival,
          color: AppColors.success,
          textColor: effectiveTextColor,
        ),
      if (showBestSeller && bestSeller)
        _buildBadge(
          label: l10n.bestSeller,
          color: AppColors.warning,
          textColor: effectiveTextColor,
        ),
      if (showFeatured && featured)
        _buildBadge(
          label: l10n.featured,
          color: AppColors.primary,
          textColor: effectiveTextColor,
        ),
      if (showOutOfStock && stockQuantity <= 0)
        _buildBadge(
          label: l10n.outOfStock,
          color: AppColors.error,
          textColor: effectiveTextColor,
        ),
    ];

    if (badges.isEmpty) return const SizedBox.shrink();

    final displayedBadges = maxBadges != null
        ? badges.take(maxBadges!).toList()
        : badges;

    return Wrap(
      direction: direction,
      alignment: alignment,
      spacing: spacing,
      runSpacing: runSpacing,
      children: displayedBadges,
    );
  }

  Widget _buildBadge({
    required String label,
    required Color color,
    required Color textColor,
  }) {
    return AppBadge(
      label: label,
      color: color,
      textColor: textColor,
      alpha: alpha,
    );
  }
}

/// Backward compatibility helper.
/// Prefer using [ProductBadges.fromModel] or [ProductBadges.fromEntity].
@Deprecated('Use ProductBadges.fromModel or ProductBadges.fromEntity instead')
Widget buildProductBadges(
  ProductModel product,
  BuildContext context,
  double alpha,
) {
  return ProductBadges.fromModel(model: product, alpha: alpha);
}
