// ignore_for_file: deprecated_member_use

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jlpt_jonggack/common/admob/interstitial_manager.dart';
import 'package:jlpt_jonggack/config/theme.dart';
import 'package:jlpt_jonggack/core/app_string.dart';
import 'package:jlpt_jonggack/features/jlpt_test/screens/jlpt_test_screen.dart';
import 'package:jlpt_jonggack/features/setting/screen/setting_screen.dart';
import 'package:jlpt_jonggack/features/setting/controller/setting_controller.dart';
import 'package:jlpt_jonggack/features/score/screens/kangi_score_screen.dart';
import 'package:jlpt_jonggack/features/jlpt_and_kangi/kangi/controller/kangi_step_controller.dart';
import 'package:jlpt_jonggack/features/score/screens/veryGoodScreen.dart';
import 'package:jlpt_jonggack/model/kangi.dart';
import 'package:jlpt_jonggack/model/Question.dart';
import 'package:jlpt_jonggack/model/my_word.dart';
import 'package:jlpt_jonggack/model/word.dart';

import '../../../user/controller/user_controller.dart';
import '../kangi_test_screen.dart';

class KangiTestController extends GetxController {
  late final Animation<double> animation;
  late PageController pageController;
  List<Map<int, List<Word>>> map = List.empty(growable: true);

  UserController userController = Get.find<UserController>();

  late KangiStepController kangiController;

  // 틀릴 경우
  bool isWrong = false;
  bool isRandom = false;
  void init(dynamic arguments) {
    _resetQuizState();
    // 모든 문제로 테스트 준비해기
    if (arguments != null && arguments[KANGI_TEST] != null) {
      isRandom = arguments[IS_RANDOM] ?? false;

      startKangiQuiz(arguments[KANGI_TEST]);
    }
    // 과거에 틀린 문제로만 테스트 준비하기
    else {
      isTestAgain = true;
      startKangiQuizHistory(arguments[CONTINUTE_KANGI_TEST]);
    }
    initTestAnswer();
  }

  void _resetQuizState() {
    questions = [];
    wrongQuestions = [];
    map = List.empty(growable: true);
    questionNumber.value = 1;
    numOfCorrectAns = 0;
    isTestAgain = false;
    isRandom = false;
    isWrong = false;
    isDisTouchable = false;
    isAnswered1 = false;
    isAnswered2 = false;
    isAnswered3 = false;
    currentStage = 1;
    isTransitioning = false;
    currentQuestionIsCorrect = true;
    lastAnswerCorrect = false;
    subjectiveCorrect1 = false;
    subjectiveCorrect2 = false;
    subjectiveCorrect3 = false;
    subjectivePartial1 = false;
    subjectivePartial2 = false;
    subjectivePartial3 = false;
    subjectiveFeedback = '';
    correctAns = '';
    correctAns2 = '';
    correctAns3 = '';
    isPressedNext = false;
    kangiTec.clear();
    undocTec.clear();
    hundocTec.clear();
  }

  bool isTestAgain = false;
  Random random = Random();
  List<int> randumIndexs = [];
  List<int> randumIndexs2 = [];

  void initTestAnswer() {
    randumIndexs = [];
    randumIndexs2 = [];

    for (int i = 0; randumIndexs.length < 4; i++) {
      int temp = random.nextInt(4);

      if (randumIndexs.contains(temp)) continue;

      randumIndexs.add(temp);
    }

    for (int i = 0; randumIndexs2.length < 4; i++) {
      int temp = random.nextInt(4);

      if (randumIndexs2.contains(temp)) continue;

      randumIndexs2.add(temp);
    }
  }

  List<Question> questions = [];
  List<Question> wrongQuestions = [];

  int step = 0;
  bool isAnswered1 = false;
  bool isAnswered2 = false;
  bool isAnswered3 = false;
  int currentStage = 1;
  bool isTransitioning = false;
  bool currentQuestionIsCorrect = true;
  bool lastAnswerCorrect = false;
  bool subjectiveCorrect1 = false;
  bool subjectiveCorrect2 = false;
  bool subjectiveCorrect3 = false;
  bool subjectivePartial2 = false;
  bool subjectivePartial3 = false;
  bool subjectivePartial1 = false;
  String subjectiveFeedback = '';

  // 정답 인덱스 -> 인덱스 말고 문자열이 같은지 비교할 거임
  String correctAns = '';
  String correctAns2 = '';
  String correctAns3 = '';
  // 선택된 문제 인덱스 -> 인덱스 말고 문자열이 같은지 비교할 거임.
  late String selectedAns;
  late String selectedAns2;
  late String selectedAns3;

  // 현재 인덱스
  RxInt questionNumber = 1.obs;

