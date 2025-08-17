import 'tender.dart';

class TenderDocument {
  int? id;
  String fileName;
  String fileType;
  String? data;
  Tender? tender;

  TenderDocument({
    this.id,
    required this.fileName,
    required this.fileType,
    this.data,
    this.tender,
  });

  factory TenderDocument.fromJson(Map<String, dynamic> json) {
    return TenderDocument(
      id: json['id'],
      fileName: json['fileName'],
      fileType: json['fileType'],
      data: json['data'],
    );
  }
}
