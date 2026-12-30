import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/health/models/health_metric_import_status.dart';
import 'package:endurain/features/health/widgets/health_data_import_tile.dart';
import 'package:endurain/l10n/app_localizations_en.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/widget_test_app.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final errorIcon = find.byWidgetPredicate(
    (widget) =>
        widget is AdaptiveIcon && widget.materialIcon == Icons.error_outline,
  );
  var opened = 0;

  setUp(() => opened = 0);

  Future<void> show(WidgetTester tester, HealthMetricImportStatus status) =>
      tester.pumpWidget(
        TestMaterialApp(
          child: HealthDataImportTile(
            status: status,
            storeName: 'Apple Health',
            onOpen: () => opened++,
          ),
        ),
      );

  testWidgets('says what can be imported before the first import', (
    tester,
  ) async {
    await show(tester, const HealthMetricImportStatus(isSupported: true));
    expect(find.text(l10n.healthDataSettingsSubtitle), findsOne);

    await tester.tap(find.text('Apple Health'));
    expect(opened, 1);
  });

  testWidgets('says when the last import was', (tester) async {
    final at = DateTime.now().toUtc();
    await show(tester, HealthMetricImportStatus(lastImportAt: at));

    expect(find.textContaining('Last import: '), findsOne);
  });

  testWidgets('a running import counts its days, also after a failed one', (
    tester,
  ) async {
    await show(
      tester,
      const HealthMetricImportStatus(
        progress: (done: 31, total: 90),
        error: AppException(AppErrorCode.networkUnavailable),
      ),
    );

    expect(find.text(l10n.healthDataImporting(31, 90)), findsOne);
    expect(errorIcon, findsNothing);
  });

  testWidgets('says why the last import did not finish', (tester) async {
    await show(
      tester,
      HealthMetricImportStatus(
        lastImportAt: DateTime.now(),
        error: const AppException(AppErrorCode.networkUnavailable),
      ),
    );

    expect(find.text(l10n.errorNetworkUnavailable), findsOne);
    expect(errorIcon, findsOne);
  });
}
