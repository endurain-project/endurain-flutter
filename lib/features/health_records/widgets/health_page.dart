import 'package:endurain/features/health_records/repositories/health_repositories.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:flutter/widgets.dart';

/// Opens a page with the health data of the user who is signed in. It closes
/// when that may be another one, also while its tab is not in view.
Future<void> pushHealthPage(
  BuildContext context,
  HealthRepositories repositories,
  WidgetBuilder builder,
) => adaptivePush<void>(
  context,
  (_) => _AccountPage(
    accountChanges: repositories.accountChanges,
    child: Builder(builder: builder),
  ),
);

class _AccountPage extends StatefulWidget {
  const _AccountPage({required this.accountChanges, required this.child});

  final Listenable accountChanges;
  final Widget child;

  @override
  State<_AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<_AccountPage> {
  @override
  void initState() {
    super.initState();
    widget.accountChanges.addListener(_close);
  }

  @override
  void dispose() {
    widget.accountChanges.removeListener(_close);
    super.dispose();
  }

  /// Takes out this page only, wherever it is among the others.
  void _close() => Navigator.removeRoute(context, ModalRoute.of(context)!);

  @override
  Widget build(BuildContext context) => widget.child;
}
