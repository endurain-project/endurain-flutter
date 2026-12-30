import 'package:endurain/features/health_records/controllers/health_day_controller.dart';
import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/models/night_clock.dart';
import 'package:endurain/features/health_records/widgets/health_day_form.dart';
import 'package:endurain/features/health_records/widgets/health_form_fields.dart';
import 'package:endurain/features/health_records/widgets/health_input.dart';
import 'package:endurain/features/health_records/widgets/sleep_stage_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/state/health_value_formatter_scope.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Logs a night by the day it ended: from when to when, how much of it was
/// sleep, and what a watch would add.
class SleepSheet extends StatefulWidget {
  const SleepSheet({
    super.key,
    required this.createController,
    this.now = DateTime.now,
  });

  final HealthDayController Function() createController;
  final DateTime Function() now;

  @override
  State<SleepSheet> createState() => _SleepSheetState();
}

class _SleepSheetState extends State<SleepSheet> with OwnedControllers {
  static const Duration _longest = Duration(hours: 24);

  /// By how much the server lets lengths exceed each other.
  static const int _toleranceSeconds = 60;

  static const TimeOfDay _usualStart = TimeOfDay(hour: 23, minute: 0);
  static const TimeOfDay _usualEnd = TimeOfDay(hour: 7, minute: 0);

  late final HealthDayController _controller;

  /// On the clock where the person slept.
  late final HealthPickedInput<TimeOfDay> _start = HealthPickedInput(
    'sleep_start_time_local',
    (_) => _clockIso(_startClock!),
  );
  late final HealthPickedInput<TimeOfDay> _end = HealthPickedInput(
    'sleep_end_time_local',
    (_) => _clockIso(_endClock!),
  );
  final HealthDurationInput _asleep = HealthDurationInput(
    'total_sleep_seconds',
  );
  final Map<SleepStageType, HealthDurationInput> _stages = {
    SleepStageType.deep: HealthDurationInput('deep_sleep_seconds'),
    SleepStageType.light: HealthDurationInput('light_sleep_seconds'),
    SleepStageType.rem: HealthDurationInput('rem_sleep_seconds'),
    SleepStageType.awake: HealthDurationInput('awake_sleep_seconds'),
  };
  late final HealthNumberInput _restingHeartRate = HealthNumberInput(
    'resting_heart_rate',
    HealthQuantity.heartRate,
    context.healthValues,
  );

  /// The span less the time awake, as it was when [_asleep] was last filled
  /// from it.
  int? _filledIn;
  bool _showsStages = false;

  List<HealthInput> get _measured => [
    _asleep,
    ..._stages.values,
    _restingHeartRate,
  ];

