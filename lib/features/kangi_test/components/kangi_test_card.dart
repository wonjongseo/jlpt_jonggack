import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jlpt_jonggack/common/widget/bottom_btn.dart';
import 'package:jlpt_jonggack/config/theme.dart';
import 'package:jlpt_jonggack/core/app_string.dart';
import 'package:jlpt_jonggack/features/setting/controller/setting_controller.dart';

import '../controller/kangi_test_controller.dart';
import '../../../model/Question.dart';
import 'kangi_question_option.dart';

class KangiQuestionCard extends StatelessWidget {
  KangiQuestionCard({super.key, required this.question});

  final Question question;
  final KangiTestController controller = Get.find<KangiTestController>();

  @override
  Widget build(BuildContext context) {
    final readings = question.question.yomikata.split('@');
    if (question.question.mean == '-' && controller.kangiTec.text.isEmpty) {
      controller.kangiTec.text = '-';
    }
    if (readings[0] == '-' && controller.undocTec.text.isEmpty) {
      controller.undocTec.text = '-';
    }
    if (readings[1] == '-' && controller.hundocTec.text.isEmpty) {
      controller.hundocTec.text = '-';
    }
    controller.autoSubmitIfNotApplicable(question);
    return LayoutBuilder(
      builder:
          (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  color: SettingController.to.blackOrWhite,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      question.question.word,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontSize: 30,
                        fontWeight: FontWeight.w500,
                        fontFamily: AppFonts.japaneseFont,
                      ),
                    ),
                    SizedBox(height: 20),
                    if (controller.isSubjective) ...[
                      _subject(),
                    ] else
                      Row(
                        children: [
                          if (controller.currentStage == 1)
                            Expanded(child: _selectKangi()),
                          if (controller.currentStage == 2)
                            Expanded(child: _selectUndoc()),
                          if (controller.currentStage == 3)
                            Expanded(child: _selectHundoc()),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Form _subject() {
    return Form(
      key: GlobalObjectKey(question),
      child: Column(
        children: [
          if (controller.currentStage >= 1)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    AppString.kangiKanji.tr,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                KangiTestTextInputField(
                  tec: controller.kangiTec,
                  isPressedNext:
                      controller.isAnswered1 || controller.subjectivePartial1,
                  isCorrect: controller.subjectiveCorrect1,
                  focusNode: controller.kangiFocusNode,
                  readOnly: controller.currentStage > 1,
                  correctAnswer: question.question.mean,
                  feedback:
                      controller.currentStage == 1
                          ? controller.subjectiveFeedback
                          : null,
                        showCorrectAnswer: true,
                        disabled: question.question.mean == '-',
                  isPartial: controller.subjectivePartial1,
                  onSubmitted: (_) => controller.onNextButton(question),
                ),
              ],
            ),

          if (controller.currentStage >= 2) ...[
            SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    AppString.undoc.tr,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),

                KangiTestTextInputField(
                  tec: controller.undocTec,
                  isPressedNext:
                      controller.isAnswered2 || controller.subjectivePartial2,
                  isCorrect: controller.subjectiveCorrect2,
                  focusNode: controller.undocFocusNode,
                  readOnly: controller.currentStage > 2,
                  correctAnswer: question.question.yomikata.split('@')[0],
                  feedback:
                      controller.currentStage == 2
                          ? controller.subjectiveFeedback
                          : null,
                        showCorrectAnswer: true,
                        disabled:
                            question.question.yomikata.split('@')[0] == '-',
                  isPartial: controller.subjectivePartial2,
                  onSubmitted: (_) => controller.onNextButton(question),
                ),
              ],
            ),
          ],
          if (controller.currentStage >= 3) ...[
            SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 4),
                  child: Text(
                    AppString.hundoc.tr,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                KangiTestTextInputField(
                  tec: controller.hundocTec,
                  isPressedNext:
                      controller.isAnswered3 || controller.subjectivePartial3,
                  isCorrect: controller.subjectiveCorrect3,
                  focusNode: controller.hundocFocusNode,
                  readOnly: false,
                  correctAnswer: question.question.yomikata.split('@')[1],
                  feedback:
                      controller.currentStage == 3
                          ? controller.subjectiveFeedback
                          : null,
                        showCorrectAnswer: true,
                        disabled:
                            question.question.yomikata.split('@')[1] == '-',
                  isPartial: controller.subjectivePartial3,
                  onSubmitted: (_) => controller.onNextButton(question),
                ),
              ],
            ),
          ],
          if (!(controller.currentStage == 3 && controller.isAnswered3)) ...[
            SizedBox(height: 20),
            BottomBtn(
              label: AppString.next.tr,
              onTap: () {
                controller.onNextButton(question);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _selectHundoc() {
    return Column(
      children: List.generate(question.options.length, (index) {
        return GetBuilder<KangiTestController>(
          builder: (controller1) {
            Color getTheRightColor2() {
              if (controller1.isAnswered3) {
                if (question.options[controller1.randumIndexs2[index]].yomikata
                        .split('@')[1] ==
                    controller1.correctAns3) {
                  return Colors.green;
                } else if (question
                            .options[controller1.randumIndexs2[index]]
                            .yomikata
                            .split('@')[1] ==
                        controller1.selectedAns3 &&
                    question.options[controller1.randumIndexs2[index]].yomikata
                            .split('@')[1] !=
                        controller1.correctAns3) {
                  return const Color(0xFFE92E30);
                }
              }
              return SettingController.to.nonSelectedColor;
            }

            return KangiQuestionOption(
              text:
                  question.options[controller1.randumIndexs2[index]].yomikata
                              .split('@')[1] ==
                          '-'
                      ? isEn
                          ? 'None'
                          : '없음'
                      : question
                          .options[controller1.randumIndexs2[index]]
                          .yomikata
                          .split('@')[1],
              color: getTheRightColor2(),
              isAnswered: controller1.isAnswered3,
              question: question,
              index: index,
              press:
                  controller1.isAnswered3
                      ? () {}
                      : () => controller1.checkAns(
                        question,
                        question
                            .options[controller1.randumIndexs2[index]]
                            .yomikata
                            .split('@')[1],
                        'hundoc',
                      ),
            );
          },
        );
      }),
    );
  }

  Widget _selectUndoc() {
    return Column(
      children: List.generate(question.options.length, (index) {
        return GetBuilder<KangiTestController>(
          builder: (controller1) {
            Color getTheRightColor2() {
              if (controller1.isAnswered2) {
                if (question.options[controller1.randumIndexs[index]].yomikata
                        .split('@')[0] ==
                    controller1.correctAns2) {
                  // return const Color(0xFF6AC259);
                  return Colors.green;
                } else if (question
                            .options[controller1.randumIndexs[index]]
                            .yomikata
                            .split('@')[0] ==
                        controller1.selectedAns2 &&
                    question.options[controller1.randumIndexs[index]].yomikata
                            .split('@')[0] !=
                        controller1.correctAns2) {
                  return const Color(0xFFE92E30);
                }
              }
              return SettingController.to.nonSelectedColor;
            }

            return KangiQuestionOption(
              text:
                  question.options[controller1.randumIndexs[index]].yomikata
                              .split('@')[0] ==
                          '-'
                      ? AppString.none.tr
                      : question
                          .options[controller1.randumIndexs[index]]
                          .yomikata
                          .split('@')[0],
              color: getTheRightColor2(),
              isAnswered: controller1.isAnswered2,
              question: question,
              index: index,
              press:
                  controller1.isAnswered2
                      ? () {}
                      : () => controller1.checkAns(
                        question,
                        question
                            .options[controller1.randumIndexs[index]]
                            .yomikata
                            .split('@')[0],
                        'undoc',
                      ),
            );
          },
        );
      }),
    );
  }

  Widget _selectKangi() {
    return Column(
      children: List.generate(question.options.length, (index) {
        final splitedMean = question.options[index].mean.split('/');
        final text =
            splitedMean.length == 1
                ? splitedMean.first
                : splitedMean.last.trim();

        return GetBuilder<KangiTestController>(
          builder: (controller1) {
            Color getTheRightColor() {
              if (controller1.isAnswered1) {
                if (question.options[index].mean == controller1.correctAns) {
                  return Colors.green;
                } else if (question.options[index].mean ==
                        controller1.selectedAns &&
                    question.options[index].mean != controller1.correctAns) {
                  return const Color(0xFFE92E30);
                }
              }
              return SettingController.to.nonSelectedColor;
            }

            return KangiQuestionOption(
              text: text,
              color: getTheRightColor(),
              isAnswered: controller1.isAnswered1,
              question: question,
              index: index,
              press:
                  controller1.isAnswered1
                      ? null
                      : () => controller1.checkAns(
                        question,
                        question.options[index].mean,
                        'hangul',
                      ),
            );
          },
        );
      }),
    );
  }
}

class KangiTestTextInputField extends StatelessWidget {
  const KangiTestTextInputField({
    super.key,
    required this.tec,
    required this.isPressedNext,
    required this.isCorrect,
    this.onSubmitted,
    required this.focusNode,
    this.readOnly = false,
    required this.correctAnswer,
    this.feedback,
    this.isPartial = false,
    this.showCorrectAnswer = true,
    this.disabled = false,
  });

  final TextEditingController tec;
  final bool isPressedNext;
  final bool isCorrect;
  final ValueChanged<String>? onSubmitted;
  final FocusNode focusNode;
  final bool readOnly;
  final String correctAnswer;
  final String? feedback;
  final bool isPartial;
  final bool showCorrectAnswer;
  final bool disabled;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: tec,
      focusNode: focusNode,
      readOnly: readOnly || disabled,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: onSubmitted,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
        helperText:
            feedback != null && feedback!.isNotEmpty
                ? feedback
                : (showCorrectAnswer && isPressedNext && !isCorrect
                    ? '${AppString.correctAnswer.tr}: $correctAnswer'
                    : null),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color:
                disabled
                    ? Colors.grey
                    : isPressedNext
                    ? isPartial
                        ? Colors.orange
                        : isCorrect
                        ? Colors.green
                        : Color(0xFFE92E30)
                    : Colors.black,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color:
                disabled
                    ? Colors.grey
                    : isPressedNext
                    ? isPartial
                        ? Colors.orange
                        : isCorrect
                        ? Colors.green
                        : Color(0xFFE92E30)
                    : Colors.black,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        border: OutlineInputBorder(
          borderSide: BorderSide(
            color:
                disabled
                    ? Colors.grey
                    : isPressedNext
                    ? isPartial
                        ? Colors.orange
                        : isCorrect
                        ? Colors.green
                        : Color(0xFFE92E30)
                    : Colors.black,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        errorStyle: TextStyle(fontSize: 0),
      ),
      style: TextStyle(fontSize: 13, color: disabled ? Colors.grey : null),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '';
        }
        return null;
      },
    );
  }
}
