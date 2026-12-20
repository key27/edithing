import 'package:flutter/material.dart';
import 'package:window_manager/legacy.dart';
import 'app_logo.dart';

class MacosTitleBar extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onNewTab;
  final VoidCallback onOpenFile;
  final VoidCallback onSaveFile;
  final VoidCallback onSaveAsFile;
  final String currentEncoding;
  final ValueChanged<String> onSelectEncoding;

  const MacosTitleBar({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
    required this.onNewTab,
    required this.onOpenFile,
    required this.onSaveFile,
    required this.onSaveAsFile,
    required this.currentEncoding,
    required this.onSelectEncoding,
  });

  @override
  Widget build(BuildContext context) {
    return DragToMoveArea(
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0x20000000) : const Color(0x25FFFFFF),
          border: Border(
            bottom: BorderSide(
              color: isDark ? const Color(0x1AFFFFFF) : const Color(0x40FFFFFF),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // Real macOS Traffic light window controls
            Row(
              children: [
                _trafficDot(
                  color: const Color(0xFFE54D42),
                  tooltip: 'Close Window',
                  onTap: () => windowManager.close(),
                ),
                const SizedBox(width: 8),
                _trafficDot(
                  color: const Color(0xFFF0B429),
                  tooltip: 'Minimize Window',
                  onTap: () => windowManager.minimize(),
                ),
                const SizedBox(width: 8),
                _trafficDot(
                  color: const Color(0xFF25D366),
                  tooltip: 'Maximize Window',
                  onTap: () async {
                    if (await windowManager.isMaximized()) {
                      windowManager.unmaximize();
                    } else {
                      windowManager.maximize();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(width: 18),

            // Logo Pencil over Keyboard & App Name "edithing by RNF"
            Row(
              children: [
                PencilKeyboardLogo(size: 20, isDark: isDark),
                const SizedBox(width: 8),
                Text(
                  'edithing',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    letterSpacing: 0.4,
                    color: isDark ? Colors.white : const Color(0xFF1E1E2E),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0x3389B4FA)
                        : const Color(0x221E66F5),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isDark
                          ? const Color(0x6689B4FA)
                          : const Color(0x441E66F5),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    'by RNF',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? const Color(0xFF89B4FA) : const Color(0xFF1E66F5),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(width: 20),

            // Action buttons in liquid glass pills
            _actionPill(
              icon: Icons.add_rounded,
              label: 'New',
              tooltip: 'New Tab (Ctrl+T)',
              isDark: isDark,
              onPressed: onNewTab,
            ),
            const SizedBox(width: 6),
            _actionPill(
              icon: Icons.folder_open_rounded,
              label: 'Open',
              tooltip: 'Open File (Ctrl+O)',
              isDark: isDark,
              onPressed: onOpenFile,
            ),
            const SizedBox(width: 6),
            _actionPill(
              icon: Icons.save_rounded,
              label: 'Save',
              tooltip: 'Save File (Ctrl+S)',
              isDark: isDark,
              onPressed: onSaveFile,
            ),
            const SizedBox(width: 6),
            _actionPill(
              icon: Icons.save_as_rounded,
              label: 'Save As',
              tooltip: 'Save As (Ctrl+Shift+S)',
              isDark: isDark,
              onPressed: onSaveAsFile,
            ),

            const Spacer(),

            // Encoding selector pill
            PopupMenuButton<String>(
              tooltip: 'Change Encoding',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0x28FFFFFF) : const Color(0x44FFFFFF),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? const Color(0x33FFFFFF) : const Color(0x66FFFFFF),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.code_rounded,
                      size: 14,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      currentEncoding,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF1E1E2E),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 14,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ],
                ),
              ),
              onSelected: onSelectEncoding,
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'UTF-8', child: Text('UTF-8')),
                PopupMenuItem(value: 'UTF-8 with BOM', child: Text('UTF-8 with BOM')),
                PopupMenuItem(value: 'UTF-16 LE', child: Text('UTF-16 LE')),
                PopupMenuItem(value: 'UTF-16 BE', child: Text('UTF-16 BE')),
                PopupMenuItem(value: 'ANSI (Windows-1252)', child: Text('ANSI (Windows-1252)')),
              ],
            ),

            const SizedBox(width: 10),

            // Dark / Light Theme Toggle Button
            IconButton(
              icon: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                size: 18,
                color: isDark ? const Color(0xFFF9E2AF) : const Color(0xFF585B70),
              ),
              tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              onPressed: onToggleTheme,
            ),
          ],
        ),
      ),
    );
  }

  Widget _trafficDot({
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 4,
                spreadRadius: 0.5,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionPill({
    required IconData icon,
    required String label,
    required String tooltip,
    required bool isDark,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? const Color(0x20FFFFFF) : const Color(0x35FFFFFF),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark ? const Color(0x28FFFFFF) : const Color(0x55FFFFFF),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isDark ? const Color(0xFFCDD6F4) : const Color(0xFF313244),
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: isDark ? const Color(0xFFCDD6F4) : const Color(0xFF313244),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
