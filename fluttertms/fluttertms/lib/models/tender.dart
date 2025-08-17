import 'package:tender_management/models/category_model.dart';
import 'package:tender_management/models/location_model.dart';
import 'package:tender_management/models/source_model.dart';
import 'package:tender_management/models/tender_document.dart';
import 'package:tender_management/models/user_model.dart';



class Tender {
  int? id;
  String title;
  double totalAmount;
  String? description;
  String deadline;
  double? budget;
  String? status;
  String? createdAt;
  String? updatedAt;
  Category? category;
  TenderLocation? location;
  Source? source;
  UserModel? createdBy;
  List<TenderDocument>? documents;

  Tender({
    this.id,
    required this.title,
    required this.totalAmount,
    required this.deadline,
    this.description,
    this.budget,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.location,
    this.source,
    this.createdBy,
    this.documents,
  });

  factory Tender.fromJson(Map<String, dynamic> json) {
    return Tender(
      id: json['id'],
      title: json['title'],
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      description: json['description'],
      deadline: json['deadline'],
      budget: json['budget']?.toDouble(),
      status: json['status'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      location: json['location'] != null ? TenderLocation.fromJson(json['location']) : null,
      source: json['source'] != null ? Source.fromJson(json['source']) : null,
      createdBy: json['createdBy'] != null ? UserModel.fromJson(json['createdBy']) : null,
      documents: (json['documents'] as List?)
          ?.map((doc) => TenderDocument.fromJson(doc))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'totalAmount': totalAmount,
      'description': description,
      'deadline': deadline,
      'budget': budget,
      'status': status,
      'category': category?.toJson(),
      'location': location?.toJson(),
      'source': source?.toJson(),
    };
  }
}
