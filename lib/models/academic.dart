import 'package:json_annotation/json_annotation.dart';

part 'academic.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Academic {
  const Academic({
    required this.institution,
    required this.period,
    required this.description,
    this.image,
    this.order = 0,
    this.id,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Academic.fromJson(Map<String, dynamic> json) =>
      _$AcademicFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String institution;
  final String period;
  final String description;

  final String? image;

  @JsonKey(defaultValue: 0)
  final int order;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$AcademicToJson(this);
}