  // 맞춘 정답
  int numOfCorrectAns = 0;
  String text = AppString.skip.tr;
  Color color = SettingController.to.realBlackOrWhite;
  bool isDisTouchable = false;

  void manualSaveToMyVoca(int index) {
    kangiController.toggleSaveWord(
      MyWord.wordToMyWord(wrongQuestions[index].question),
    );
  }

  void startKangiQuiz(List<Kangi> kangis) {
    kangiController = Get.find<KangiStepController>();

    List<Word> words = [];

    for (int i = 0; i < kangis.length; i++) {
      words.add(kangis[i].kangiToWord());
    }
    if (!isRandom) {
      kangiController.getKangiStep().scores = 0;
    }
    map = Question.generateQustion(words);

    setQuestions();
  }

  void startKangiQuizHistory(List<Question> wrongQuestions) {
    kangiController = Get.find<KangiStepController>();
    // isKangi = true;
    questions = wrongQuestions;

    questions.shuffle();
    for (int i = 0; i < questions.length; i++) {
      questions[i].options.shuffle();
    }

    for (int i = 0; i < questions.length; i++) {
      questions[i].options.shuffle();
    }
    for (int i = 0; i < questions.length; i++) {
      for (int j = 0; j < questions[i].options.length; j++) {
        if (questions[i].question.word == questions[i].options[j].word) {
          questions[i].answer = j;
          break;
        }
      }
    }
    for (int i = 0; i < questions.length; i++) {
      print('Question ${i + 1}: ${questions[i].question.word}');
      print('Question ${i + 1}: ${questions[i].question.mean}');
      print('Question ${i + 1}: ${questions[i].question.yomikata}');
      print("===========================");
    }
  }

  @override
  void onInit() {
    animation = const AlwaysStoppedAnimation<double>(0);
    pageController = PageController();
    super.onInit();
    _focusCurrentSubjectiveField();
  }

  @override
  void onClose() {
    if (wrongQuestions.isEmpty) {}
    pageController.dispose();
    kangiFocusNode.dispose();
    undocFocusNode.dispose();
    hundocFocusNode.dispose();
    super.onClose();
  }

  void setQuestions() {
    for (var vocas in map) {
      for (var e in vocas.entries) {
        List<Word> optionsVoca = e.value;
        Word questionVoca = optionsVoca[e.key];

        Question question = Question(
          question: questionVoca,
          answer: e.key,
          options: optionsVoca,
        );

        questions.add(question);
      }
    }

    for (int i = 0; i < questions.length; i++) {
      print('Question ${i + 1}: ${questions[i].question.word}');
      print('Question ${i + 1}: ${questions[i].question.mean}');
      print('Question ${i + 1}: ${questions[i].question.yomikata}');
      print("===========================");
    }
  }

  bool isSubjective = SettingController.to.isSubjective;
  TextEditingController kangiTec = TextEditingController();
  TextEditingController undocTec = TextEditingController();
  TextEditingController hundocTec = TextEditingController();
  final kangiFocusNode = FocusNode();
  final undocFocusNode = FocusNode();
  final hundocFocusNode = FocusNode();

  bool isPressedNext = false;

  void toggleSubjective() {
    if (isTransitioning) return;
    SettingController.to.toggleSubjective();
    isSubjective = SettingController.to.isSubjective;
    currentStage = 1;
    isPressedNext = false;
    isAnswered1 = false;
    isAnswered2 = false;
    isAnswered3 = false;
    currentQuestionIsCorrect = true;
    subjectiveCorrect1 = false;
    subjectiveCorrect2 = false;
    subjectiveCorrect3 = false;
    subjectivePartial1 = false;
    subjectivePartial2 = false;
    subjectivePartial3 = false;
    subjectiveFeedback = '';
    subjectivePartial2 = false;
    subjectivePartial3 = false;
    subjectivePartial1 = false;
    subjectiveFeedback = '';
    kangiTec.clear();
    undocTec.clear();
    hundocTec.clear();
    formKey = GlobalKey<FormState>();
    update();
    _focusCurrentSubjectiveField();
  }

