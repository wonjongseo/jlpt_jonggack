import 'package:flutter_test/flutter_test.dart';
import 'package:jlpt_jonggack/features/kangi_test/kangi_answer_grader.dart';

void main() {
  test('ignores whitespace', () {
    expect(
      KangiAnswerGrader.grade('일천천', '일천 천').status,
      KangiAnswerStatus.correct,
    );
  });

  test('supports comma and Japanese comma separators', () {
    expect(
      KangiAnswerGrader.grade('もく、ぼく', 'もく,ぼく').status,
      KangiAnswerStatus.correct,
    );
  });

  test('treats full-width slash like a regular slash', () {
    expect(
      KangiAnswerGrader.grade('탐구할 ／ 공격할 토', '탐구할 / 공격할 토').status,
      KangiAnswerStatus.correct,
    );
  });

  test('supports answers entered without separators', () {
    expect(
      KangiAnswerGrader.grade('どくとくとう', 'どく、とく、とう').status,
      KangiAnswerStatus.correct,
    );
  });

  test('returns partial when one answer remains', () {
    final result = KangiAnswerGrader.grade('あし、たりる', 'あし、たりる、たす');
    expect(result.status, KangiAnswerStatus.partial);
    expect(result.missingCount, 1);
  });

  test('returns partial for joined subset', () {
    expect(
      KangiAnswerGrader.grade('どくとく', 'どく、とく、とう').status,
      KangiAnswerStatus.partial,
    );
  });

  test('returns incorrect for an unrelated answer', () {
    expect(
      KangiAnswerGrader.grade('ㅁㅁ', '북녘 북 / 패할 패').status,
      KangiAnswerStatus.incorrect,
    );
  });
}
