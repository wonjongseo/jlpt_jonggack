import 'package:get/get.dart';
import 'package:jlpt_jonggack/model/user.dart';
import 'package:jlpt_jonggack/user/repository/user_repository.dart';
import 'package:jlpt_jonggack/user/screen/hiden_screen.dart';

// ignore: constant_identifier_names
enum TotalProgressType { JLPT, GRAMMAR, KANGI }

class UserController extends GetxController {
  static UserController get to => Get.find<UserController>();

  UserRepository userRepository = UserRepository();
  Future<void> _saveQueue = Future<void>.value();

  bool isPad = false;
  User? user;

  void changeuserTric(bool premieum) {
    user!.isTrik = premieum;
    _queueUserSave();
    update();
  }

  void _queueUserSave() {
    final currentUser = user;
    if (currentUser == null) return;
    _saveQueue = _saveQueue
        .then((_) => UserRepository.updateUser(currentUser))
        .then<void>((_) {})
        .catchError((_) {});
  }

  int clickUnKnownButtonCount = 0;

  UserController() {
    user = userRepository.getUser();
  }

  void updateCurrentProgress(
    TotalProgressType totalProgressType,
    int index,
    int addScore,
  ) {
    int current;
    int max;
    switch (totalProgressType) {
      case TotalProgressType.JLPT:
        if (user!.currentJlptWordScroes[index] + addScore >= 0) {
          if (user!.currentJlptWordScroes[index] + addScore >
              user!.jlptWordScroes[index]) {
            user!.currentJlptWordScroes[index] = user!.jlptWordScroes[index];
          } else {
            user!.currentJlptWordScroes[index] += addScore;
          }
        }

        break;
      case TotalProgressType.GRAMMAR:
        current = user!.currentGrammarScores[index];
        max = user!.grammarScores[index];
        user!.currentGrammarScores[index] = (current + addScore).clamp(0, max);
        break;

      case TotalProgressType.KANGI:
        if (user!.currentKangiScores[index] + addScore >= 0) {
          if (user!.currentKangiScores[index] + addScore >
              user!.kangiScores[index]) {
            user!.currentKangiScores[index] = user!.kangiScores[index];
          } else {
            user!.currentKangiScores[index] += addScore;
          }
        }

        break;
    }
    _queueUserSave();
    update();
  }

  void changeUserAuth() {
    Get.to(() => const HidenScreen());
  }

  void updateMyWordSavedCount(
    bool isSaved, {
    bool isYokumatiageruWord = true,
    int count = 1,
  }) {
    // if (isYokumatiageruWord) {
    //   if (isSaved) {
    //     user.yokumatigaeruMyWords += count;
    //     showGoToTheMyScreen();
    //   } else {
    //     user.yokumatigaeruMyWords -= count;
    //   }
    // } else {
    //   if (isSaved) {
    //     user.manualSavedMyWords += count;
    //   } else {
    //     user.manualSavedMyWords -= count;
    //   }
    // }

    // if (user.yokumatigaeruMyWords < 0) {
    //   user.yokumatigaeruMyWords = 0;
    // }
    // if (user.yokumatigaeruMyWords < 0) {
    //   user.manualSavedMyWords = 0;
    // }
    _queueUserSave();

    update();
  }
}