  var formKey = GlobalKey<FormState>();
  void onNextButton(Question question) {
    if (isTransitioning) {
      return;
    }

    final readings = question.question.yomikata.split('@');
    final answers = [question.question.mean, readings[0], readings[1]];
    final fields = [kangiTec, undocTec, hundocTec];
    final input = fields[currentStage - 1].text;

    if (input.trim().isEmpty) {
      var feedbackText = '';

      switch (currentStage) {
        case 1:
          feedbackText = '한자를 입력해주세요';
        case 2:
          feedbackText = '음독를 입력해주세요';
        case 3:
          feedbackText = '훈독를 입력해주세요';
      }
      subjectiveFeedback = feedbackText;
      update();
      _focusCurrentSubjectiveField();
      return;
    }
    final expected = _splitAnswers(answers[currentStage - 1]);
    final entered =
        currentStage == 1 ? [_removeWhitespace(input)] : _splitAnswers(input);
    final hasInvalidAnswer = entered.any((value) => !expected.contains(value));
    final missingAnswers =
        expected.where((value) => !entered.contains(value)).length;
    final isJoinedAnswer = _matchesJoinedAnswers(
      _removeWhitespace(input),
      expected,
    );
    final isJoinedPartial =
        !isJoinedAnswer &&
        _matchesJoinedSubset(_removeWhitespace(input), expected);
    final correct =
        (!hasInvalidAnswer && missingAnswers == 0) || isJoinedAnswer;

    if (!correct &&
        ((!hasInvalidAnswer && missingAnswers > 0) || isJoinedPartial) &&
        expected.length > 1) {
      if ((currentStage == 1 && subjectivePartial1) ||
          (currentStage == 2 && subjectivePartial2) ||
          (currentStage == 3 && subjectivePartial3)) {
        // 부분 정답 상태에서 다시 다음을 누르면 오답으로 확정한다.
      } else {
        if (currentStage == 1) subjectivePartial1 = true;
        if (currentStage == 2) subjectivePartial2 = true;
        if (currentStage == 3) subjectivePartial3 = true;
        subjectiveFeedback = AppString.moreAnswersRemain.tr;
        update();
        _focusCurrentSubjectiveField();
        return;
      }
    }
    subjectiveFeedback = '';
    if (correct) {
      if (currentStage == 1) subjectivePartial1 = false;
      if (currentStage == 2) subjectivePartial2 = false;
      if (currentStage == 3) subjectivePartial3 = false;
    }

    isPressedNext = true;
    if (currentStage == 1) isAnswered1 = true;
    if (currentStage == 2) isAnswered2 = true;
    if (currentStage == 3) isAnswered3 = true;
    currentQuestionIsCorrect &= correct;
    lastAnswerCorrect = correct;
    if (currentStage == 1) subjectiveCorrect1 = correct;
    if (currentStage == 2) subjectiveCorrect2 = correct;
    if (currentStage == 3) subjectiveCorrect3 = correct;
    isTransitioning = true;
    update();

    final delay =
        isSubjective && currentStage < 3
            ? 0
            : correct
            ? SettingController.to.correctDuration.value
            : SettingController.to.incorrectDuration.value;
    Future.delayed(Duration(milliseconds: delay), () {
      if (currentStage == 3) {
        if (currentQuestionIsCorrect) {
          numOfCorrectAns++;
        } else {
          saveWrongQuestion();
        }
        nextQuestion();
      } else {
        currentStage++;
        isTransitioning = false;
        update();
        _focusCurrentSubjectiveField();
      }
    });
  }

