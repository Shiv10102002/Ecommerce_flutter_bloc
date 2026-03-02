class AddressEntity {
  final String id;
  final String label;
  final String fullAddress;
  final double lat;
  final double lng;

  const AddressEntity({
    required this.id,
    required this.label,
    required this.fullAddress,
    required this.lat,
    required this.lng,
  });
}
