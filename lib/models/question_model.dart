class QuestionModel {
  final String id; // hiveから取得するための?
  final String question;
  final String answer;
  final int timesCorrect;
  final int timesIncorrect;

  QuestionModel({
    required this.id,
    required this.question,
    required this.answer,
    required this.timesCorrect,
    required this.timesIncorrect,
  });

  // copyWith
  QuestionModel copyWith({
    String? id,
    String? question,
    String? answer,
    int? timesCorrect,
    int? timesIncorrect,
  }) {
    return QuestionModel(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      timesCorrect: timesCorrect ?? this.timesCorrect,
      timesIncorrect: timesIncorrect ?? this.timesIncorrect,
    );
  }

  // toJson
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'timesCorrect': timesCorrect,
      'timesIncorrect': timesIncorrect,
    };
  }

  // fromJson
  factory QuestionModel.fromJson(Map<dynamic, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
      timesCorrect: json['timesCorrect'] as int,
      timesIncorrect: json['timesIncorrect'] as int,
    );
  }
}