  void autoSubmitIfNotApplicable(Question question) {
    if (!isSubjective || isTransitioning) return;
    final readings = question.question.yomikata.split('@');
    final answer =
        currentStage == 1
            ? question.question.mean
            : currentStage == 2
            ? readings[0]
            : readings[1];
    if (answer != '-' ||
        (currentStage == 1 && isAnswered1) ||
        (currentStage == 2 && isAnswered2) ||
        (currentStage == 3 && isAnswered3)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      onNextButton(question);
    });
  }

  String _removeWhitespace(String value) =>
      value.replaceAll(RegExp(r'\s+'), '').replaceAll('／', '/');

  List<String> _splitAnswers(String value) =>
      value
          .split(RegExp(r'[,、/／]'))
          .map(_removeWhitespace)
          .where((value) => value.isNotEmpty)
          .toSet()
          .toList();

  bool _matchesJoinedAnswers(String input, List<String> answers) {
    if (answers.length < 2) return false;
    final remaining = [...answers];

    bool match(String value, List<String> values) {
      if (values.isEmpty) return value.isEmpty;
      for (var i = 0; i < values.length; i++) {
        final answer = values[i];
        if (value.startsWith(answer)) {
          final next = [...values]..removeAt(i);
          if (match(value.substring(answer.length), next)) return true;
        }
      }
      return false;
    }

    return match(input, remaining);
  }

  bool _matchesJoinedSubset(String input, List<String> answers) {
    bool match(String value, List<String> remaining, bool used) {
      if (value.isEmpty) return used && remaining.length < answers.length;
      for (var i = 0; i < remaining.length; i++) {
        final answer = remaining[i];
        if (value.startsWith(answer)) {
          final next = [...remaining]..removeAt(i);
          if (match(value.substring(answer.length), next, true)) return true;
        }
      }
      return false;
    }

    return match(input, [...answers], false);
  }

  void _focusCurrentSubjectiveField() {
    if (!isSubjective) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      (currentStage == 1
              ? kangiFocusNode
              : currentStage == 2
              ? undocFocusNode
              : hundocFocusNode)
          .requestFocus();
    });
  }

  void checkAns(Question question, String selectedIndex, String type) {
    if (isTransitioning) return;
    final expectedStage =
        type == 'hangul'
            ? 1
            : type == 'undoc'
            ? 2
            : 3;
    if (expectedStage != currentStage) return;

    if (type == 'hangul') {
      correctAns = question.question.mean;
      selectedAns = selectedIndex;
      isAnswered1 = true;
    }
    if (type == 'undoc') {
      correctAns2 = question.question.yomikata.split('@')[0];
      selectedAns2 = selectedIndex;
      isAnswered2 = true;
    } else if (type == 'hundoc') {
      correctAns3 = question.question.yomikata.split('@')[1];
      selectedAns3 = selectedIndex;
      isAnswered3 = true;
    }

    final isCorrect =
        type == 'hangul'
            ? selectedAns == correctAns
            : type == 'undoc'
            ? selectedAns2 == correctAns2
            : selectedAns3 == correctAns3;
    currentQuestionIsCorrect &= isCorrect;
    final answeredStage = currentStage;
    isTransitioning = true;
    update();
    final duration =
        isCorrect
            ? SettingController.to.correctDuration.value
            : SettingController.to.incorrectDuration.value;
    Future.delayed(Duration(milliseconds: duration), () {
      if (currentStage != answeredStage) return;
      isTransitioning = false;
      if (currentStage == 3) {
        if (currentQuestionIsCorrect) {
          numOfCorrectAns++;
        } else {
          saveWrongQuestion();
        }
        nextQuestion();
      } else {
        update();
      }
    });
  }

  void revealNextStage() {
    if (currentStage >= 3) return;
    if (currentStage == 1 && !isAnswered1) return;
    if (currentStage == 2 && !isAnswered2) return;
    currentStage++;
    isTransitioning = false;
    update();
  }

  void saveWrongQuestion() {
    if (!wrongQuestions.contains(questions[questionNumber.value - 1])) {
      wrongQuestions.add(questions[questionNumber.value - 1]);
    }
  }

  void skipQuestion() {
    formKey = GlobalKey<FormState>();
    isDisTouchable = false;
    isAnswered1 = true;
    isAnswered2 = true;
    isAnswered3 = true;
    currentStage = 3;
    currentQuestionIsCorrect = false;
    saveWrongQuestion();
    isWrong = true;
    color = Colors.pink;
    text = AppString.next.tr;
    update();
    nextQuestion();
  }

  void nextQuestion() {
    initTestAnswer();
    isDisTouchable = false;

    // 테스트 문제가 남아 있으면.
    if (questionNumber.value != questions.length) {
      if (!(isAnswered1 && isAnswered2 && isAnswered3)) {
        saveWrongQuestion();
      }
      isWrong = false;
      text = AppString.skip.tr;
      color = SettingController.to.realBlackOrWhite;
      isAnswered1 = false;
      isAnswered2 = false;
      isAnswered3 = false;
      isPressedNext = false;
      kangiTec.clear();
      undocTec.clear();
      hundocTec.clear();
      currentStage = 1;
      isTransitioning = false;
      currentQuestionIsCorrect = true;
      lastAnswerCorrect = false;
      subjectiveCorrect1 = false;
      subjectiveCorrect2 = false;
      subjectiveCorrect3 = false;

      pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.ease,
      );
    }
    // 테스트를 다 풀 었으면
    else {
      if (!isTestAgain) {
        InterstitialManager.instance.maybeShow();
      }
      if (!isRandom) {
        if (kangiController.getKangiStep().isFinished == null) {
          kangiController.updateScore(numOfCorrectAns, wrongQuestions);
        } else {
          if (!kangiController.getKangiStep().isFinished!) {
            kangiController.updateScore(numOfCorrectAns, wrongQuestions);
          }
        }
      }

      if (numOfCorrectAns == questions.length) {
        if (!isRandom) {
          kangiController.finishQuizAndchangeHeaderPageIndex();
        }

        Get.off(const VeryGoodScreen());
        return;
      }

      if (isRandom) {
        Get.back();
        Get.toNamed(KANGI_SCORE_PATH, arguments: {});
      } else {
        Get.offAndToNamed(KANGI_SCORE_PATH, arguments: {});
      }
    }
  }

  void updateTheQnNum(int index) {
    questionNumber.value = index + 1;
  }

  String get scoreResult => '$numOfCorrectAns / ${questions.length}';

  String wrongMean(int index) {
    return '${wrongQuestions[index].options[wrongQuestions[index].answer].mean}\n${wrongQuestions[index].options[wrongQuestions[index].answer].yomikata}';
  }

  String wrongWord(int index) {
    return wrongQuestions[index].question.word;
  }
}
