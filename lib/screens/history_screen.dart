import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/services/storage_service.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<NoteModel> notes = [];

  @override
  void initState() {
    super.initState();
    loadNotes();
  }

  // 📥 Charger les notes
  Future<void> loadNotes() async {
    final data = await StorageService.getNotes();
    setState(() {
      notes = data.reversed.toList(); // plus récent en premier
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Historique"),
      ),
      body: notes.isEmpty
          ? const Center(child: Text("Aucun scan pour le moment"))
          : ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final note = notes[index];

          return Card(
            margin: const EdgeInsets.all(10),
            elevation: 3,
            child: ListTile(
              // 📌 TITRE
              title: Text(
                note.title.isEmpty ? "Sans titre" : note.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              // 🧠 DATE + RÉSUMÉ
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.date.isEmpty
                        ? "Date inconnue"
                        : note.date,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    note.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),

              trailing: const Icon(Icons.arrow_forward),

              // 🔥 CLICK → RESULT SCREEN
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ResultScreen(
                      text: note.text,
                      title: note.title,
                      date: note.date,
                      location: note.location,
                      keywords: note.keywords,
                      summary: note.summary, // ✅ IMPORTANT
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}