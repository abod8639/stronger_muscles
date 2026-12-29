import 'package:material_ui/material_ui.dart';
import 'package:stronger_muscles/core/components/components.dart';
import 'package:stronger_muscles/core/constants/app_colors.dart';
import 'package:stronger_muscles/core/constants/app_dimens.dart';
import 'package:stronger_muscles/core/theme/theme.dart';
import 'package:stronger_muscles/features/product/domain/entities/supplement_facts_entity.dart';
import 'package:stronger_muscles/features/product/product_feature.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

/// Native Supplement Facts label styled to match the application's dark/light theme.
/// Renders in English LTR to preserve authentic supplement-label readability.
class ProductSupplementFactsSection extends StatelessWidget {
  final ProductModel product;
  final dynamic selectedSize;

  const ProductSupplementFactsSection({
    super.key,
    required this.product,
    this.selectedSize,
  });

  static const double _dailyValueColumnWidth = 64.0;
  static const double _amountColumnWidth = 68.0;
  static const List<FontFeature> _tabularNumbers = [
    FontFeature.tabularFigures(),
  ];

  @override
  Widget build(BuildContext context) {
    final customServingSize = selectedSize is ProductSize
        ? selectedSize.weight
        : (selectedSize is ProductSizeEntity
            ? selectedSize.weight
            : selectedSize?.weight?.toString());
    final customServings = selectedSize is ProductSize
        ? selectedSize.servings
        : (selectedSize is ProductSizeEntity
            ? selectedSize.servings
            : (selectedSize?.servings is int
                ? selectedSize.servings as int
                : int.tryParse(selectedSize?.servings?.toString() ?? '')));

    final locale = Localizations.localeOf(context).languageCode;
    final facts = SupplementFactsEntity.fromNutritionFactsMap(
      product.nutritionFacts,
      fallbackServingSize: customServingSize ?? product.servingSize,
      fallbackServingsPerContainer:
          customServings ??
          (product.servingsPerContainer > 0
              ? product.servingsPerContainer
              : null),
      locale: locale,
    );

    if (facts == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final colorScheme = context.colorScheme;
    final onSurface = colorScheme.onSurface;
    final muted = colorScheme.onSurfaceVariant;
    final strongRuleColor = onSurface.withValues(alpha: 0.78);
    final thinRuleColor = colorScheme.outlineVariant.withValues(alpha: 0.7);
    final hasAnyDailyValue = facts.items.any((i) => i.dailyValue != null);

    // Override serving header if user switched product size variant
    final displayServingSize = customServingSize ?? facts.servingSize;
    final displayServings = customServings != null
        ? '$customServings'
        : facts.servingsPerContainer;

    final effectiveFootnotes = facts.footnotes.isNotEmpty
        ? facts.footnotes
        : (hasAnyDailyValue
            ? const [
                '* Percent Daily Values are based on a 2,000 calorie diet.',
                '† Daily Value not established.',
              ]
            : const <String>[]);

    return AppSectionCard(
      title: l10n.supplementFacts,
      icon: Icons.fact_check_outlined,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Container(
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.55),
            borderRadius: AppRadius.allMd,
            border: Border.all(
              color: onSurface.withValues(alpha: 0.22),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Label title
              Text(
                'Supplement Facts',
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  color: onSurface,
                ),
              ),
              if (displayServingSize != null &&
                  displayServingSize.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  'Serving Size: $displayServingSize',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: onSurface.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],
              if (displayServings != null && displayServings.isNotEmpty) ...[
                const SizedBox(height: 1),
                Text(
                  'Servings Per Container: $displayServings',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: onSurface.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                ),
              ],

              if (facts.items.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(height: 6, color: strongRuleColor),
                const SizedBox(height: 5),

                // Column header row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Amount Per Serving',
                        style: context.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: onSurface,
                        ),
                      ),
                    ),
                    if (hasAnyDailyValue)
                      SizedBox(
                        width: _dailyValueColumnWidth + 24,
                        child: Text(
                          '% Daily Value',
                          textAlign: TextAlign.end,
                          style: context.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: onSurface,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Container(height: 3, color: strongRuleColor),

                // Nutrient rows
                for (final (index, item) in facts.items.indexed) ...[
                  if (index > 0)
                    Container(
                      margin: EdgeInsets.only(left: item.indent * 16.0),
                      height: 1,
                      color: thinRuleColor,
                    ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: item.indent * 16.0,
                      top: 5.5,
                      bottom: 5.5,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: item.indent >= 2 ? muted : onSurface,
                              fontWeight: item.isBold
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              fontSize: item.indent >= 2 ? 12.5 : 13.5,
                              height: 1.25,
                            ),
                          ),
                        ),
                        if (item.amount.isNotEmpty)
                          SizedBox(
                            width: _amountColumnWidth,
                            child: Text(
                              item.amount,
                              textAlign: TextAlign.end,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: onSurface,
                                fontWeight: item.isBold
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 13.5,
                                fontFeatures: _tabularNumbers,
                                height: 1.25,
                              ),
                            ),
                          ),
                        if (hasAnyDailyValue)
                          SizedBox(
                            width: _dailyValueColumnWidth,
                            child: Text(
                              item.dailyValue ?? '',
                              textAlign: TextAlign.end,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: onSurface,
                                fontWeight: item.dailyValue != null &&
                                        item.dailyValue!.contains('%')
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                fontSize: 13.5,
                                fontFeatures: _tabularNumbers,
                                height: 1.25,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],

                Container(height: 4, color: strongRuleColor),
              ],

              // Footnotes
              if (effectiveFootnotes.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final note in effectiveFootnotes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      note,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: muted,
                        fontSize: 11.5,
                        height: 1.35,
                      ),
                    ),
                  ),
              ],

              // Allergens
              if (facts.allergens.isNotEmpty) ...[
                const SizedBox(height: AppDimens.spacingSm),
                Divider(height: 12, color: thinRuleColor),
                Text(
                  'Allergens',
                  style: context.textTheme.labelSmall?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final allergen in facts.allergens)
                      AppBadge(
                        label: allergen,
                        color: AppColors.error,
                        alpha: 0.12,
                        borderRadius: AppRadius.allPill,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        textStyle: context.textTheme.labelSmall?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
