import 'package:material_ui/material_ui.dart';
import 'package:stronger_muscles/core/constants/app_assets.dart';
import 'package:stronger_muscles/features/home/domain/entities/selection_entity.dart';
import 'package:stronger_muscles/l10n/generated/app_localizations.dart';

/// Extension on domain [SelectionEntity] to map domain identifier / iconKey to presentation icons.
/// Ensures the domain layer remains 100% pure Dart while the presentation layer handles UI icons.
extension SelectionEntityUiX on SelectionEntity {
  IconData get icon => SelectionUiMapper.resolveIcon(iconKey ?? id);

  String get svgAsset =>
      SelectionUiMapper.resolveSvgAsset(iconKey ?? id, fallbackLabel: label);

  /// Localized label for the category key (falls back to the raw key).
  String localizedLabel(AppLocalizations? l10n) {
    if (l10n == null) return label;
    return switch (label) {
      'categoryHome' => l10n.categoryHome,
      'categoryOffers' => l10n.categoryOffers,
      'offers' => l10n.categoryOffers,
      'categoryProtein' => l10n.categoryProtein,
      'categoryAmino' => l10n.categoryAmino,
      'categoryVitamins' => l10n.categoryVitamins,
      'categoryPreWorkout' => l10n.categoryPreWorkout,
      'categoryRecovery' => l10n.categoryRecovery,
      'categoryFatBurner' => l10n.categoryFatBurner,
      'categoryHealth' => l10n.categoryHealth,
      'categoryCarb' => l10n.categoryCarb,
      'categoryCreatine' => l10n.categoryCreatine,
      _ => label,
    };
  }
}

/// Presentation helper responsible for mapping category keys to appropriate UI icons.
class SelectionUiMapper {
  const SelectionUiMapper._();

  static const Map<String, IconData> _iconMap = <String, IconData>{
    '': Icons.home,
    'home': Icons.home,
    'categoryhome': Icons.home,
    'offers': Icons.local_offer,
    'offer': Icons.local_offer,
    'categoryoffers': Icons.local_offer,
    'discount': Icons.local_offer,
    'protein': Icons.fitness_center,
    'creatine': Icons.cookie_outlined,
    'amino': Icons.local_drink,
    'amino-acid': Icons.local_drink,
    'vitamins': Icons.medication,
    'preworkout': Icons.flash_on,
    'pre-workout': Icons.flash_on,
    'recovery': Icons.healing,
    'fat-burner': Icons.local_fire_department_outlined,
    'health': Icons.favorite,
    'mass-gainers': Icons.man_3_sharp,
    'massgainer': Icons.man_3_sharp,
    'carb': Icons.bakery_dining_outlined,
    'accessories': Icons.sports_tennis,
    'bcaa': Icons.water_drop_outlined,
  };

  static const Map<String, String> _svgMap = <String, String>{
    '': AppAssets.navHomeActive,
    'home': AppAssets.navHomeActive,
    'categoryhome': AppAssets.navHomeActive,
    'offers': AppAssets.catOffers,
    'offer': AppAssets.catOffers,
    'categoryoffers': AppAssets.catOffers,
    'discount': AppAssets.catOffers,
    'protein': AppAssets.catProtein,
    'categoryprotein': AppAssets.catProtein,
    'creatine': AppAssets.catCreatine,
    'categorycreatine': AppAssets.catCreatine,
    'amino': AppAssets.catAmino,
    'amino-acid': AppAssets.catAmino,
    'amino-acids': AppAssets.catAmino,
    'categoryamino': AppAssets.catAmino,
    'bcaa': AppAssets.catBcaa,
    'categorybcaa': AppAssets.catBcaa,
    'vitamins': AppAssets.catVitamins,
    'vitamin': AppAssets.catVitamins,
    'categoryvitamins': AppAssets.catVitamins,
    'preworkout': AppAssets.catPreWorkout,
    'pre-workout': AppAssets.catPreWorkout,
    'preworkouts': AppAssets.catPreWorkout,
    'categorypreworkout': AppAssets.catPreWorkout,
    'recovery': AppAssets.catRecovery,
    'categoryrecovery': AppAssets.catRecovery,
    'fat-burner': AppAssets.catFatBurner,
    'fatburner': AppAssets.catFatBurner,
    'fat-burners': AppAssets.catFatBurner,
    'categoryfatburner': AppAssets.catFatBurner,
    'health': AppAssets.catHealth,
    'categoryhealth': AppAssets.catHealth,
    'mass': AppAssets.catMassGainer,
    'mass-gainer': AppAssets.catMassGainer,
    'mass-gainers': AppAssets.catMassGainer,
    'massgainer': AppAssets.catMassGainer,
    'gainer': AppAssets.catMassGainer,
    'gainers': AppAssets.catMassGainer,
    'bulk': AppAssets.catMassGainer,
    'bulking': AppAssets.catMassGainer,
    'categorymassgainer': AppAssets.catMassGainer,
    'carb': AppAssets.catCarb,
    'carbs': AppAssets.catCarb,
    'carbohydrates': AppAssets.catCarb,
    'categorycarb': AppAssets.catCarb,
    'accessories': AppAssets.catAccessories,
    'accessory': AppAssets.catAccessories,
    'categoryaccessories': AppAssets.catAccessories,
    'support-male': AppAssets.catMaleSupport,
    'male-support': AppAssets.catMaleSupport,
    'malesupport': AppAssets.catMaleSupport,
    'male': AppAssets.catMaleSupport,
    'men': AppAssets.catMaleSupport,
    'testosterone': AppAssets.catMaleSupport,
    'creams': AppAssets.catCreams,
    'cream': AppAssets.catCreams,
    'gel': AppAssets.catCreams,
    'gels': AppAssets.catCreams,
    'balm': AppAssets.catCreams,
  };

