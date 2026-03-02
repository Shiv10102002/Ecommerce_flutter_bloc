import 'package:ecommerce/domain/address/entity/address.dart';

class AddressModel {
  final String id;
  final String label;
  final String fullAddress;
  final double lat;
  final double lng;

  const AddressModel({
    required this.id,
    required this.label,
    required this.fullAddress,
    required this.lat,
    required this.lng,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] as String? ?? '',
      label: map['label'] as String? ?? '',
      fullAddress: map['fullAddress'] as String? ?? '',
      lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (map['lng'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'label': label,
      'fullAddress': fullAddress,
      'lat': lat,
      'lng': lng,
    };
  }

  AddressEntity toEntity() => AddressEntity(
        id: id,
        label: label,
        fullAddress: fullAddress,
        lat: lat,
        lng: lng,
      );

  factory AddressModel.fromEntity(AddressEntity entity) => AddressModel(
        id: entity.id,
        label: entity.label,
        fullAddress: entity.fullAddress,
        lat: entity.lat,
        lng: entity.lng,
      );
}
