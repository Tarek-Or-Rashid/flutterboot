class WorkOrder {
  final int id;
  final int bidId;
  final int tenderId;
  final String bidderName;
  final String contactNumber;
  final String email;
  final DateTime workOrderDate;

  WorkOrder({
    required this.id,
    required this.bidId,
    required this.tenderId,
    required this.bidderName,
    required this.contactNumber,
    required this.email,
    required this.workOrderDate,
  });

  factory WorkOrder.fromJson(Map<String, dynamic> json) {
    return WorkOrder(
      id: json['id'] ?? 0,
      bidId: json['bidId'] ?? 0,
      tenderId: json['tenderId'] ?? 0,
      bidderName: json['bidderName'] ?? '',
      contactNumber: json['contactNumber'] ?? '',
      email: json['email'] ?? '',
      workOrderDate: json['workOrderDate'] != null
          ? DateTime.parse(json['workOrderDate'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bidId': bidId,
      'tenderId': tenderId,
      'bidderName': bidderName,
      'contactNumber': contactNumber,
      'email': email,
      'workOrderDate': workOrderDate.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'WorkOrder{id: $id, bidId: $bidId, tenderId: $tenderId, bidderName: $bidderName}';
  }
}
