import 'dart:convert';
import 'dart:io';

import 'package:endurain/features/activity/services/split_threshold_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final vectors =
      (jsonDecode(
            File('test/fixtures/announcement_threshold_vectors.json')
                .readAsStringSync(),
          ) as Map<String, dynamic>)['cases']
          as List<dynamic>;

  group('SplitThresholdCalculator.latestCrossing shared vectors', () {
    for (final raw in vectors) {
      final vector = raw as Map<String, dynamic>;
      test(vector['name'] as String, () {
        final crossing = SplitThresholdCalculator.latestCrossing(
          intervalValue: (vector['intervalValue'] as num).toDouble(),
          previousCumulative: (vector['previousCumulative'] as num).toDouble(),
          newCumulative: (vector['newCumulative'] as num).toDouble(),
          lastCrossedIndex: vector['lastAnnouncedIndex'] as int,
        );

        final expected = vector['expect'] as Map<String, dynamic>?;
        if (expected == null) {
          expect(crossing, isNull);
          return;
        }
        expect(crossing, isNotNull);
        expect(crossing!.thresholdIndex, expected['thresholdIndex']);
        expect(
          crossing.interpolationFraction,
          closeTo((expected['interpolationFraction'] as num).toDouble(), 1e-9),
        );
      });
    }
  });
}
