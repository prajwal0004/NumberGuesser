import 'package:flutter/material.dart';
import 'package:rng/models/generator_page_model.dart';

class GeneratorPage extends StatefulWidget {
  const GeneratorPage({super.key});

  @override
  State<GeneratorPage> createState() => _GeneratorPageState();
}

class _GeneratorPageState extends State<GeneratorPage> {
  final _model = GeneratorPageModel();

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Number Generator')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _model,
          builder: (context, _) {
            final m = _model;
            final correct = m.lastGuessCorrect;
            final boxBg = correct == null
                ? scheme.secondary
                : (correct ? scheme.primary : scheme.error);
            final boxFg = correct == null
                ? scheme.onSecondary
                : (correct ? scheme.onPrimary : scheme.onError);
            final feedback = correct == null
                ? 'Will the next number be higher or lower?'
                : (correct ? 'Correct!' : 'Incorrect');

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Round ${m.currentRound} of ${m.totalRounds}',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: m.roundsPlayed / m.totalRounds,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    color: scheme.primary,
                    backgroundColor: scheme.secondary,
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: _NumberBox(
                          label: 'Current',
                          value: '${m.currentNumber}',
                          background: scheme.secondary,
                          foreground: scheme.onSecondary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Icon(
                          Icons.compare_arrows_rounded,
                          color: scheme.primary,
                          size: 32,
                        ),
                      ),
                      Expanded(
                        child: _NumberBox(
                          label: 'Next',
                          value: m.isRevealed ? '${m.nextNumber}' : '?',
                          background: boxBg,
                          foreground: boxFg,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 64,
                    child: Center(
                      child: Text(
                        feedback,
                        textAlign: TextAlign.center,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  _Controls(model: m),
                  const SizedBox(height: 32),
                  _ResultCard(model: m),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NumberBox extends StatelessWidget {
  const _NumberBox({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: foreground, width: 2.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: foreground),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    value,
                    key: ValueKey(value),
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.model});

  final GeneratorPageModel model;

  @override
  Widget build(BuildContext context) {
    if (model.isFinished) {
      return FilledButton.icon(
        onPressed: model.reset,
        icon: const Icon(Icons.replay_rounded),
        label: const Text('Play again'),
      );
    }

    if (model.isRevealed) {
      return FilledButton.icon(
        onPressed: model.nextRound,
        icon: const Icon(Icons.arrow_forward_rounded),
        label: const Text('Next number'),
      );
    }

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => model.guess(Guess.higher),
            icon: const Icon(Icons.arrow_upward_rounded),
            label: const Text('Higher'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => model.guess(Guess.lower),
            icon: const Icon(Icons.arrow_downward_rounded),
            label: const Text('Lower'),
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.model});

  final GeneratorPageModel model;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final verdict = switch (model.outcome) {
      GameOutcome.won => 'You Won!',
      GameOutcome.lost => 'You Lose',
      GameOutcome.draw => "It's a Draw",
      null => 'Play all ${model.totalRounds} rounds to see the result',
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: Column(
        children: [
          Text(
            'Result',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _ResultRow(label: 'Correct', value: model.correct),
          const SizedBox(height: 8),
          _ResultRow(label: 'Incorrect', value: model.incorrect),
          const SizedBox(height: 16),
          Divider(color: scheme.primary, thickness: 1),
          const SizedBox(height: 12),
          Text(
            verdict,
            textAlign: TextAlign.center,
            style: model.outcome == null
                ? text.bodyLarge
                : text.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(':  $value', style: style?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
