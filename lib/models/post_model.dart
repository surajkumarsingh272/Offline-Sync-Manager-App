class PostModel {
  final int id;
  final String title;
  final String body;
  final String lastUpdated;

  PostModel({
    required this.id,
    required this.title,
    required this.body,
    required this.lastUpdated,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      lastUpdated: DateTime.now().toIso8601String(),
    );
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'],
      title: map['title'],
      body: map['body'],
      lastUpdated: map['lastUpdated'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'lastUpdated': lastUpdated,
    };
  }
}
