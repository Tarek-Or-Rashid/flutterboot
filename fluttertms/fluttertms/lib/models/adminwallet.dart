class AdminWallet {
  int? id;
  double balance;

  AdminWallet({this.id, required this.balance});

  factory AdminWallet.fromJson(Map<String, dynamic> json) {
    return AdminWallet(
      id: json['id'],
      balance: (json['balance'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'balance': balance,
    };
  }
}
