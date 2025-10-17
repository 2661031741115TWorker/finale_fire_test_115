class QuizModel {
  final String id;
  final String title;
  final String description;

  QuizModel({required this.id, required this.title, required this.description});

   factory QuizModel.fromMap(Map<String, dynamic> data, String documentId) {
    return QuizModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
    };
  }
}