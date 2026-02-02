import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:train/models/question_model.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();
  final TextEditingController _csvController = TextEditingController();

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    _csvController.dispose();
    super.dispose();
  }

  void _saveQuestion() async {
    final questionText = _questionController.text;
    final answerText = _answerController.text;

    if (questionText.isEmpty || answerText.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (!Hive.isBoxOpen('questionBox')) {
      await Hive.openBox('questionBox');
    }
    final box = Hive.box('questionBox');

    final newQuestion = QuestionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      question: questionText,
      answer: answerText,
      timesCorrect: 0,
      timesIncorrect: 0,
    );

    box.put(newQuestion.id, newQuestion.toJson());

    _questionController.clear();
    _answerController.clear();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Question Saved!')));
    }
  }

  void _importCsv() async {
    final csvText = _csvController.text.trim();
    if (csvText.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter CSV data')));
      return;
    }

    final lines = csvText.split(RegExp(r'\r?\n'));
    if (lines.isEmpty) return;

    // Header parsing
    final headerLine = lines.first;
    final headers = headerLine
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .toList();

    int qIndex = headers.indexOf('question');
    int aIndex = headers.indexOf('answer');

    // Fallback if not found exact names but we only have 2 columns?
    // User requested "find question and answer fields", implying strict search or smart search.
    // If not found, maybe just prompt error.
    if (qIndex == -1 || aIndex == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('CSV must have "question" and "answer" headers'),
        ),
      );
      return;
    }

    if (!Hive.isBoxOpen('questionBox')) {
      await Hive.openBox('questionBox');
    }
    final box = Hive.box('questionBox');

    int count = 0;
    // Process remaining lines
    for (int i = 1; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) continue;

      // Simple split - creates limitation on commas in values
      final values = line.split(',');
      if (values.length <= qIndex || values.length <= aIndex) continue;

      final q = values[qIndex].trim();
      final a = values[aIndex].trim();

      if (q.isNotEmpty && a.isNotEmpty) {
        final newQuestion = QuestionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
          question: q,
          answer: a,
          timesCorrect: 0,
          timesIncorrect: 0,
        );
        box.put(newQuestion.id, newQuestion.toJson());
        count++;
      }
    }

    _csvController.clear();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$count questions imported!')));
    }
  }

  void _deleteQuestion(String key) {
    final box = Hive.box('questionBox');
    box.delete(key);
  }

  void _editQuestion(String key, QuestionModel question) {
    final qCtrl = TextEditingController(text: question.question);
    final aCtrl = TextEditingController(text: question.answer);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Question'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qCtrl,
              decoration: const InputDecoration(labelText: 'Question'),
            ),
            TextField(
              controller: aCtrl,
              decoration: const InputDecoration(labelText: 'Answer'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newQ = qCtrl.text;
              final newA = aCtrl.text;
              if (newQ.isNotEmpty && newA.isNotEmpty) {
                final box = Hive.box('questionBox');
                final updated = question.copyWith(question: newQ, answer: newA);
                box.put(key, updated.toJson());
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 48), // Top padding
                const Text(
                  'Add New Question',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _questionController,
                        decoration: InputDecoration(
                          labelText: 'Question',
                          filled: true,
                          fillColor: const Color(0xFFF9F9F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _answerController,
                        decoration: InputDecoration(
                          labelText: 'Answer',
                          filled: true,
                          fillColor: const Color(0xFFF9F9F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saveQuestion,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8D6E63),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Save Question',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 48),
                const Text(
                  'Import CSV',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _csvController,
                        maxLines: 5,
                        decoration: InputDecoration(
                          labelText: 'CSV Data (header: question,answer)',
                          alignLabelWithHint: true,
                          filled: true,
                          fillColor: const Color(0xFFF9F9F9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _importCsv,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8D6E63),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'Import CSV',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 48),
                const Text(
                  'Manage Questions',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder(
                  valueListenable: Hive.box('questionBox').listenable(),
                  builder: (context, Box box, _) {
                    if (box.isEmpty) {
                      return const Center(child: Text('No questions yet'));
                    }
                    // Keys might not be integers depending on how we put them.
                    // We used String id as key in _saveQuestion.
                    final keys = box.keys.toList();

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: keys.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final key = keys[index];
                        final rawJson = box.get(key);
                        // Safe casting
                        final question = QuestionModel.fromJson(
                          Map<String, dynamic>.from(rawJson),
                        );

                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            title: Text(
                              question.question,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(question.answer),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () =>
                                      _editQuestion(key.toString(), question),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () =>
                                      _deleteQuestion(key.toString()),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 60), // Bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }
}
