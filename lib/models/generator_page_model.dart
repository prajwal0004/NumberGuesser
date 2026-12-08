import 'dart:math';

import 'package:flutter/foundation.dart';

enum Guess { higher, lower }

enum GameOutcome { won, lost, draw }

class GeneratorPageModel extends ChangeNotifier {
  GeneratorPageModel({
    this.totalRounds = 10,
    this.minNumber = 1,
    this.maxNumber = 100,
    Random? random,
  }) : _random = random ?? Random() {
    _currentNumber = _generate();
  }

  final int totalRounds;
  final int minNumber;
  final int maxNumber;
  final Random _random;

  late int _currentNumber;
  int? _nextNumber;
  bool? _lastGuessCorrect;
  int _correct = 0;
  int _incorrect = 0;

  int get currentNumber => _currentNumber;
  int? get nextNumber => _nextNumber;
  bool? get lastGuessCorrect => _lastGuessCorrect;
  int get correct => _correct;
  int get incorrect => _incorrect;

  int get roundsPlayed => _correct + _incorrect;
  bool get isRevealed => _nextNumber != null;
  bool get isFinished => roundsPlayed >= totalRounds;
  int get currentRound => isRevealed ? roundsPlayed : roundsPlayed + 1;

  GameOutcome? get outcome {
    if (!isFinished) return null;
    if (_correct > _incorrect) return GameOutcome.won;
    if (_correct < _incorrect) return GameOutcome.lost;
    return GameOutcome.draw;
  }

  int _generate({int? exclude}) {
    int value;
    do {
      value = minNumber + _random.nextInt(maxNumber - minNumber + 1);
    } while (value == exclude);
    return value;
  }

  void guess(Guess choice) {
    if (isRevealed || isFinished) return;

    final next = _generate(exclude: _currentNumber);
    final isCorrect = choice == Guess.higher
        ? next > _currentNumber
        : next < _currentNumber;

    _nextNumber = next;
    _lastGuessCorrect = isCorrect;
    if (isCorrect) {
      _correct++;
    } else {
      _incorrect++;
    }
    notifyListeners();
  }

  void nextRound() {
    if (!isRevealed || isFinished) return;

    _currentNumber = _nextNumber!;
    _nextNumber = null;
    _lastGuessCorrect = null;
    notifyListeners();
  }

  void reset() {
    _currentNumber = _generate();
    _nextNumber = null;
    _lastGuessCorrect = null;
    _correct = 0;
    _incorrect = 0;
    notifyListeners();
  }
}
