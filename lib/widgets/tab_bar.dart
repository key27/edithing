import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/editor_tab.dart';

class NotepadTabBar extends StatelessWidget {
  final List<EditorTab> tabs;
  final EditorTab activeTab;
  final ValueChanged<EditorTab> onSelectTab;
  final ValueChanged<EditorTab> onCloseTab;
  final VoidCallback onNewTab;
  final ReorderCallback onReorderTabs;
  final bool isDark;

  const NotepadTabBar({
    super.key,
    required this.tabs,
    required this.activeTab,
    required this.onSelectTab,
    required this.onCloseTab,
    required this.onNewTab,
    required this.onReorderTabs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0x18000000) : const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              buildDefaultDragHandles: false,
              itemCount: tabs.length,
              onReorder: onReorderTabs,
              itemBuilder: (context, index) {
                final tab = tabs[index];
                final isActive = tab.id == activeTab.id;

                final activeBg = isDark
                    ? const Color(0x40313244)
                    : const Color(0x90FFFFFF);

                final inactiveBg = isDark
                    ? const Color(0x10FFFFFF)
                    : const Color(0x20FFFFFF);

                final activeBorder = isDark
                    ? const Color(0x8089B4FA)
                    : const Color(0x901E66F5);

                final inactiveBorder = isDark
                    ? const Color(0x1AFFFFFF)
                    : const Color(0x40FFFFFF);

                return ReorderableDragStartListener(
                  key: ValueKey(tab.id),
                  index: index,
                  child: Listener(
                    onPointerDown: (event) {
                      // Middle-click to close tab
                      if (event.buttons == kMiddleMouseButton) {
                        onCloseTab(tab);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6.0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => onSelectTab(tab),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: 34,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isActive ? activeBg : inactiveBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isActive ? activeBorder : inactiveBorder,
                              width: isActive ? 1.4 : 0.8,
                            ),
                            boxShadow: isActive
                                ? [
                                    BoxShadow(
                                      color: isDark
                                          ? const Color(0x4089B4FA)
                                          : const Color(0x251E66F5),
                                      blurRadius: 8,
                                      spreadRadius: 0,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Modified / File Icon
                              Icon(
                                tab.isModified
                                    ? Icons.fiber_manual_record
                                    : Icons.description_outlined,
                                size: 13,
                                color: tab.isModified
                                    ? (isDark
                                        ? const Color(0xFFFAB387)
                                        : const Color(0xFFFE640B))
                                    : (isActive
                                        ? (isDark
                                            ? const Color(0xFF89B4FA)
                                            : const Color(0xFF1E66F5))
                                        : (isDark
                                            ? const Color(0xFFA6ADC8)
                                            : const Color(0xFF585B70))),
                              ),
                              const SizedBox(width: 6),
                              // Title
                              Text(
                                tab.displayTitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isActive
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: isActive
                                      ? (isDark
                                          ? const Color(0xFFCDD6F4)
                                          : const Color(0xFF1E1E2E))
                                      : (isDark
                                          ? const Color(0xFFA6ADC8)
                                          : const Color(0xFF4C4F69)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Close button
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => onCloseTab(tab),
                                child: Padding(
                                  padding: const EdgeInsets.all(2.0),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 13,
                                    color: isDark
                                        ? const Color(0xFFA6ADC8)
                                        : const Color(0xFF6C6F85),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // New Tab button
          IconButton(
            icon: Icon(
              Icons.add_rounded,
              size: 18,
              color: isDark ? const Color(0xFFCDD6F4) : const Color(0xFF4C4F69),
            ),
            tooltip: 'New Tab (Ctrl+T)',
            onPressed: onNewTab,
          ),
        ],
      ),
    );
  }
}