  SleepRecord? get _own => switch (_controller.ownEntry) {
    final SleepRecord own => own,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      widget.createController,
      onChanged: _takeOver,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _controller.load());
  }

  void _takeOver() {
    if (!mounted || !_controller.isLoaded) return;
    final own = _own;
    _start.update(_timeOf(own?.localStart ?? own?.startedAt?.toLocal()));
    _end.update(_timeOf(own?.localEnd ?? own?.endedAt?.toLocal()));
    _asleep.update(own?.totalSeconds);
    for (final MapEntry(key: stage, value: input) in _stages.entries) {
      input.update(own?.stageSeconds[stage]);
    }
    _showsStages |= own?.stageSeconds.isNotEmpty ?? false;
    _restingHeartRate.update(own?.restingHeartRate?.toDouble());
    _filledIn = _spanAsleep;
  }

  static TimeOfDay? _timeOf(DateTime? clock) =>
      clock == null ? null : TimeOfDay.fromDateTime(clock);

  @override
  void dispose() {
    for (final input in _measured) {
      input.dispose();
    }
    super.dispose();
  }

  /// [time] on the day the night ended, or [days] after it. Carried in UTC, so
  /// that no clock change of the phone's own zone gets in the way.
  DateTime _clock(TimeOfDay time, {int days = 0}) {
    final day = _controller.day.addDays(days);
    return DateTime.utc(day.year, day.month, day.day, time.hour, time.minute);
  }

  DateTime? get _endClock => switch (_end.picked) {
    final end? => _clock(end),
    null => null,
  };

  /// The last such time before the end, which may be the evening before. The
  /// clock may have been put back in between, so the instants decide.
  DateTime? get _startClock {
    final start = _start.picked;
    final end = _endClock;
    if (start == null || end == null) return null;
    final sameDay = _clock(start);
    final clock = NightClock.of(_own);
    return clock.startInstant(sameDay).isBefore(clock.endInstant(end))
        ? sameDay
        : _clock(start, days: -1);
  }

  DateTime? get _startInstant => switch (_startClock) {
    final start? => NightClock.of(_own).startInstant(start),
    null => null,
  };

  DateTime? get _endInstant => switch (_endClock) {
    final end? => NightClock.of(_own).endInstant(end),
    null => null,
  };

  /// From falling asleep to waking up, in seconds.
  int? get _span {
    final start = _startInstant;
    final end = _endInstant;
    return start == null || end == null
        ? null
        : end.difference(start).inSeconds;
  }

  /// The span as the server will have it, which keeps the seconds of times that
  /// do not change.
  int? get _savedSpan {
    final start = _own?.startedAt;
    final end = _own?.endedAt;
    return start == null || end == null || _start.isChanged || _end.isChanged
        ? _span
        : end.difference(start).inSeconds;
  }

  int? get _spanAsleep {
    final span = _span;
    if (span == null) return null;
    final awake = _stages[SleepStageType.awake]!.value ?? 0;
    return awake < span ? span - awake : 0;
  }

  /// Keeps the time asleep in step with the times, until the user says
  /// otherwise.
  void _followTimes() {
    final asleep = _asleep.value;
    if (asleep == null || asleep == _filledIn) {
      _asleep.fill(_spanAsleep);
      _filledIn = _spanAsleep;
    }
    setState(() {});
  }

  static String _clockIso(DateTime clock) =>
      DateFormat('yyyy-MM-ddTHH:mm:ss', 'en').format(clock);

  Map<String, Object?> _values() => {
    if (_start.isChanged || _end.isChanged) ...{
      _start.name: _start.value,
      _end.name: _end.value,
      'sleep_start_time_gmt': _startInstant!.toIso8601String(),
      'sleep_end_time_gmt': _endInstant!.toIso8601String(),
    },
    ...changedHealthValues(_measured),
  };

  Future<void> _pick(
    HealthPickedInput<TimeOfDay> input, {
    required String title,
    required TimeOfDay usual,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showAdaptiveTimePicker(
      context: context,
      title: title,
      initial: input.picked ?? usual,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.ok,
    );
    if (picked == null || !mounted) return;
    input.picked = picked;
    _followTimes();
  }

  String? _checkTime(AppLocalizations l10n, HealthPickedInput<TimeOfDay> time) {
    if (time.picked == null) {
      // An entry made elsewhere may have none.
      final isOptional =
          _own != null && _start.picked == null && _end.picked == null;
      return isOptional ? null : l10n.healthFieldRequired;
    }
    final end = _endInstant;
    return time == _end && end != null && end.isAfter(widget.now())
        ? l10n.healthTimeInFuture
        : null;
  }

  String? _checkAsleep(AppLocalizations l10n) {
    final seconds = _asleep.savedSeconds ?? 0;
    final span = _savedSpan;
    if (span != null && seconds > span + _toleranceSeconds) {
      return l10n.healthSleepTooLong;
    }
    final stages = [
      for (final MapEntry(key: stage, value: input) in _stages.entries)
        if (stage != SleepStageType.awake) input.savedSeconds ?? 0,
    ].fold(0, (sum, stage) => sum + stage);
    return stages > seconds + _toleranceSeconds
        ? l10n.healthStagesTooLong
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => HealthDayForm(
        controller: _controller,
        dayLabel: l10n.healthWokeUpOn,
        values: _values,
        fields: const [],
        moreFields: [
          AdaptiveListSection(
            children: [
              _timeField(l10n, _start, l10n.healthFellAsleep, _usualStart),
              _timeField(l10n, _end, l10n.healthWokeUp, _usualEnd),
            ],
          ),
          HealthDurationField(
            input: _asleep,
            label: l10n.healthTimeAsleep,
            longest: _longest,
            isRequired: true,
            check: () => _checkAsleep(l10n),
          ),
          HealthNumberField(
            input: _restingHeartRate,
            label: l10n.healthMetricRestingHeartRate,
            lowest: 20,
            highest: 220,
          ),
          HealthOptionalFields(
            label: l10n.healthAddStages,
            isOpen: _showsStages,
            onOpen: () => setState(() => _showsStages = true),
            children: [
              for (final MapEntry(key: stage, value: input) in _stages.entries)
                HealthDurationField(
                  input: input,
                  label: stage.localizedLabel(l10n),
                  longest: _longest,
                  onChanged: stage == SleepStageType.awake
                      ? _followTimes
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _timeField(
    AppLocalizations l10n,
    HealthPickedInput<TimeOfDay> input,
    String label,
    TimeOfDay usual,
  ) => HealthPickerField(
    label: label,
    value: switch (input.picked) {
      final time? => DateFormat.jm(l10n.localeName).format(_clock(time)),
      null => null,
    },
    onTap: () => _pick(input, title: label, usual: usual),
    validator: () => _checkTime(l10n, input),
  );
}
