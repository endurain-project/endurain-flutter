import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:endurain/core/constants/ui_constants.dart';
import 'package:endurain/core/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

class AdaptiveTab {
  const AdaptiveTab({
    required this.routeName,
    required this.label,
    required this.materialIcon,
    required this.cupertinoIcon,
    required this.builder,
  });

  final String routeName;
  final String label;
  final IconData materialIcon;
  final IconData cupertinoIcon;
  final WidgetBuilder builder;
}

class AdaptiveBottomNavigation extends StatefulWidget {
  const AdaptiveBottomNavigation({
    super.key,
    required this.tabs,
    this.onTabChanged,
  });

  final List<AdaptiveTab> tabs;

  /// Called with the [AdaptiveTab.routeName] of a newly selected tab.
  final ValueChanged<String>? onTabChanged;

  @override
  State<AdaptiveBottomNavigation> createState() =>
      _AdaptiveBottomNavigationState();
}

class _AdaptiveBottomNavigationState extends State<AdaptiveBottomNavigation> {
  int _currentIndex = 0;

  /// The tabs opened so far. A tab is built when it is first opened and kept
  /// from then on, as CupertinoTabScaffold does, so what a tab loads waits
  /// until someone looks at it.
  late final Set<String> _openedTabs = {widget.tabs[_currentIndex].routeName};

  void _select(int index) {
    if (index == _currentIndex) {
      return;
    }
    setState(() {
      _currentIndex = index;
      _openedTabs.add(widget.tabs[index].routeName);
    });
    widget.onTabChanged?.call(widget.tabs[index].routeName);
  }

  @override
  Widget build(BuildContext context) {
    if (PlatformUtils.isApplePlatform) {
      return CupertinoTabScaffold(
        tabBar: CupertinoTabBar(
          height: UIConstants.tabBarHeight,
          // The scaffold switches tabs itself and then calls this.
          onTap: _select,
          items: [
            for (final tab in widget.tabs)
              BottomNavigationBarItem(
                icon: Padding(
                  padding: const EdgeInsets.only(top: UIConstants.paddingSmall),
                  child: Icon(tab.cupertinoIcon),
                ),
                label: tab.label,
              ),
          ],
        ),
        tabBuilder: (context, index) {
          return CupertinoTabView(
            builder: (context) => widget.tabs[index].builder(context),
          );
        },
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (final (index, tab) in widget.tabs.indexed)
            // Pauses the animations of a hidden tab and tells it that it is
            // hidden, as CupertinoTabScaffold does.
            TickerMode(
              key: PageStorageKey(tab.routeName),
              enabled: index == _currentIndex,
              child: _openedTabs.contains(tab.routeName)
                  ? tab.builder(context)
                  : const SizedBox.shrink(),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _select,
        items: [
          for (final tab in widget.tabs)
            BottomNavigationBarItem(
              icon: Icon(tab.materialIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
