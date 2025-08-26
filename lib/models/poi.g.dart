// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'poi.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

POI _$POIFromJson(Map<String, dynamic> json) => POI(
      id: json['id'] as String?,
      projectId: json['projectId'] as String,
      name: json['name'] as String,
      properties: json['properties'] as Map<String, dynamic>?,
      geometry: GeoJSONPoint.fromJson(json['geometry'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$POIToJson(POI instance) => <String, dynamic>{
      'id': instance.id,
      'projectId': instance.projectId,
      'name': instance.name,
      'properties': instance.properties,
      'geometry': instance.geometry,
    };

GeoJSONPoint _$GeoJSONPointFromJson(Map<String, dynamic> json) => GeoJSONPoint(
      type: json['type'] as String? ?? 'Point',
      coordinates: (json['coordinates'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
    );

Map<String, dynamic> _$GeoJSONPointToJson(GeoJSONPoint instance) =>
    <String, dynamic>{
      'type': instance.type,
      'coordinates': instance.coordinates,
    };
