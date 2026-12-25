String _readString(Object? value) => value?.toString() ?? '';

List<String> _readStringList(Object? value) {
  if (value is List<dynamic>) {
    return value.map((dynamic item) => item.toString()).toList();
  }
  return <String>[];
}

class PreservationEntry {
  const PreservationEntry({
    required this.id,
    required this.title,
    required this.method,
    required this.region,
    required this.era,
    required this.summary,
    required this.ingredients,
    required this.steps,
    required this.storageLife,
    required this.safetyNotes,
    required this.sourceNote,
  });

  final String id;
  final String title;
  final String method;
  final String region;
  final String era;
  final String summary;
  final List<String> ingredients;
  final List<String> steps;
  final String storageLife;
  final String safetyNotes;
  final String sourceNote;

  factory PreservationEntry.fromJson(Map<String, dynamic> json) {
    return PreservationEntry(
      id: _readString(json['id']),
      title: _readString(json['title']),
      method: _readString(json['method']),
      region: _readString(json['region']),
      era: _readString(json['era']),
      summary: _readString(json['summary']),
      ingredients: _readStringList(json['ingredients']),
      steps: _readStringList(json['steps']),
      storageLife: _readString(json['storageLife']),
      safetyNotes: _readString(json['safetyNotes']),
      sourceNote: _readString(json['sourceNote']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'method': method,
      'region': region,
      'era': era,
      'summary': summary,
      'ingredients': List<String>.from(ingredients),
      'steps': List<String>.from(steps),
      'storageLife': storageLife,
      'safetyNotes': safetyNotes,
      'sourceNote': sourceNote,
    };
  }

  PreservationEntry copyWith({
    String? id,
    String? title,
    String? method,
    String? region,
    String? era,
    String? summary,
    List<String>? ingredients,
    List<String>? steps,
    String? storageLife,
    String? safetyNotes,
    String? sourceNote,
  }) {
    return PreservationEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      method: method ?? this.method,
      region: region ?? this.region,
      era: era ?? this.era,
      summary: summary ?? this.summary,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      storageLife: storageLife ?? this.storageLife,
      safetyNotes: safetyNotes ?? this.safetyNotes,
      sourceNote: sourceNote ?? this.sourceNote,
    );
  }
}
