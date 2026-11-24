import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Portfolio experience entry synchronized with the Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  /// Mapping between Django category slugs and human-readable labels.
  static const Map<String, String> categoryLabels = {
    'full-time': 'Full-Time',
    'part-time': 'Part-Time',
    'internship': 'Internship',
    'research': 'Research',
    'volunteer': 'Volunteer',
    'freelance': 'Freelance',
  };

  const Experience({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    this.categoryDisplay = '',
    this.thumbnail = '',
    this.startedAt,
    this.endedAt,
    this.isOngoing = true,
    this.vouchCount = 0,
    this.isVouched = false,
    this.vouchedByNames = '',
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String description;
  final String category;
  @JsonKey(defaultValue: '', includeToJson: false)
  final String categoryDisplay;
  @JsonKey(defaultValue: '')
  final String thumbnail;
  @JsonKey(includeToJson: false)
  final String? startedAt;
  @JsonKey(includeToJson: false)
  final String? endedAt;
  @JsonKey(defaultValue: true)
  final bool isOngoing;
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int vouchCount;
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isVouched;
  @JsonKey(defaultValue: '', includeToJson: false)
  final String vouchedByNames;

  /// Returns server-provided category label or falls back to local mapping.
  String get displayCategory => categoryDisplay.isNotEmpty
      ? categoryDisplay
      : (categoryLabels[category] ?? category);

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