  static IconData resolveIcon(dynamic iconValue) {
    final key = _normalizeKey(iconValue);
    return _iconMap[key] ?? Icons.category;
  }

  static String resolveSvgAsset(dynamic iconValue, {String? fallbackLabel}) {
    final key = _normalizeKey(iconValue);
    final exact = _svgMap[key];
    if (exact != null) return exact;

    final matchedFromKey = _matchByKeyword(key);
    if (matchedFromKey != null) return matchedFromKey;

    if (fallbackLabel != null && fallbackLabel.trim().isNotEmpty) {
      final normalizedLabel = _normalizeKey(fallbackLabel);
      final exactLabel = _svgMap[normalizedLabel];
      if (exactLabel != null) return exactLabel;

      final matchedFromLabel = _matchByKeyword(normalizedLabel);
      if (matchedFromLabel != null) return matchedFromLabel;
    }

    return AppAssets.catDefault;
  }

  static String _normalizeKey(dynamic value) {
    return (value?.toString() ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('_', '-')
        .replaceAll(RegExp(r'\s+'), '-');
  }

  static String? _matchByKeyword(String text) {
    if (text.isEmpty) return AppAssets.navHomeActive;
    if (text.contains('home') || text.contains('رئيس')) {
      return AppAssets.navHomeActive;
    }
    if (text.contains('offer') ||
        text.contains('discount') ||
        text.contains('sale') ||
        text.contains('عرض') ||
        text.contains('عروض') ||
        text.contains('خصم')) {
      return AppAssets.catOffers;
    }
    if (text.contains('mass') ||
        text.contains('gainer') ||
        text.contains('bulk') ||
        text.contains('ضخام') ||
        text.contains('تضخيم') ||
        text.contains('زيادة-وزن')) {
      return AppAssets.catMassGainer;
    }
    if (text.contains('protein') ||
        text.contains('whey') ||
        text.contains('بروتين')) {
      return AppAssets.catProtein;
    }
    if (text.contains('pre-work') ||
        text.contains('prework') ||
        text.contains('energy') ||
        text.contains('طاق')) {
      return AppAssets.catPreWorkout;
    }
    if (text.contains('creatine') || text.contains('كرياتين')) {
      return AppAssets.catCreatine;
    }
    if (text.contains('bcaa')) return AppAssets.catBcaa;
    if (text.contains('amino') ||
        text.contains('امينو') ||
        text.contains('أمينو')) {
      return AppAssets.catAmino;
    }
    if (text.contains('vitamin') || text.contains('فيتامين')) {
      return AppAssets.catVitamins;
    }
    if (text.contains('recover') ||
        text.contains('تعافي') ||
        text.contains('استشفاء')) {
      return AppAssets.catRecovery;
    }
    if (text.contains('burn') || text.contains('حرق') || text.contains('تنشيف')) {
      return AppAssets.catFatBurner;
    }
    if (text.contains('health') ||
        text.contains('صح') ||
        text.contains('مناعة')) {
      return AppAssets.catHealth;
    }
    if (text.contains('carb') ||
        text.contains('كربو') ||
        text.contains('كارب')) {
      return AppAssets.catCarb;
    }
    if (text.contains('accessor') ||
        text.contains('اكسسوار') ||
        text.contains('إكسسوار') ||
        text.contains('معدات')) {
      return AppAssets.catAccessories;
    }
    if (text.contains('male') ||
        text.contains('men-support') ||
        text.contains('testo') ||
        text.contains('رجال') ||
        text.contains('رجالي') ||
        text.contains('تستوستيرون')) {
      return AppAssets.catMaleSupport;
    }
    if (text.contains('cream') ||
        text.contains('gel') ||
        text.contains('balm') ||
        text.contains('lotion') ||
        text.contains('كريم') ||
        text.contains('دهان') ||
        text.contains('مرهم')) {
      return AppAssets.catCreams;
    }
    return null;
  }
}
