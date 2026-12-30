import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/features/health_records/controllers/health_overview_controller.dart';
import 'package:endurain/features/health_records/models/health_metric.dart';
import 'package:endurain/features/health_records/models/health_overview.dart';
import 'package:endurain/features/health_records/repositories/health_records_repository.dart';
import 'package:endurain/features/health_records/repositories/health_sources_repository.dart';
import 'package:endurain/features/health_records/screens/bowel_movements_screen.dart';
import 'package:endurain/features/health_records/screens/fasting_screen.dart';
import 'package:endurain/features/health_records/screens/health_metric_screen.dart';
import 'package:endurain/features/health_records/widgets/health_load_state.dart';
import 'package:endurain/features/health_records/widgets/health_message.dart';
import 'package:endurain/features/health_records/widgets/health_overview_cards.dart';
import 'package:endurain/features/health_records/widgets/reload_when_shown.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/pane_divider.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

/// The Health tab: the user's health today, from their Endurain server.
class HealthRecordsScreen extends StatefulWidget {
  const HealthRecordsScreen({
    super.key,
    required this.createController,
    required this.records,
    required this.sources,
    required this.isGuest,
    this.onSignIn,
    this.unsupportedServerVersion,
  });

  final HealthOverviewController Function() createController;

  /// What the page of each metric reads from.
  final HealthRecordsRepository records;
  final HealthSourcesRepository sources;

  /// Whether no server is signed in.
  final bool isGuest;

  /// Opens sign-in, for a guest.
  final VoidCallback? onSignIn;

  /// The server's version while it is older than this app supports, otherwise
  /// `null`.
  final ServerVersion? unsupportedServerVersion;

  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends State<HealthRecordsScreen>
    with OwnedControllers, ReloadWhenShown {
  late final HealthOverviewController _controller;

  /// The metric shown beside the cards when there is room for both. Null
  /// shows the first card's.
  HealthMetric? _selected;

  /// Keeps the cards (and their scroll position) when the window changes
  /// between one pane and two, e.g. when an iPhone Duo is unfolded or rotated.
  final GlobalKey _cardsKey = GlobalKey();

  bool get _canLoad =>
      !widget.isGuest && widget.unsupportedServerVersion == null;

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      null,
      widget.createController,
      onChanged: _loadIfForgotten,
    );
  }

  @override
  void didUpdateWidget(HealthRecordsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final couldLoad =
        !oldWidget.isGuest && oldWidget.unsupportedServerVersion == null;
    if (_canLoad && !couldLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadIfForgotten());
    }
  }

  @override
  Future<void> reload() async {
    if (_canLoad) await _controller.load();
  }

  /// Reads the values of another account, once the controller has dropped
  /// those of the one before.
  void _loadIfForgotten() {
    if (mounted &&
        isShown &&
        _controller.overview == null &&
        _controller.error == null &&
        !_controller.isLoading) {
      unawaited(reload());
    }
  }

  Widget _metricScreen(HealthMetric metric, {bool embedded = false}) =>
      switch (metric) {
        HealthMetric.fasting => FastingScreen(
          key: ValueKey(metric),
          records: widget.records,
          embedded: embedded,
        ),
        HealthMetric.bowelMovements => BowelMovementsScreen(
          key: ValueKey(metric),
          records: widget.records,
          sources: widget.sources,
          embedded: embedded,
        ),
        _ => HealthMetricScreen(
          key: ValueKey(metric),
          metric: metric,
          records: widget.records,
          sources: widget.sources,
          embedded: embedded,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveScaffold(
      title: l10n.healthTab,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => _body(l10n),
      ),
    );
  }

  Widget _body(AppLocalizations l10n) {
    if (widget.isGuest) {
      return _scrolling(
        HealthMessage(
          icon: const AdaptiveIcon(
            materialIcon: Icons.favorite_border,
            cupertinoIcon: CupertinoIcons.heart,
          ),
          title: l10n.healthGuestTitle,
          message: l10n.healthGuestMessage,
          actions: [
            AdaptiveButton(
              label: l10n.signInConnectServer,
              onPressed: widget.onSignIn,
              expand: true,
            ),
          ],
        ),
      );
    }
    if (widget.unsupportedServerVersion case final version?) {
      return _scrolling(
        HealthMessage(
          icon: const AdaptiveIcon(
            materialIcon: Icons.sync,
            cupertinoIcon: CupertinoIcons.arrow_2_circlepath,
          ),
          title: l10n.healthServerTooOldTitle,
          message: l10n.healthServerTooOldMessage('$version'),
        ),
      );
    }
    final overview = _controller.overview;
    if (overview == null) {
      return _scrolling(
        HealthLoadState(error: _controller.error, onRetry: _controller.load),
      );
    }
    if (overview.isEmpty) {
      return RefreshIndicator.adaptive(
        onRefresh: _controller.load,
        child: _scrolling(
          HealthMessage(
            icon: const AdaptiveIcon(
              materialIcon: Icons.favorite_border,
              cupertinoIcon: CupertinoIcons.heart,
            ),
            title: l10n.healthEmptyTitle,
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final hasPane = constraints.maxWidth >= UIConstants.twoPaneMinWidth;
        final selected = hasPane
            ? _selected ??
                  overview.recoveryMetrics.firstOrNull ??
                  HealthMetric.weight
            : null;
        final cards = KeyedSubtree(
          key: _cardsKey,
          child: Builder(
            builder: (context) => _cards(context, overview, selected),
          ),
        );
        if (selected == null) return cards;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: UIConstants.listPaneWidth,
              child: ReadableWidthScope(child: cards),
            ),
            const PaneDivider(),
            Expanded(
              child: ReadableWidthScope(
                child: _metricScreen(selected, embedded: true),
              ),
            ),
          ],
        );
      },
    );
  }

  /// [child] in the middle of the screen, scrolling where it does not fit.
  static Widget _scrolling(Widget child) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: child,
      ),
    ),
  );

  Widget _cards(
    BuildContext context,
    HealthOverview overview,
    HealthMetric? selected,
  ) {
    return RefreshIndicator.adaptive(
      onRefresh: _controller.load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        // The first group's header brings the space above it.
        padding: readableContentPadding(context).copyWith(top: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_controller.error != null) const HealthRefreshNotice(),
            HealthOverviewCards(
              overview: overview,
              selected: selected,
              onOpen: selected == null
                  ? (metric) => unawaited(
                      adaptivePush<void>(context, (_) => _metricScreen(metric)),
                    )
                  : (metric) => setState(() => _selected = metric),
            ),
          ],
        ),
      ),
    );
  }
}
