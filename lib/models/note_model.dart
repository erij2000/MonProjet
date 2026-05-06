class NoteModel {
  final String title;
  final String date;
  final String location;
  final List<String> keywords;
  final String text;
  final String summary; // ✅ AJOUT

  NoteModel({
    required this.title,
    required this.date,
    required this.location,
    required this.keywords,
    required this.text,
    required this.summary, // ✅ AJOUT
  });

  // 🔄 Convertir en JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'date': date,
      'location': location,
      'keywords': keywords,
      'text': text,
      'summary': summary, // ✅ AJOUT
    };
  }

  // 🔄 Convertir depuis JSON
  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      title: json['title'],
      date: json['date'],
      location: json['location'],
      keywords: List<String>.from(json['keywords']),
      text: json['text'],
      summary: json['summary'] ?? "", // ✅ AJOUT (sécurité)
    );
  }
}