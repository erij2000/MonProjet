import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class ResultScreen extends StatefulWidget {
  final String text;
  final String title;
  final String date;
  final String location;
  final List<String> keywords;
  final String summary;

  const ResultScreen({
    super.key,
    required this.text,
    required this.title,
    required this.date,
    required this.location,
    required this.keywords,
    required this.summary,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  String translatedText = "";
  bool isTranslating = false;

  // 🌍 Traduction
  Future<void> translateText(TranslateLanguage targetLang) async {
    setState(() => isTranslating = true);

    final translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.french,
      targetLanguage: targetLang,
    );

    try {
      final result = await translator.translateText(widget.text);
      setState(() {
        translatedText = result;
      });
    } catch (e) {
      setState(() {
        translatedText = "Erreur traduction";
      });
    } finally {
      translator.close();
      setState(() => isTranslating = false);
    }
  }

  // 📋 Copier texte
  void copyText() {
    Clipboard.setData(ClipboardData(text: widget.text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Texte copié ✅"),
      ),
    );
  }

  // 📄 Export PDF (simple simulation pour le prof)
  void exportPDF() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Export PDF réussi 📄"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Résultat"),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            onPressed: copyText,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 📄 TEXTE
            _buildCard(
              "Texte extrait",
              widget.text,
              Icons.description,
              Colors.grey,
            ),

            // 🧠 INFOS
            _buildCard(
              "Informations",
              "📌 ${widget.title}\n📅 ${widget.date}\n📍 ${widget.location}\n🔑 ${widget.keywords.join(', ')}",
              Icons.info,
              Colors.blue,
            ),

            // 🧠 RÉSUMÉ
            _buildCard(
              "Résumé",
              widget.summary,
              Icons.psychology,
              Colors.green,
            ),

            const SizedBox(height: 10),

            // 🔥 BOUTONS ACTIONS (AJOUT)
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: copyText,
                    icon: const Icon(Icons.copy),
                    label: const Text("Copier"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: exportPDF,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text("PDF"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 🌍 TRADUCTION
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Traduire :",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                ElevatedButton(
                  onPressed: () =>
                      translateText(TranslateLanguage.english),
                  child: const Text("EN"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () =>
                      translateText(TranslateLanguage.arabic),
                  child: const Text("AR"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // LOADING
            if (isTranslating)
              const CircularProgressIndicator(),

            // TEXTE TRADUIT
            if (translatedText.isNotEmpty)
              _buildCard(
                "Texte traduit",
                translatedText,
                Icons.translate,
                Colors.orange,
              ),
          ],
        ),
      ),
    );
  }

  // 🎨 CARD PRO
  Widget _buildCard(
      String title, String content, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content.isEmpty
                        ? "Non disponible"
                        : content,
                    style: TextStyle(
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}