class Bid {
  final int id;
  final int tenderId;
  final String bidderName;
  final String? email;
  final String? contactNumber;
  final double amount;
  final String status;

  Bid({
    required this.id,
    required this.tenderId,
    required this.bidderName,
    this.email,
    this.contactNumber,
    required this.amount,
    required this.status,
  });

  factory Bid.fromJson(Map<String, dynamic> json) {
    return Bid(
      id: json['id'],
      tenderId: json['tenderId'],
      bidderName: json['bidderName'],
      email: json['email'],
      contactNumber: json['contactNumber'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
    );
  }
}
