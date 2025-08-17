class TenderLocation {
  int? id;
  String state;
  String district;
  String address;

  TenderLocation({this.id, required this.state, required this.district, required this.address});

  factory TenderLocation.fromJson(Map<String, dynamic> json) => TenderLocation(
        id: json['id'],
        state: json['state'],
        district: json['district'],
        address: json['address'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'state': state,
        'district': district,
        'address': address,
      };
}
