import 'package:flutter/material.dart';

import '../../core/session.dart';
import '../../l10n/locale_scope.dart';
import '../../l10n/strings.dart';
import '../../runtime/session_controller.dart';
import '../observation_text.dart';
import '../theme.dart';
import 'assistant_screen.dart';

/// "A calm moment": one clear action, with the companion bird as host.
/// A first visit explains what happens; a returning visit leads with the next
/// step from the last session. Nothing here grades or compares sessions.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.session,
    required this.onStart,
    required this.onStartTour,
    required this.onOpenLatest,
  });

  final SessionController session;
  final VoidCallback onStart;
  final VoidCallback onStartTour;

  /// Opens a past record: the latest one, or any leaf under "Your moments".
  final ValueChanged<SessionRecord> onOpenLatest;

  static const _maxMoments = 5;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final completed = session.history
        .where((record) => record.status == SessionStatus.completed)
        .toList();
    final transient = session.record?.finished == true ? session.record : null;
    final latest = transient ?? (completed.isEmpty ? null : completed.first);
    final name = session.profile?.nickname.trim() ?? '';

    return ColoredBox(
      color: SanketColors.cream,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 132),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (latest == null)
              _Welcome(name: name)
            else ...[
              _ReturnGreeting(name: name),
              const SizedBox(height: 14),
              _LastSession(record: latest, onOpen: () => onOpenLatest(latest)),
            ],
            const SizedBox(height: 22),
            _Readiness(returning: latest != null),
            const SizedBox(height: 18),
            _StartButton(onStart: onStart),
            if (latest == null) ...[
              const SizedBox(height: 22),
              const _Steps(),
            ] else if (completed.isNotEmpty) ...[
              const SizedBox(height: 28),
              _Moments(
                // History is newest first; the branch reads oldest to newest.
                records: completed.take(_maxMoments).toList().reversed.toList(),
                onOpen: onOpenLatest,
              ),
            ],
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              label: Text(s(T.homeAsk), textAlign: TextAlign.center),
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const AssistantScreen(),
              )),
            ),
            const SizedBox(height: 18),
            Text(
              s(T.homeDisclaimer),
              textAlign: TextAlign.center,
              style: const TextStyle(color: SanketColors.muted, fontSize: 13),
            ),
            Center(
              child: TextButton(
                onPressed: onStartTour,
                child: Text(s(T.homeDemoTour)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bird extends StatelessWidget {
  const _Bird({required this.emotion, required this.height});
  final String emotion;
  final double height;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/mascot/$emotion.png',
        height: height,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      );
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(children: [
      const _Bird(emotion: 'excited', height: 150),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: SanketColors.border),
        ),
        child: Text(
          name.isEmpty
              ? s(T.homeShallWePlayNoName)
              : s(T.homeShallWePlay, {'name': name}),
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 24, height: 1.25, fontWeight: FontWeight.w900),
        ),
      ),
    ]);
  }
}

class _ReturnGreeting extends StatelessWidget {
  const _ReturnGreeting({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Row(children: [
      Expanded(
        child: Text(
          name.isEmpty ? s(T.homeHello) : s(T.homeHelloFamily, {'name': name}),
          style: const TextStyle(
              fontSize: 26, height: 1.2, fontWeight: FontWeight.w900),
        ),
      ),
      const SizedBox(width: 12),
      const _Bird(emotion: 'curious', height: 84),
    ]);
  }
}

class _LastSession extends StatelessWidget {
  const _LastSession({required this.record, required this.onOpen});
  final SessionRecord record;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final outcome = record.outcome;
    return InfoCard(
      margin: 0,
      padding: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s(T.homeLastTime,
                        {'date': s.friendlyDate(record.startedAt)}),
                    style: const TextStyle(
                        color: SanketColors.muted, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    outcome == null
                        ? s.sessionStatus(record.status)
                        : s.stateTitle(outcome.state),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                  if (outcome != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      s(T.resultNextStep),
                      style: const TextStyle(
                          color: SanketColors.primary,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(ObservationText(s, record.profile.nickname)
                        .nextStep(outcome)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded),
          ]),
        ),
      ),
    );
  }
}

