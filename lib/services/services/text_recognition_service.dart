import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class TextRecognitionService {
  static Future<String> processImage(String path) async {
    final inputImage = InputImage.fromFilePath(path);
    final textRecognizer =
    TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final RecognizedText recognizedText =
      await textRecognizer.processImage(inputImage);
      return recognizedText.text;
    } finally {
      textRecognizer.close();
    }
  }
}