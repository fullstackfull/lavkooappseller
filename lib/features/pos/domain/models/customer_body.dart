class CustomerBody {
  String? fName;
  String? lName;
  String? phone;
  String? email;
  String? country;
  String? city;
  String? zipCode;
  String? address;

  /// What the shop keeps of the place beside these names, where it serves its places.
  Map<String, Object>? place;
  CustomerBody(
      {this.fName,
      this.lName,
      this.phone,
      this.email,
      this.country,
      this.city,
      this.zipCode,
      this.address,
      this.place});
}
