import 'package:json_annotation/json_annotation.dart';

part 'poi.g.dart';

@JsonSerializable()
class POI {
  final String? id;
  final String projectId;
  final String name;
  final Map<String, dynamic>? properties;
  final GeoJSONPoint geometry;

  POI({
    this.id,
    required this.projectId,
    required this.name,
    this.properties,
    required this.geometry,
  });

  factory POI.fromJson(Map<String, dynamic> json) => _$POIFromJson(json);
  Map<String, dynamic> toJson() => _$POIToJson(this);
}

@JsonSerializable()
class GeoJSONPoint {
  final String type;
  final List<double> coordinates;

  GeoJSONPoint({
    this.type = 'Point',
    required this.coordinates,
  });

  factory GeoJSONPoint.fromJson(Map<String, dynamic> json) => _$GeoJSONPointFromJson(json);
  Map<String, dynamic> toJson() => _$GeoJSONPointToJson(this);
}
