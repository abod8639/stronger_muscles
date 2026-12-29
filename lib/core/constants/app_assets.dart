/// Centralized SVG asset paths for the application.
class AppAssets {
  AppAssets._();

  static const String _svgDir = 'assets/svg';

  // Header & Search
  static const String icSearch = '$_svgDir/ic_search.svg';
  static const String icFilter = '$_svgDir/ic_filter.svg';
  static const String icNotification = '$_svgDir/ic_notification.svg';

  // Bottom Navigation
  static const String navHome = '$_svgDir/nav_home.svg';
  static const String navHomeActive = '$_svgDir/nav_home_active.svg';
  static const String navWishlist = '$_svgDir/nav_wishlist.svg';
  static const String navWishlistActive = '$_svgDir/nav_wishlist_active.svg';
  static const String navCart = '$_svgDir/nav_cart.svg';
  static const String navCartActive = '$_svgDir/nav_cart_active.svg';
  static const String navProfile = '$_svgDir/nav_profile.svg';
  static const String navProfileActive = '$_svgDir/nav_profile_active.svg';

  // Categories
  static const String catOffers = '$_svgDir/cat_offers.svg';
  static const String catProtein = '$_svgDir/cat_protein.svg';
  static const String catMassGainer = '$_svgDir/cat_mass_gainer.svg';
  static const String catPreWorkout = '$_svgDir/cat_preworkout.svg';
  static const String catCreatine = '$_svgDir/cat_creatine.svg';
  static const String catAmino = '$_svgDir/cat_amino.svg';
  static const String catBcaa = '$_svgDir/cat_bcaa.svg';
  static const String catVitamins = '$_svgDir/cat_vitamins.svg';
  static const String catRecovery = '$_svgDir/cat_recovery.svg';
  static const String catFatBurner = '$_svgDir/cat_fat_burner.svg';
  static const String catHealth = '$_svgDir/cat_health.svg';
  static const String catCarb = '$_svgDir/cat_carb.svg';
  static const String catAccessories = '$_svgDir/cat_accessories.svg';
  static const String catMaleSupport = '$_svgDir/cat_male_support.svg';
  static const String catCreams = '$_svgDir/cat_creams.svg';
  static const String catDefault = '$_svgDir/cat_default.svg';

  /// All registered SVG icon paths (useful for smoke/asset validation tests).
  static const List<String> allSvgIcons = [
    icSearch,
    icFilter,
    icNotification,
    navHome,
    navHomeActive,
    navWishlist,
    navWishlistActive,
    navCart,
    navCartActive,
    navProfile,
    navProfileActive,
    catOffers,
    catProtein,
    catMassGainer,
    catPreWorkout,
    catCreatine,
    catAmino,
    catBcaa,
    catVitamins,
    catRecovery,
    catFatBurner,
    catHealth,
    catCarb,
    catAccessories,
    catMaleSupport,
    catCreams,
    catDefault,
  ];
}
