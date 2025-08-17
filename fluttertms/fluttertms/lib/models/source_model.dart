class Source {
  int? id;
  String source;

  Source({this.id, required this.source});

  factory Source.fromJson(Map<String, dynamic> json) {
    return Source(
      id: json['id'],
      source: json['source'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'source': source,
    };
  }
}
