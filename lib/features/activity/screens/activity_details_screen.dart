import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/services/platform/url_launcher_service.dart';
import 'package:endurain/core/utils/dialog_utils.dart';
import 'package:endurain/features/activity/controllers/local_activity_history_controller.dart';
import 'package:endurain/features/activity/models/gpx_route.dart';
import 'package:endurain/features/activity/models/local_activity_record.dart';
import 'package:endurain/features/activity/models/recording_lap.dart';
import 'package:endurain/features/activity/widgets/activity_details_laps.dart';
import 'package:endurain/features/activity/widgets/activity_details_summary.dart';
import 'package:endurain/features/activity/widgets/activity_route_map.dart';
import 'package:endurain/features/activity/widgets/local_activity_delete_dialog.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:endurain/shared/layout/readable_content.dart';
import 'package:endurain/shared/state/owned_controllers.dart';
import 'package:material_ui/material_ui.dart';

class ActivityDetailsScreen extends StatefulWidget {
  const ActivityDetailsScreen({
    super.key,
    required this.recordId,
    required this.urlLauncher,
    this.controller,
    this.createController,
    this.tileServerUrlProvider,
    this.tileAttributionProvider,
    this.embedded = false,
    this.onDeleted,
  }) : assert(
         controller != null || createController != null,
         'Pass a controller or a factory for one.',
       );

  final String recordId;

  /// Opens the route preview map's attribution link.
  final UrlLauncherService urlLauncher;

  /// The history screen's controller, so a record opened from there stays in
  /// sync with the list. Otherwise one is built with [createController] and
  /// owned by this screen.
  final LocalActivityHistoryController? controller;
  final LocalActivityHistoryController Function()? createController;

  /// Supplies the tile-server URL for the route preview map. When null, the map
  /// is not shown (e.g. in tests that do not exercise the map).
  final Future<String> Function()? tileServerUrlProvider;

  /// Resolves the attribution of a custom tile source; null for OpenStreetMap.
  final Future<String?> Function()? tileAttributionProvider;

  /// Whether this is the details pane beside the history list rather than a
  /// page of its own: it then has no navigation bar of its own.
  final bool embedded;

  /// Called once the record is deleted. When null, the page pops instead.
  final VoidCallback? onDeleted;

  @override
  State<ActivityDetailsScreen> createState() => _ActivityDetailsScreenState();
}

