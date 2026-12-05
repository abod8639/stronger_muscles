import 'package:material_ui/material_ui.dart' hide SearchBar;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stronger_muscles/core/components/components.dart';
import 'package:stronger_muscles/core/constants/app_colors.dart';
import 'package:stronger_muscles/core/constants/app_dimens.dart';
import 'package:stronger_muscles/features/home/presentation/controllers/home_controller.dart';
import 'package:stronger_muscles/features/home/presentation/controllers/categories_sections_controller.dart';
import 'package:stronger_muscles/features/search/search_feature.dart';
import 'package:stronger_muscles/features/home/presentation/widgets/shortcuts_row.dart';
import 'package:stronger_muscles/features/promo/promo_feature.dart';
import 'package:stronger_muscles/features/home/presentation/widgets/product_list.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';
import 'package:stronger_muscles/routes/routes.dart';

class HomeView extends ConsumerWidget {
  static const double _maxContentWidth = 1200.0;

  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(selectedCategoryIndexProvider);
    final sections =
        ref.watch(categoriesSectionsControllerProvider).valueOrNull;
    final selectedSectionId =
        (sections != null &&
                selectedIndex >= 0 &&
                selectedIndex < sections.length)
            ? sections[selectedIndex].id
            : '';
    final isHomeSelected = selectedIndex == 0;
    final isOffersSelected = selectedSectionId == 'offers';
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () =>
                  ref.read(homeControllerProvider.notifier).refreshHome(),
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  const SearchBar(),
                  const SliverToBoxAdapter(child: CategoriesShortcutsRow()),
                  if (isHomeSelected) ...[
                    const SliverToBoxAdapter(child: PromoBanner()),
                    SliverToBoxAdapter(
                      child: AppSectionTitle(
                        title:
                            l10n?.mostPopularOffers ?? 'الأكثر طلباً والعروض',
                        actionText: l10n?.seeAll ?? 'عرض الكل',
                        onActionTap: () => context.push(AppRoutes.products),
                        padding: const EdgeInsets.fromLTRB(
                          AppDimens.spacingLg,
                          AppDimens.spacingMd,
                          AppDimens.spacingSm,
                          AppDimens.spacingSm,
                        ),
                      ),
                    ),
                  ] else if (isOffersSelected) ...[
                    const SliverToBoxAdapter(child: PromoBanner()),
                    SliverToBoxAdapter(
                      child: AppSectionTitle(
                        title: l10n?.specialOffers ?? 'أقوى العروض والخصومات',
                        actionText: l10n?.seeAll ?? 'عرض الكل',
                        onActionTap: () =>
                            context.push(AppRoutes.products, extra: 'offers'),
                        padding: const EdgeInsets.fromLTRB(
                          AppDimens.spacingLg,
                          AppDimens.spacingMd,
                          AppDimens.spacingSm,
                          AppDimens.spacingSm,
                        ),
                      ),
                    ),
                  ],
                  const ProductList(),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppDimens.spacingLg + 4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
