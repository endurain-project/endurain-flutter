import 'package:endurain/core/models/calendar_day.dart';
import 'package:endurain/features/health/models/health_metric_sample.dart';
import 'package:endurain/features/health/models/health_night.dart';

/// How long an app may have recorded nothing before what follows is another
/// sleep.
///
/// Apple Health stores a night as separate samples, with nothing to tell which
/// belong together. Two hours keep a night whole when the watch was taken off
/// for a while, and keep a nap apart from it.
const healthNightGap = Duration(hours: 2);

/// Which phase counts where samples of one app or device overlap: the most
/// exact one, and waking up before any sleep.
const _precedence = [
  HealthSleepPhase.awake,
  HealthSleepPhase.deep,
  HealthSleepPhase.rem,
  HealthSleepPhase.light,
  HealthSleepPhase.asleep,
];

/// The longest sleep of each app that ended on each local day, which leaves
/// naps out.
///
/// Time in bed alone is no sleep: a night with nothing else is not returned.
/// The time awake before falling asleep and after waking up is left out.
List<HealthNight> longestNights(List<HealthSleepSample> samples) {
  final bySource = <String, List<HealthSleepSample>>{};
  for (final sample in samples) {
    if (sample.phase == HealthSleepPhase.inBed) continue;
    bySource.putIfAbsent(sample.sourceId, () => []).add(sample);
  }
  final longest = <(String, CalendarDay), HealthNight>{};
  for (final source in bySource.values) {
    for (final sleep in _splitAtGaps(source)) {
      final night = _night(sleep);
      if (night == null) continue;
      final key = (night.originApp, night.day);
      final other = longest[key];
      if (other == null || night.asleepSeconds > other.asleepSeconds) {
        longest[key] = night;
      }
    }
  }
  return longest.values.toList();
}

Iterable<List<HealthSleepSample>> _splitAtGaps(
  List<HealthSleepSample> samples,
) sync* {
  final ordered = [...samples]..sort((a, b) => a.start.compareTo(b.start));
  var sleep = <HealthSleepSample>[];
  late DateTime end;
  for (final sample in ordered) {
    if (sleep.isNotEmpty && sample.start.difference(end) > healthNightGap) {
      yield sleep;
      sleep = [];
    }
    end = sleep.isEmpty || sample.end.isAfter(end) ? sample.end : end;
    sleep.add(sample);
  }
  if (sleep.isNotEmpty) yield sleep;
}

/// [samples] as one night, or `null` when none of them is sleep.
HealthNight? _night(List<HealthSleepSample> samples) {
  final stages = _withoutOverlaps(samples);
  bool isSleep(HealthNightStage stage) => stage.phase != HealthSleepPhase.awake;
  final first = stages.indexWhere(isSleep);
  if (first < 0) return null;
  return HealthNight(
    originApp: samples.first.originApp,
    originName: samples.first.originName,
    sourceId: samples.first.sourceId,
    stages: stages.sublist(first, stages.lastIndexWhere(isSleep) + 1),
  );
}

/// The phases of [samples] one after another, in whole seconds: at every
/// moment the first of [_precedence] that a sample has.
List<HealthNightStage> _withoutOverlaps(List<HealthSleepSample> samples) {
  final changes = <({int at, int phase, int by})>[
    for (final sample in samples) ...[
      (
        at: _second(sample.start),
        phase: _precedence.indexOf(sample.phase),
        by: 1,
      ),
      (
        at: _second(sample.end),
        phase: _precedence.indexOf(sample.phase),
        by: -1,
      ),
    ],
  ]..sort((a, b) => a.at.compareTo(b.at));

  final active = List.filled(_precedence.length, 0);
  final stages = <HealthNightStage>[];
  for (final (index, change) in changes.indexed) {
    active[change.phase] += change.by;
    if (index + 1 == changes.length) break;
    final until = changes[index + 1].at;
    final phase = active.indexWhere((count) => count > 0);
    if (until == change.at || phase < 0) continue;
    final start = _instant(change.at);
    final end = _instant(until);
    if (stages.isNotEmpty &&
        stages.last.phase == _precedence[phase] &&
        stages.last.end == start) {
      stages.last = (
        phase: _precedence[phase],
        start: stages.last.start,
        end: end,
      );
    } else {
      stages.add((phase: _precedence[phase], start: start, end: end));
    }
  }
  return stages;
}

int _second(DateTime instant) => instant.millisecondsSinceEpoch ~/ 1000;

DateTime _instant(int second) =>
    DateTime.fromMillisecondsSinceEpoch(second * 1000, isUtc: true);
