import '../services/ocr_service.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/document_verification_service.dart';
import '../screens/application_status_page.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;

  final OCRService _ocrService = OCRService();
  final DocumentVerificationService _verificationService =
      DocumentVerificationService();

  String documentType = "";
  String verificationStatus = "";

  Map<String, dynamic> extractedFields = {};

  bool isLoading = false;
  bool isVerified = false;

  // CAMERA
  Future<void> pickFromCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        documentType = "";
        verificationStatus = "";
        extractedFields = {};
        isVerified = false;
      });
    }
  }

  // GALLERY
  Future<void> pickFromGallery() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        documentType = "";
        verificationStatus = "";
        extractedFields = {};
        isVerified = false;
      });
    }
  }

  // VERIFY DOCUMENT
  Future<void> verifyDocument() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please upload a document first")),
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
        documentType = "";
        verificationStatus = "Running OCR...";
        extractedFields = {};
      });

      /// OCR
      String extractedText = await _ocrService.extractText(_selectedImage!);

      setState(() {
        verificationStatus = "Sending to AI verification...";
      });

      /// VERIFY USING AI
      final result = await _verificationService.verifyDocument(extractedText);

      bool verified = result["verified"] == true;

      setState(() {
        documentType = result["document_type"] ?? "Unknown";

        verificationStatus = verified ? "Verified" : "Rejected";

        isVerified = verified;

        if (verified && result["extracted_fields"] != null) {
          extractedFields = Map<String, dynamic>.from(
            result["extracted_fields"],
          );
        } else {
          extractedFields = {};
        }
      });
    } catch (e) {
      setState(() {
        documentType = "Error";
        verificationStatus = "Verification Failed";
        extractedFields = {};
        isVerified = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  // BUILD EXTRACTED FIELDS
  Widget buildExtractedFields() {
    if (extractedFields.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: extractedFields.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            "${entry.key.replaceAll("_", " ")} : ${entry.value}",
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        );
      }).toList(),
    );
  }

  // NAVIGATE TO APPLICATION STATUS
  void goToApplicationStatus() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ApplicationStatusPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Document")),

      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Container(
              padding: const EdgeInsets.all(24),

              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  const Text(
                    "Upload Your Document",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// CAMERA
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: pickFromCamera,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text("Capture from Camera"),
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// GALLERY
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: pickFromGallery,
                      icon: const Icon(Icons.photo),
                      label: const Text("Select from Gallery"),
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// IMAGE PREVIEW
                  if (_selectedImage != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    const Text(
                      "No document selected",
                      style: TextStyle(color: Colors.white70),
                    ),

                  const SizedBox(height: 25),

                  /// VERIFY BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : verifyDocument,
                      child: const Text("Verify Document"),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// LOADING
                  if (isLoading) const CircularProgressIndicator(),

                  const SizedBox(height: 10),

                  /// RESULT
                  if (documentType.isNotEmpty)
                    Column(
                      children: [
                        Text(
                          "Document: $documentType",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "Status: $verificationStatus",
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 20),

                  /// EXTRACTED FIELDS
                  buildExtractedFields(),

                  const SizedBox(height: 30),

                  /// CONTINUE BUTTON
                  if (isVerified)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: goToApplicationStatus,
                        child: const Text("Continue to Application Status"),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