class _ActivityDetailsScreenState extends State<ActivityDetailsScreen>
    with OwnedControllers {
  late final LocalActivityHistoryController _controller;
  Future<_ActivityRouteMapData?>? _routeMapFuture;
  String? _routeMapKey;
  Future<List<RecordingLap>>? _lapsFuture;
  String? _lapsRecordId;
  Future<bool>? _hasFileFuture;
  LocalActivityRecord? _hasFileRecord;

  @override
  void initState() {
    super.initState();
    _controller = registerController(
      widget.controller,
      () => widget.createController!(),
    );
    if (widget.controller == null) {
      unawaited(_controller.loadRecord(widget.recordId));
    }
  }

  Future<void> _retry(LocalActivityRecord record) async {
    try {
      await _controller.retryUpload(record.id);
    } catch (error) {
      if (!mounted) {
        return;
      }
      await DialogUtils.showErrorDialog(context, error);
    }
  }

  /// Shares the activity file. [origin] is the tapped control's rect in global
  /// coordinates, which the share popover points at on a tablet or an
  /// unfolded foldable.
  Future<void> _export(LocalActivityRecord record, Rect origin) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _controller.exportActivityFile(
        record.id,
        subject: l10n.activityExportFileSubject,
        sharePositionOrigin: origin,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      await DialogUtils.showErrorDialog(context, error);
    }
  }

  Future<void> _delete(LocalActivityRecord record) async {
    final deleted = await confirmAndDeleteLocalActivity(
      context,
      _controller,
      record.id,
    );
    if (!mounted || !deleted) {
      return;
    }
    if (widget.onDeleted case final onDeleted?) {
      onDeleted();
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final body = AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final record = _controller.recordById(widget.recordId);
        if (_controller.isLoading && record == null) {
          return const Center(child: AdaptiveLoadingIndicator());
        }
        if (record == null) {
          return _DetailsMessage(message: l10n.activityHistoryDetailsMissing);
        }

        final details = [
          ActivityDetailsSummary(record: record, hasFile: _hasFileFor(record)),
          const SizedBox(height: UIConstants.paddingStandard),
          FutureBuilder<List<RecordingLap>>(
            future: _lapsFor(record),
            builder: (context, snapshot) => switch (snapshot.data) {
              final laps? when laps.isNotEmpty => Padding(
                padding: const EdgeInsets.only(
                  bottom: UIConstants.paddingStandard,
                ),
                child: ActivityDetailsLaps(
                  laps: laps,
                  activityType: record.activityType,
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          ),
          FutureBuilder<bool>(
            future: _hasFileFor(record),
            builder: (context, snapshot) {
              return _ActionsSection(
                record: record,
                isBusy: _controller.isBusy(record.id),
                onRetry:
                    record.uploadStatus == LocalActivityUploadStatus.uploaded
                    ? null
                    : () => _retry(record),
                onExport: (snapshot.data ?? false)
                    ? (origin) => _export(record, origin)
                    : null,
                onDelete: () => _delete(record),
              );
            },
          ),
        ];
        return FutureBuilder<_ActivityRouteMapData?>(
          future: _routeMapFor(record),
          builder: (context, snapshot) => LayoutBuilder(
            builder: (context, constraints) => _layout(
              context,
              width: constraints.maxWidth,
              routeMap: snapshot.data,
              details: details,
            ),
          ),
        );
      },
    );
    if (widget.embedded) {
      return body;
    }
    return AdaptiveScaffold(
      title: l10n.activityHistoryDetailsTitle,
      body: body,
    );
  }

  /// The route map above the details, or on a wide window the route map
  /// filling one column beside the details.
  Widget _layout(
    BuildContext context, {
    required double width,
    required _ActivityRouteMapData? routeMap,
    required List<Widget> details,
  }) {
    // As a pane, leave the route's primary scroll controller (status bar tap
    // to scroll to top, keyboard paging) to the history list: the controller
    // supports one scroll view at a time.
    final primary = widget.embedded ? false : null;
    if (routeMap == null || width < UIConstants.twoPaneMinWidth) {
      return ListView(
        primary: primary,
        padding: readableContentPadding(context),
        children: [
          if (routeMap != null)
            Padding(
              padding: const EdgeInsets.only(
                bottom: UIConstants.paddingStandard,
              ),
              child: _routeMap(routeMap),
            ),
          ...details,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(UIConstants.paddingStandard),
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  _routeMap(routeMap, height: constraints.maxHeight),
            ),
          ),
        ),
        SizedBox(
          width: UIConstants.listPaneWidth,
          child: ListView(
            primary: primary,
            padding: readableContentPaddingFor(UIConstants.listPaneWidth),
            children: details,
          ),
        ),
      ],
    );
  }

  Widget _routeMap(_ActivityRouteMapData data, {double? height}) {
    return ActivityRouteMap(
      route: data.route,
      tileServerUrl: data.tileServerUrl,
      tileAttribution: data.tileAttribution,
      urlLauncher: widget.urlLauncher,
      height: height ?? ActivityRouteMap.defaultHeight,
    );
  }

  /// Memoizes the route-map load per record so scrolling and controller
  /// notifications do not re-read and re-parse the file on every rebuild. The
  /// key includes the upload status so the map re-evaluates if the file is
  /// cleaned up after a successful upload.
  Future<_ActivityRouteMapData?> _routeMapFor(LocalActivityRecord record) {
    final key = '${record.id}:${record.uploadStatus.name}';
    if (_routeMapKey != key || _routeMapFuture == null) {
      _routeMapKey = key;
      _routeMapFuture = _loadRouteMap(record);
    }
    return _routeMapFuture!;
  }

  /// Memoizes the laps per record: they are stored once, when the recording
  /// is saved, so rebuilds need not read them again.
  Future<List<RecordingLap>> _lapsFor(LocalActivityRecord record) {
    if (_lapsRecordId != record.id || _lapsFuture == null) {
      _lapsRecordId = record.id;
      _lapsFuture = _controller.loadLaps(record);
    }
    return _lapsFuture!;
  }

  /// Whether the activity file is on the phone, looked up once each time
  /// [record] is read: it may be deleted after the upload.
  Future<bool> _hasFileFor(LocalActivityRecord record) {
    if (!identical(_hasFileRecord, record) || _hasFileFuture == null) {
      _hasFileRecord = record;
      _hasFileFuture = _controller.hasActivityFile(record);
    }
    return _hasFileFuture!;
  }

  Future<_ActivityRouteMapData?> _loadRouteMap(
    LocalActivityRecord record,
  ) async {
    final provider = widget.tileServerUrlProvider;
    if (provider == null) {
      return null;
    }
    final route = await _controller.loadRoute(record);
    if (route == null) {
      return null;
    }
    final tileServerUrl = await provider();
    final tileAttribution = await widget.tileAttributionProvider?.call();
    return _ActivityRouteMapData(
      route: route,
      tileServerUrl: tileServerUrl,
      tileAttribution: tileAttribution,
    );
  }
}

class _DetailsMessage extends StatelessWidget {
  const _DetailsMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.paddingStandard),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}

class _ActivityRouteMapData {
  const _ActivityRouteMapData({
    required this.route,
    required this.tileServerUrl,
    this.tileAttribution,
  });

  final GpxRoute route;
  final String tileServerUrl;
  final String? tileAttribution;
}

class _ActionsSection extends StatelessWidget {
  const _ActionsSection({
    required this.record,
    required this.isBusy,
    required this.onRetry,
    required this.onExport,
    required this.onDelete,
  });

  final LocalActivityRecord record;
  final bool isBusy;
  final VoidCallback? onRetry;

  /// Shares the activity file, given the export control's rect in global
  /// coordinates.
  final ValueChanged<Rect>? onExport;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AdaptiveListSection(
      header: l10n.activityHistoryActions,
      children: [
        if (isBusy)
          const Padding(
            padding: EdgeInsets.all(UIConstants.paddingStandard),
            child: Center(child: AdaptiveLoadingIndicator()),
          )
        else ...[
          if (onRetry != null)
            AdaptiveListTile(
              leading: const AdaptiveIcon(
                materialIcon: Icons.refresh,
                cupertinoIcon: CupertinoIcons.refresh,
              ),
              title: l10n.activityRetryUpload,
              onTap: onRetry,
            ),
          if (onExport case final onExport?)
            Builder(
              builder: (tileContext) => AdaptiveListTile(
                leading: const AdaptiveIcon(
                  materialIcon: Icons.ios_share,
                  cupertinoIcon: CupertinoIcons.share,
                ),
                title: l10n.activityExportFile,
                onTap: () => onExport(_globalRectOf(tileContext)),
              ),
            ),
          AdaptiveListTile(
            leading: const AdaptiveIcon(
              materialIcon: Icons.delete_outline,
              cupertinoIcon: CupertinoIcons.delete,
            ),
            title: l10n.activityDeleteLocal,
            destructive: true,
            onTap: onDelete,
          ),
        ],
      ],
    );
  }
}

/// The rect [context]'s widget occupies, in global coordinates.
Rect _globalRectOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}
