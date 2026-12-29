/// Pure Dart entity representing a single row in a Supplement Facts label.
class SupplementFactItemEntity {
  final String name;
  final String amount;
  final String? dailyValue;
  final int indent;
  final bool isBold;

  const SupplementFactItemEntity({
    required this.name,
    this.amount = '',
    this.dailyValue,
    this.indent = 0,
    this.isBold = false,
  });

  factory SupplementFactItemEntity.fromMap(Map<String, dynamic> map) {
    final rawIndent = map['indent'];
    final parsedIndent = rawIndent is int
        ? rawIndent
        : int.tryParse(rawIndent?.toString() ?? '') ?? 0;

    final rawDv = map['daily_value']?.toString().trim();
    return SupplementFactItemEntity(
      name: (map['name']?.toString() ?? '').trim(),
      amount: (map['amount']?.toString() ?? '').trim(),
      dailyValue: (rawDv != null && rawDv.isNotEmpty) ? rawDv : null,
      indent: parsedIndent.clamp(0, 3),
      isBold: map['is_bold'] == true || map['is_bold'] == 1,
    );
  }
}

/// Pure Dart entity representing a structured Supplement Facts panel.
/// Supports both the structured `items` schema and legacy flat keys
/// (`calories`, `protein`, `carbs`, `fat`, `sugar`, `allergens`).
class SupplementFactsEntity {
  final String? servingSize;
  final String? servingsPerContainer;
  final List<SupplementFactItemEntity> items;
  final List<String> footnotes;
  final List<String> allergens;

  const SupplementFactsEntity({
    this.servingSize,
    this.servingsPerContainer,
    this.items = const [],
    this.footnotes = const [],
    this.allergens = const [],
  });

  bool get isEmpty => items.isEmpty && allergens.isEmpty;
  bool get isNotEmpty => !isEmpty;

  static SupplementFactsEntity? fromNutritionFactsMap(
    Map<String, dynamic>? map, {
    String? fallbackServingSize,
    int? fallbackServingsPerContainer,
    String locale = 'en',
  }) {
    if (map == null || map.isEmpty) return null;

    final servingSize = _nonEmptyString(map['serving_size']) ??
        _nonEmptyString(fallbackServingSize);
    final servingsPerContainer = _nonEmptyString(map['servings_per_container']) ??
        ((fallbackServingsPerContainer != null && fallbackServingsPerContainer > 0)
            ? '$fallbackServingsPerContainer'
            : null);

    final items = <SupplementFactItemEntity>[];
    final rawItems = map['items'];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is Map) {
          final item = SupplementFactItemEntity.fromMap(
            Map<String, dynamic>.from(raw),
          );
          if (item.name.isNotEmpty) {
            items.add(item);
          }
        }
      }
    }

    // Backward compatibility for legacy products storing flat macro keys only
    if (items.isEmpty) {
      final legacyMappings = <(String key, String label, int indent, bool isBold)>[
        ('calories', 'Calories', 0, true),
        ('fat', 'Total Fat', 0, true),
        ('saturated_fat', 'Saturated Fat', 1, false),
        ('cholesterol', 'Cholesterol', 0, true),
        ('carbs', 'Total Carbohydrate', 0, true),
        ('fiber', 'Dietary Fiber', 1, false),
        ('sugar', 'Total Sugars', 1, false),
        ('added_sugar', 'Includes Added Sugars', 2, false),
        ('protein', 'Protein', 0, true),
        ('calcium', 'Calcium', 0, false),
        ('iron', 'Iron', 0, false),
        ('sodium', 'Sodium', 0, false),
        ('potassium', 'Potassium', 0, false),
      ];

      for (final (key, label, indent, isBold) in legacyMappings) {
        final value = _nonEmptyString(map[key]);
        if (value != null) {
          items.add(
            SupplementFactItemEntity(
              name: label,
              amount: value,
              indent: indent,
              isBold: isBold,
            ),
          );
        }
      }
    }

    final footnotes = _parseStringList(map['footnotes']);
    final allergens = _parseAllergenList(map['allergens'], locale: locale);

    final entity = SupplementFactsEntity(
      servingSize: servingSize,
      servingsPerContainer: servingsPerContainer,
      items: items,
      footnotes: footnotes,
      allergens: allergens,
    );

    return entity.isEmpty ? null : entity;
  }

  static String? _nonEmptyString(dynamic value) {
    final str = value?.toString().trim();
    return (str != null && str.isNotEmpty) ? str : null;
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is! List) return const [];
    return value
        .map((e) => e.toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  static List<String> _parseAllergenList(
    dynamic value, {
    required String locale,
  }) {
    if (value is! List) return const [];

    final results = <String>[];
    for (final entry in value) {
      String? resolved;
      if (entry is Map) {
        final ar = _nonEmptyString(entry['ar']);
        final en = _nonEmptyString(entry['en']);
        resolved = locale == 'ar' ? (ar ?? en) : (en ?? ar);
      } else {
        final raw = _nonEmptyString(entry);
        if (raw != null) {
          resolved = locale == 'en' ? _translateAllergenToEnglish(raw) : raw;
        }
      }

      if (resolved != null && resolved.isNotEmpty) {
        results.add(resolved);
      }
    }
    return results;
  }

  static String _translateAllergenToEnglish(String allergen) {
    final normalized = _normalizeArabic(allergen);
    return _arabicAllergenToEnglish[normalized] ?? allergen;
  }

  static String _normalizeArabic(String input) {
    var value = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    value = value
        .replaceAll(RegExp(r'[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
    if (value.startsWith('ال') && value.length > 3) {
      value = value.substring(2);
    }
    return value;
  }

  static const Map<String, String> _arabicAllergenToEnglish = {
    'حليب': 'Milk',
    'لبن': 'Milk',
    'البان': 'Dairy',
    'منتجات الالبان': 'Dairy',
    'مشتقات الحليب': 'Dairy',
    'لاكتوز': 'Lactose',
    'صويا': 'Soy',
    'فول الصويا': 'Soy',
    'فول صويا': 'Soy',
    'بيض': 'Egg',
    'قمح': 'Wheat',
    'جلوتين': 'Gluten',
    'غلوتين': 'Gluten',
    'مكسرات': 'Tree Nuts',
    'فول سوداني': 'Peanuts',
    'سمك': 'Fish',
    'اسماك': 'Fish',
    'محار': 'Shellfish',
    'قشريات': 'Shellfish',
    'سمسم': 'Sesame',
    'كافيين': 'Caffeine',
    'كبريتيت': 'Sulfites',
    'خردل': 'Mustard',
    'كرفس': 'Celery',
    'ترمس': 'Lupin',
  };
}
