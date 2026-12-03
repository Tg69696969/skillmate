import 'package:flutter_test/flutter_test.dart';
import 'package:skillmate/features/mbti/questionnaire.dart';

void main() {
  test('32 balanced questions, eight per axis', () {
    expect(personalityQuestions.length, 32);
    for (var axis = 0; axis < 4; axis++) {
      expect(
          personalityQuestions
              .where((q) => q.axis == axis && q.firstPole)
              .length,
          4);
      expect(
          personalityQuestions
              .where((q) => q.axis == axis && !q.firstPole)
              .length,
          4);
    }
  });
  test('all 16 types can be produced', () {
    expect(personalityTypes.map((t) => t.code).toSet().length, 16);
    for (final t in personalityTypes) {
      final r = scorePersonality(personalityQuestions
          .map((q) =>
              (t.code[q.axis] == axisPairs[q.axis][0]) == q.firstPole ? 4 : 0)
          .toList());
      expect(r.suggested, t.code);
      expect(r.scores.every((s) => s.abs() == 16), isTrue);
    }
  });
  test('neutral and agreement bias do not force a type', () {
    for (final value in [0, 2, 4]) {
      final r = scorePersonality(List<int?>.filled(32, value));
      expect(r.suggested, '????');
      expect(r.firstShare(0), 50);
    }
  });
  test('incomplete and out-of-range responses are rejected', () {
    expect(() => scorePersonality(List<int?>.filled(32, null)),
        throwsArgumentError);
    expect(
        () => scorePersonality(List<int?>.filled(32, 5)), throwsArgumentError);
    expect(() => scorePersonality([1]), throwsArgumentError);
  });
}
