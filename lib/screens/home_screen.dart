import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';


import 'result_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';

import '../models/note_model.dart';
import '../services/services/storage_service.dart';


import '../services/services/text_recognition_service.dart';
import '../services/services/entity_extraction_service.dart';
import '../widgets/note_card.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _image;

  String _extractedText = "Aucun texte extrait pour le moment.";
  String _title = "";
  String _date = "";
  String _location = "";
  List<String> _keywords = [];
  String _summary = "";

  final ImagePicker _picker = ImagePicker();

  // 🧠 Résumé
  String _generateSummary(String text) {
    if (text.isEmpty) return "Aucun résumé disponible.";

    List<String> sentences = text.split('.');
    int max = sentences.length > 3 ? 3 : sentences.length;

    return sentences.take(max).join('.').trim() + '.';
  }

  // 📷 SCAN
  Future<void> _scanText(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile == null) return;

    setState(() {
      _image = File(pickedFile.path);
      _extractedText = "Analyse en cours...";
      _title = "";
      _date = "";
      _location = "";
      _keywords = [];
      _summary = "";
    });

    try {
      // 🧠 OCR via service
      String text =
      await TextRecognitionService.processImage(pickedFile.path);

      String summary = _generateSummary(text);

      setState(() {
        _extractedText =
        text.isNotEmpty ? text : "Aucun texte détecté.";
        _summary = summary;
      });

      // 🧠 Entity via service
      final data = await EntityExtractionService.extract(text);

      setState(() {
        _title = data["title"];
        _date = data["date"];
        _location = data["location"];
        _keywords = List<String>.from(data["keywords"]);
      });

      // 💾 SAVE
      final note = NoteModel(
        title: _title,
        date: _date,
        location: _location,
        keywords: _keywords,
        text: text,
        summary: _summary,
      );

      await StorageService.saveNote(note);

      // 🚀 NAVIGATION
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            text: text,
            title: _title,
            date: _date,
            location: _location,
            keywords: _keywords,
            summary: _summary,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _extractedText = "Erreur : $e";
      });
    }
  }

  // 📂 PICKER
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Caméra'),
              onTap: () {
                Navigator.pop(context);
                _scanText(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galerie'),
              onTap: () {
                Navigator.pop(context);
                _scanText(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Notes AI"),
        centerTitle: true,
        elevation: 0,
        actions: [
          Switch(
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // IMAGE
            if (_image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  _image!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 15),

            // SCAN
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding:
                const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _showPicker,
              icon: const Icon(Icons.camera_alt),
              label: const Text("Scanner un cours"),
            ),

            const SizedBox(height: 10),

            // HISTORY
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HistoryScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.history),
              label: const Text("Historique"),
            ),

            const SizedBox(height: 10),

            // SETTINGS
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(
                      isDarkMode: widget.isDarkMode,
                      onThemeChanged: widget.onThemeChanged,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.settings),
              label: const Text("Paramètres"),
            ),

            const SizedBox(height: 20),

            // CARDS (via widget)
            NoteCard(
              title: "Texte extrait",
              content: _extractedText,
              icon: Icons.description,
              color: Colors.grey,
            ),

            NoteCard(
              title: "Informations",
              content:
              "📌 $_title\n📅 $_date\n📍 $_location\n🔑 ${_keywords.join(', ')}",
              icon: Icons.info,
              color: Colors.blue,
            ),

            NoteCard(
              title: "Résumé",
              content: _summary,
              icon: Icons.psychology,
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}