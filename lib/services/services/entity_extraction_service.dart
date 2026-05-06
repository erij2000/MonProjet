import 'package:google_mlkit_entity_extraction/google_mlkit_entity_extraction.dart';

class EntityExtractionService {
  static Future<Map<String, dynamic>> extract(String text) async {
    final extractor =
    EntityExtractor(language: EntityExtractorLanguage.french);

    String date = "";
    String location = "";
    List<String> keywords = [];

    try {
      final annotations = await extractor.annotateText(text);

      for (final annotation in annotations) {
        for (final entity in annotation.entities) {
          if (entity.type == EntityType.dateTime) {
            date = annotation.text;
          } else if (entity.type == EntityType.address) {
            location = annotation.text;
          } else {
            keywords.add(annotation.text);
          }
        }
      }

      // titre = première ligne
      String title = text.split('\n').isNotEmpty
          ? text.split('\n').first
          : "";

      return {
        "title": title,
        "date": date,
        "location": location,
        "keywords": keywords,
      };
    } finally {
      extractor.close();
    }
  }
}