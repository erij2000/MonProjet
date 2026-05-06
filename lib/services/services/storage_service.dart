import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/note_model.dart';

class StorageService {
  static const String key = "notes";

  // Sauvegarder une note
  static Future<void> saveNote(NoteModel note) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> notes = prefs.getStringList(key) ?? [];

    notes.add(jsonEncode(note.toJson()));

    await prefs.setStringList(key, notes);
  }

  // Récupérer toutes les notes
  static Future<List<NoteModel>> getNotes() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> notes = prefs.getStringList(key) ?? [];

    return notes
        .map((e) => NoteModel.fromJson(jsonDecode(e)))
        .toList();
  }
}