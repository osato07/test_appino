import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:train/models/question_model.dart';

class QuestionPage extends StatefulWidget {
  const QuestionPage({super.key});

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> {
  List<QuestionModel> cards = [];
  int _streak = 0;
  final CardSwiperController _swiperController = CardSwiperController();

  // initStateでhiveのデータを読み込み、List<QuestionModel>にプロット
  @override
  void initState() {
    super.initState();
    initialize();
  }

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  void initialize() async {
    if (!Hive.isBoxOpen('questionBox')) {
      await Hive.openBox('questionBox');
    }
    final box = Hive.box('questionBox');

    // Seed data if empty
    if (box.isEmpty) {
      final dummyData = [
        QuestionModel(
          id: '1',
          question: 'Apple',
          answer: 'ringo',
          timesCorrect: 0,
          timesIncorrect: 0,
        ),
        QuestionModel(
          id: '2',
          question: 'Dog',
          answer: 'inu',
          timesCorrect: 0,
          timesIncorrect: 0,
        ),
        QuestionModel(
          id: '3',
          question: 'Cat',
          answer: 'neko',
          timesCorrect: 0,
          timesIncorrect: 0,
        ),
      ];
      for (var item in dummyData) {
        box.put(item.id, item.toJson());
      }
    }

    // fromJsonする
    final cards = box.values
        .map((e) => QuestionModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    setState(() {
      this.cards = cards;
    });
  }

  void _checkAnswer(String input, QuestionModel question, int index) {
    // 単語ごとに切って比較
    final inputWords = input.trim().toLowerCase().split(RegExp(r'\s+'));
    final answerWords = question.answer.trim().toLowerCase().split(
      RegExp(r'\s+'),
    );

    bool isCorrect = true;
    if (inputWords.length != answerWords.length) {
      isCorrect = false;
    } else {
      for (int i = 0; i < inputWords.length; i++) {
        if (inputWords[i] != answerWords[i]) {
          isCorrect = false;
          break;
        }
      }
    }

    final updatedQuestion = isCorrect
        ? question.copyWith(timesCorrect: question.timesCorrect + 1)
        : question.copyWith(timesIncorrect: question.timesIncorrect + 1);

    // Update Hive
    // Assuming 'id' is used as key or we need to find the key.
    // If not using id as key, simplistic update might be tricky without key.
    // Assuming we can update by iterating or directly putting if we knew the key.
    // For now, let's try to put using the 'id' if possible, or just update the index if logical.
    // However, box.values doesn't give keys.
    // Let's assume we maintain order or simply put back using id.
    final box = Hive.box('questionBox');
    box.put(question.id, updatedQuestion.toJson());

    setState(() {
      cards[index] = updatedQuestion;
      if (isCorrect) {
        _streak++;
      } else {
        _streak = 0;
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isCorrect ? 'Correct!' : 'Incorrect: ${question.answer}'),
        backgroundColor: isCorrect ? Colors.green : Colors.red,
        duration: const Duration(seconds: 1),
      ),
    );

    // Swipe card
    _swiperController.swipe(CardSwiperDirection.right);
  }

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Streak Indicator
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    color: Color(0xFF8D6E63),
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$_streak',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            // Swiper
            SizedBox(
              height: height * 0.6,
              width: width * 0.8,
              child: CardSwiper(
                controller: _swiperController,
                cardsCount: cards.length,
                isLoop: true,
                cardBuilder:
                    (context, index, percentThresholdX, percentThresholdY) {
                      final question = cards[index];
                      final ctrl = TextEditingController();
                      return Container(
                        width:
                            width *
                            0.8, // Slightly wider for better mobile/web feel
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 24,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                question.question,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                  letterSpacing: 0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 48),
                              TextField(
                                controller: ctrl,
                                style: const TextStyle(fontSize: 18),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: const Color(0xFFF9F9F9),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  hintText: 'Type your answer...',
                                  hintStyle: TextStyle(color: Colors.grey[400]),
                                ),
                                onSubmitted: (_) =>
                                    _checkAnswer(ctrl.text, question, index),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () =>
                                      _checkAnswer(ctrl.text, question, index),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(
                                      0xFF8D6E63,
                                    ), // Brown
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Submit',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
