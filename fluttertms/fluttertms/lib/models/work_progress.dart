class WorkProgress {
  final int? id;
  final int tenderId;
  final String description;
  final int progressPercentage;
  final String? status;
  final String updatedDate;
  final int? bidId;
  final int? payableAmount;
  final String? updatedBy;

  WorkProgress({
    this.id,
    required this.tenderId,
    required this.description,
    required this.progressPercentage,
    this.status,
    required this.updatedDate,
    this.bidId,
    this.payableAmount,
    this.updatedBy,
  });

  factory WorkProgress.fromJson(Map<String, dynamic> json) {
    return WorkProgress(
      id: json['id'],
      tenderId: json['tenderId'],
      description: json['description'] ?? '',
      progressPercentage: json['progressPercentage'] ?? 0,
      status: json['status'],
      updatedDate: json['updatedDate'],
      bidId: json['bidId'],
      payableAmount: json['payableAmount'],
      updatedBy: json['updatedBy'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "tenderId": tenderId,
      "description": description,
      "progressPercentage": progressPercentage,
      "status": status,
      "updatedDate": updatedDate,
      "bidId": bidId,
      "payableAmount": payableAmount,
      "updatedBy": updatedBy,
    };
  }
}