/// A private nudge to pick a good moment. It never blocks the start button and
/// is deliberately not stored or used in any result.
class _Readiness extends StatefulWidget {
  const _Readiness({required this.returning});
  final bool returning;

  @override
  State<_Readiness> createState() => _ReadinessState();
}

class _ReadinessState extends State<_Readiness> {
  static const _items = {
    T.homeRested: Icons.bedtime_outlined,
    T.homeFed: Icons.restaurant_rounded,
    T.homeQuiet: Icons.volume_off_outlined,
  };
  final Set<T> _ticked = {};

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s(widget.returning ? T.homeReadyAgainTitle : T.homeReadyTitle),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final item in _items.entries)
              FilterChip(
                avatar: _ticked.contains(item.key)
                    ? null
                    : Icon(item.value, size: 18, color: SanketColors.primary),
                label: Text(s(item.key)),
                selected: _ticked.contains(item.key),
                backgroundColor: Colors.white,
                selectedColor: SanketColors.sunSoft,
                side: const BorderSide(color: SanketColors.border),
                shape: const StadiumBorder(),
                onSelected: (on) => setState(() =>
                    on ? _ticked.add(item.key) : _ticked.remove(item.key)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          s(_ticked.length == _items.length ? T.homeReadyAll : T.homeReadyNote),
          style: const TextStyle(color: SanketColors.muted, fontSize: 13),
        ),
      ],
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return FilledButton(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        elevation: 4,
      ),
      onPressed: onStart,
      child: Column(children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.play_arrow_rounded, size: 30),
          const SizedBox(width: 6),
          Flexible(
            child: Text(s(T.homeStart),
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          ),
        ]),
        const SizedBox(height: 2),
        Text(
          s(T.homeDuration),
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xffd9f3e9)),
        ),
      ]),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    const steps = [
      (T.homeStepReady, Icons.weekend_outlined),
      (T.homeStepPlay, Icons.toys_outlined),
      (T.homeStepUnderstand, Icons.lightbulb_outline_rounded),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, step) in steps.indexed)
          Expanded(
            child: Column(children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                    color: SanketColors.sunSoft, shape: BoxShape.circle),
                child: Icon(step.$2, color: SanketColors.primaryDeep),
              ),
              const SizedBox(height: 6),
              Text(
                '${s.number(index + 1)}. ${s(step.$1)}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ]),
          ),
      ],
    );
  }
}

/// One leaf per completed session. Every leaf looks the same on purpose: the
/// branch is a way back to a session, not a score or a trend. The branch is only
/// as long as its leaves, so one or two sessions do not look sparse.
class _Moments extends StatelessWidget {
  const _Moments({required this.records, required this.onOpen});
  final List<SessionRecord> records;
  final ValueChanged<SessionRecord> onOpen;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s(T.homeMoments),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final record in records)
              // Flexible lets five leaves close up on a narrow phone.
              Flexible(
                child: SizedBox(
                  width: 68,
                  child: Stack(alignment: Alignment.center, children: [
                    const Divider(thickness: 3, color: SanketColors.border),
                    IconButton.filled(
                      // The time tells apart two sessions on the same day.
                      tooltip: s(T.homeMomentOpen, {
                        'date': '${s.friendlyDate(record.startedAt)}, '
                            '${s.time(record.startedAt)}'
                      }),
                      style: IconButton.styleFrom(
                          backgroundColor: SanketColors.mint,
                          foregroundColor: SanketColors.leaf,
                          side: const BorderSide(color: SanketColors.border)),
                      onPressed: () => onOpen(record),
                      icon: const Icon(Icons.eco_rounded),
                    ),
                  ]),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
