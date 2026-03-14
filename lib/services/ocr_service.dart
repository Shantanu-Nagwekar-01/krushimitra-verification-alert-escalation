import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRService {
  Future<String> extractText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    
    final textRecognizer = TextRecognizer(
      script: TextRecognitionScript.devanagiri,
    );

    final RecognizedText recognizedText = await textRecognizer.processImage(
      inputImage,
    );

    String extractedText = recognizedText.text;

    textRecognizer.close();

    return extractedText;
  }
}
