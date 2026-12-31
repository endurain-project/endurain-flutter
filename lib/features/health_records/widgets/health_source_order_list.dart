import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:endurain/features/health_records/models/health_data_source.dart';
import 'package:endurain/features/health_records/widgets/health_source_label.dart';
import 'package:endurain/l10n/app_localizations.dart';
import 'package:endurain/shared/adaptive/adaptive.dart';
import 'package:material_ui/material_ui.dart';

/// The sources in order, to drag into another one. Screen readers get the
/// moves as actions of each row.
class HealthSourceOrderList extends StatelessWidget {
  const HealthSourceOrderList({
    super.key,
    required this.sources,
    required this.onMove,
  });

  final List<HealthDataSource> sources;

  /// Moves the source at one place to another of the list without it.
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdaptiveListSection(
      children: [
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, _, _) =>
              Material(elevation: UIConstants.elevationTransient, child: child),
          itemCount: sources.length,
          onReorderItem: onMove,
          itemBuilder: (context, index) => ReorderableDelayedDragStartListener(
            key: ValueKey(sources[index].id),
            index: index,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AdaptiveListTile(
                  title: '${index + 1}. ${sources[index].localizedLabel(l10n)}',
                  trailing: ReorderableDragStartListener(
                    index: index,
                    child: const ExcludeSemantics(
                      child: Padding(
                        padding: EdgeInsets.all(UIConstants.paddingCompact),
                        child: Icon(Icons.drag_handle),
                      ),
                    ),
                  ),
                ),
                if (PlatformUtils.isApplePlatform && index < sources.length - 1)
                  const Divider(height: 0, indent: UIConstants.paddingStandard),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
