class UpdateUserReq {
  final String firstName;
  final String lastName;
  final String? image;

  UpdateUserReq({
    required this.firstName,
    required this.lastName,
    this.image,
  });
}
