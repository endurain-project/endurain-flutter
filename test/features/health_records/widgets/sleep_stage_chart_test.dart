import 'package:endurain/features/health_records/models/health_record.dart';
import 'package:endurain/features/health_records/widgets/sleep_stage_chart.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../health_records_json.dart';

void main() {
  testWidgets('leaves out times that are wider than the chart', (tester) async {
    final night = SleepRecord.fromJson(nightJson());
    await tester.pumpWidget(
      AdaptiveApp(
        title: 'Test',
        home: Align(
          child: SizedBox(
            width: 320,
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(3.5)),
              child: SleepStageChart(
                stages: night.stages,
                clock: (_) => 'a time in a long language',
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SleepStageChart), findsOne);
  });
}
