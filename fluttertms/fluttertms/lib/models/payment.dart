class Payment {
  int? id;
  int tenderId;
  int bidId;
  String bidderName;
  double amount;
  String paymentMethod; // 'bank', 'card', 'mobile'
  String? mobilePaymentMethod; // 'bkash', 'nogod', 'upay'
  String? accountNumber;
  String? cardNumber;
  String? expiryDate;
  String? cvv;
  String? mobileNumber;
  String? paymentDate;

  Payment({
    this.id,
    required this.tenderId,
    required this.bidId,
    required this.bidderName,
    required this.amount,
    required this.paymentMethod,
    this.mobilePaymentMethod,
    this.accountNumber,
    this.cardNumber,
    this.expiryDate,
    this.cvv,
    this.mobileNumber,
    this.paymentDate,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      tenderId: json['tenderId'],
      bidId: json['bidId'],
      bidderName: json['bidderName'],
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'],
      mobilePaymentMethod: json['mobilePaymentMethod'],
      accountNumber: json['accountNumber'],
      cardNumber: json['cardNumber'],
      expiryDate: json['expiryDate'],
      cvv: json['cvv'],
      mobileNumber: json['mobileNumber'],
      paymentDate: json['paymentDate'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "tenderId": tenderId,
      "bidId": bidId,
      "bidderName": bidderName,
      "amount": amount,
      "paymentMethod": paymentMethod,
      "mobilePaymentMethod": mobilePaymentMethod,
      "accountNumber": accountNumber,
      "cardNumber": cardNumber,
      "expiryDate": expiryDate,
      "cvv": cvv,
      "mobileNumber": mobileNumber,
      "paymentDate": paymentDate,
    };
  }
}
