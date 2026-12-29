import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:stronger_muscles/core/components/app_svg_icon.dart';
import 'package:stronger_muscles/core/constants/app_assets.dart';
import 'package:stronger_muscles/core/constants/app_colors.dart';
import 'package:stronger_muscles/features/cart/cart_feature.dart';
import 'package:stronger_muscles/features/home/presentation/controllers/main_controller.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

/// App shell bottom navigation (home, wishlist, cart with count badge, profile).
class MainBottomNavigationBar extends ConsumerWidget {
  static const double _elevation = 8.0;
  static const double _iconSize = 24.0;
  static const double _selectedFontSize = 12.0;
  static const double _unselectedFontSize = 11.0;
  static const double _unselectedOpacity = 0.6;

  final StatefulNavigationShell? navigationShell;

  const MainBottomNavigationBar({super.key, this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final int tabIndex = navigationShell != null
        ? navigationShell!.currentIndex
        : ref.watch(mainControllerProvider);
    final cartState = ref.watch(cartControllerProvider);

    final selectedColor =
        theme.bottomNavigationBarTheme.selectedItemColor ??
        theme.colorScheme.primary;
    final unselectedColor =
        theme.bottomNavigationBarTheme.unselectedItemColor ??
        theme.colorScheme.onSurface.withValues(alpha: _unselectedOpacity);

    return BottomNavigationBar(
      landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
      currentIndex: tabIndex,
      onTap: (index) {
        if (navigationShell != null) {
          navigationShell!.goBranch(
            index,
            initialLocation: index == navigationShell!.currentIndex,
          );
        } else {
          ref.read(mainControllerProvider.notifier).changeTabIndex(index);
        }
      },
      type: BottomNavigationBarType.fixed,
      elevation: _elevation,
      backgroundColor:
          theme.bottomNavigationBarTheme.backgroundColor ??
          theme.colorScheme.surface,
      selectedItemColor: selectedColor,
      unselectedItemColor: unselectedColor,
      selectedFontSize: _selectedFontSize,
      unselectedFontSize: _unselectedFontSize,
      showUnselectedLabels: true,
      showSelectedLabels: true,
      enableFeedback: true,
      items: _buildNavigationItems(
        context,
        tabIndex,
        cartState.valueOrNull?.length ?? 0,
        selectedColor,
        unselectedColor,
      ),
    );
  }

  Widget _navIcon({
    required bool isSelected,
    required String activeAsset,
    required String inactiveAsset,
    required Color selectedColor,
    required Color unselectedColor,
  }) {
    return AppSvgIcon(
      isSelected ? activeAsset : inactiveAsset,
      size: _iconSize,
      color: isSelected ? selectedColor : unselectedColor,
    );
  }

  List<BottomNavigationBarItem> _buildNavigationItems(
    BuildContext context,
    int currentIndex,
    int cartCount,
    Color selectedColor,
    Color unselectedColor,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return [
      BottomNavigationBarItem(
        icon: _navIcon(
          isSelected: currentIndex == 0,
          activeAsset: AppAssets.navHomeActive,
          inactiveAsset: AppAssets.navHome,
          selectedColor: selectedColor,
          unselectedColor: unselectedColor,
        ),
        label: l10n.home,
        tooltip: l10n.navigateToHome,
      ),
      BottomNavigationBarItem(
        icon: _navIcon(
          isSelected: currentIndex == 1,
          activeAsset: AppAssets.navWishlistActive,
          inactiveAsset: AppAssets.navWishlist,
          selectedColor: selectedColor,
          unselectedColor: unselectedColor,
        ),
        label: l10n.wishlist,
        tooltip: l10n.navigateToWishlist,
      ),
      BottomNavigationBarItem(
        icon: Badge(
          isLabelVisible: cartCount > 0,
          label: Text('$cartCount'),
          backgroundColor: AppColors.primary,
          textColor: AppColors.white,
          child: _navIcon(
            isSelected: currentIndex == 2,
            activeAsset: AppAssets.navCartActive,
            inactiveAsset: AppAssets.navCart,
            selectedColor: selectedColor,
            unselectedColor: unselectedColor,
          ),
        ),
        label: l10n.cart,
        tooltip: l10n.navigateToCart,
      ),
      BottomNavigationBarItem(
        icon: _navIcon(
          isSelected: currentIndex == 3,
          activeAsset: AppAssets.navProfileActive,
          inactiveAsset: AppAssets.navProfile,
          selectedColor: selectedColor,
          unselectedColor: unselectedColor,
        ),
        label: l10n.profile,
        tooltip: l10n.navigateToProfile,
      ),
    ];
  }
}
