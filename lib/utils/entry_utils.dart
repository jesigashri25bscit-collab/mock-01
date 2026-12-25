import 'package:flutter/material.dart';

import '../models/preservation_entry.dart';

/// Returns the theme color associated with [method].
///
/// Example:
/// ```dart
/// getMethodColor('Fermenting'); // Color(0xFFB85C38)
/// ```
Color getMethodColor(String method) {
  switch (method) {
    case 'Fermenting':
      return const Color(0xFFC56D48); // Terracotta
    case 'Drying':
      return const Color(0xFFD6AE64); // Antique Gold
    case 'Curing':
      return const Color(0xFF9C4E2E); // Deep Terracotta Clay
    case 'Smoking':
      return const Color(0xFF173D32); // Forest Green
    case 'Cold Storage':
      return const Color(0xFF2E5E4E); // Deep Botanical Green
    case 'Pickling':
      return const Color(0xFF8C7338); // Aged Brass Olive
    default:
      return const Color(0xFF173D32);
  }
}

/// Returns the bundled heritage food photograph asset path for [entry].
String getEntryImageAsset(PreservationEntry entry) {
  switch (entry.id) {
    case 'lacto-fermentation':
      return 'assets/images/featured_fermentation.jpg';
    case 'sun-drying':
      return 'assets/images/method_drying.jpg';
    case 'pickling-in-vinegar':
      return 'assets/images/method_pickling.jpg';
    case 'smoking':
      return 'assets/images/method_smoking.jpg';
    case 'salt-curing':
    case 'oil-confit':
    case 'sugar-preserving':
      return 'assets/images/cat_traditional_snacks.jpg';
    case 'root-cellaring':
      return 'assets/images/welcome_heritage_bg.jpg';
  }

  switch (entry.method) {
    case 'Fermenting':
      return 'assets/images/featured_fermentation.jpg';
    case 'Drying':
      return 'assets/images/method_drying.jpg';
    case 'Pickling':
      return 'assets/images/method_pickling.jpg';
    case 'Smoking':
      return 'assets/images/method_smoking.jpg';
    case 'Curing':
      return 'assets/images/cat_traditional_snacks.jpg';
    case 'Cold Storage':
      return 'assets/images/welcome_heritage_bg.jpg';
    default:
      return 'assets/images/welcome_heritage_bg.jpg';
  }
}

/// Normalizes [value] for case-insensitive comparisons.
///
/// Example:
/// ```dart
/// normalizeText('  Root  Cellaring '); // 'root cellaring'
/// ```
String normalizeText(String value) {
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

/// Checks whether [entry] matches [query] by title, region, era, method,
/// or ingredients.
///
/// Example:
/// ```dart
/// matchesQuery(entry, 'vinegar'); // true when an ingredient contains vinegar
/// ```
bool matchesQuery(PreservationEntry entry, String query) {
  final String normalizedQuery = normalizeText(query);
  if (normalizedQuery.isEmpty) {
    return true;
  }

  final List<String> searchableValues = <String>[
    entry.title,
    entry.region,
    entry.era,
    entry.method,
    ...entry.ingredients,
  ];

  return searchableValues.any(
    (String value) => normalizeText(value).contains(normalizedQuery),
  );
}

/// Returns human-readable labels explaining which fields of [entry] matched
/// [query] (food name, ingredient, region, era, or preservation method).
List<String> getMatchLabels(PreservationEntry entry, String query) {
  final String normalizedQuery = normalizeText(query);
  if (normalizedQuery.isEmpty) {
    return const <String>[];
  }

  final List<String> labels = <String>[];
  if (normalizeText(entry.title).contains(normalizedQuery)) {
    labels.add('Name');
  }
  if (normalizeText(entry.method).contains(normalizedQuery)) {
    labels.add('Method: ${entry.method}');
  }
  if (normalizeText(entry.region).contains(normalizedQuery)) {
    labels.add('Region');
  }
  if (normalizeText(entry.era).contains(normalizedQuery)) {
    labels.add('Era');
  }
  for (final String ingredient in entry.ingredients) {
    if (normalizeText(ingredient).contains(normalizedQuery)) {
      labels.add('Ingredient: $ingredient');
      break;
    }
  }
  return labels;
}

/// Filters [entries] by [query], [method], and [favoriteIds].
///
/// Pass `method: 'All'` or omit [method] to skip method filtering. Set
/// [favoritesOnly] to true to keep only ids found in [favoriteIds].
///
/// Example:
/// ```dart
/// final visible = filterEntries(
///   entries,
///   query: 'salt',
///   method: 'Curing',
///   favoritesOnly: true,
///   favoriteIds: {'entry-1'},
/// );
/// ```
List<PreservationEntry> filterEntries(
  Iterable<PreservationEntry> entries, {
  String query = '',
  String? method,
  bool favoritesOnly = false,
  Set<String> favoriteIds = const <String>{},
}) {
  final String normalizedMethod = normalizeText(method ?? '');
  final bool hasMethodFilter =
      normalizedMethod.isNotEmpty && normalizedMethod != 'all';

  return entries.where((PreservationEntry entry) {
    if (hasMethodFilter &&
        normalizeText(entry.method) != normalizedMethod) {
      return false;
    }
    if (favoritesOnly && !favoriteIds.contains(entry.id)) {
      return false;
    }
    return matchesQuery(entry, query);
  }).toList();
}

/// Groups [entries] by their preservation method while preserving order.
///
/// Example:
/// ```dart
/// final grouped = groupByMethod(entries);
/// final curingEntries = grouped['Curing'] ?? <PreservationEntry>[];
/// ```
Map<String, List<PreservationEntry>> groupByMethod(
  Iterable<PreservationEntry> entries,
) {
  final Map<String, List<PreservationEntry>> grouped =
      <String, List<PreservationEntry>>{};

  for (final PreservationEntry entry in entries) {
    grouped.putIfAbsent(entry.method, () => <PreservationEntry>[]).add(entry);
  }

  return grouped;
}

/// Formats a one-based step number and total as a readable label.
///
/// Example:
/// ```dart
/// formatStepLabel(1, 4); // 'Step 1 of 4'
/// ```
String formatStepLabel(int stepNumber, int totalSteps) {
  return 'Step $stepNumber of $totalSteps';
}
