import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:window_manager/legacy.dart';

import 'models/editor_tab.dart';
import 'src/rust/api/analyzer.dart';
import 'src/rust/api/file_ops.dart';
import 'src/rust/frb_generated.dart';
import 'widgets/liquid_glass.dart';
import 'widgets/macos_titlebar.dart';
import 'widgets/tab_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(1200, 780),
    minimumSize: Size(600, 400),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const NotepadRsApp());
}

class NotepadRsApp extends StatefulWidget {
  const NotepadRsApp({super.key});

  @override
  State<NotepadRsApp> createState() => _NotepadRsAppState();
}

class _NotepadRsAppState extends State<NotepadRsApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'edithing by RNF',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E66F5),
          brightness: Brightness.light,
        ),
        fontFamily: 'Segoe UI',
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF89B4FA),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Segoe UI',
        useMaterial3: true,
      ),
      home: NotepadMainScreen(
        onToggleTheme: _toggleTheme,
        isDark: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

class NotepadMainScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const NotepadMainScreen({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<NotepadMainScreen> createState() => _NotepadMainScreenState();
}

class _NotepadMainScreenState extends State<NotepadMainScreen> {
  final List<EditorTab> _tabs = [];
  late EditorTab _activeTab;
  int _tabCounter = 1;
  String _statusMessage = 'Ready';
  final ScrollController _lineNumScrollController = ScrollController();
  final ScrollController _textScrollController = ScrollController();
  List<Diagnostic> _diagnostics = [];
  bool _showDiagnosticsPanel = false;

  @override
  void initState() {
    super.initState();
    _createNewTab();

    // Synchronize editor text scroll with line numbers scroll
    _textScrollController.addListener(() {
      if (_lineNumScrollController.hasClients &&
          _lineNumScrollController.offset != _textScrollController.offset) {
        _lineNumScrollController.jumpTo(_textScrollController.offset);
      }
    });
  }

  void _runAnalyzer() {
    try {
      final path = _activeTab.filePath ?? '';
      final ext = path.contains('.') ? path.split('.').last : 'txt';
      final results = analyzeCode(
        content: _activeTab.controller.text,
        fileExt: ext,
      );
      if (mounted) {
        setState(() {
          _diagnostics = results;
        });
      }
    } catch (e) {
      // Ignore
    }
  }

  void _createNewTab({
    String? title,
    String? path,
    String content = '',
    String encoding = 'UTF-8',
  }) {
    final tabId = 'tab_${DateTime.now().millisecondsSinceEpoch}_$_tabCounter';
    final tabTitle = title ?? 'new $_tabCounter';
    _tabCounter++;

    final newTab = EditorTab(
      id: tabId,
      filePath: path,
      title: tabTitle,
      initialContent: content,
      encoding: encoding,
      isModified: false,
    );

    newTab.controller.addListener(() {
      if (!newTab.isModified && newTab.controller.text != content) {
        setState(() {
          newTab.isModified = true;
        });
      } else {
        setState(() {}); // Rebuild for line/char count
      }
      _runAnalyzer();
    });

    setState(() {
      _tabs.add(newTab);
      _activeTab = newTab;
    });

    Future.microtask(() {
      newTab.focusNode.requestFocus();
      _runAnalyzer();
    });
  }

  void _closeTab(EditorTab tab) {
    if (_tabs.length == 1) {
      _tabs.first.dispose();
      _tabs.clear();
      _createNewTab();
      return;
    }

    final index = _tabs.indexOf(tab);
    tab.dispose();
    setState(() {
      _tabs.removeAt(index);
      if (_activeTab.id == tab.id) {
        final newIndex = index >= _tabs.length ? _tabs.length - 1 : index;
        _activeTab = _tabs[newIndex];
      }
    });
  }

  Future<void> _openFile() async {
    const XTypeGroup typeGroup = XTypeGroup(
      label: 'Text Documents',
      extensions: <String>[
        'txt', 'md', 'json', 'rs', 'dart', 'xml', 'html', 'css', 'js', 'py', 'cpp', 'h', 'c', 'log'
      ],
    );

    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);
    if (file == null) return;

    final String filePath = file.path;
    final FileResult result = readFileContent(path: filePath);

    if (!result.success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to read file: ${result.errorMessage}')),
        );
      }
      return;
    }

    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    _createNewTab(
      title: fileName,
      path: filePath,
      content: result.content,
      encoding: result.encoding,
    );

    setState(() {
      _statusMessage = 'Opened: $filePath (${result.encoding})';
    });
  }

  Future<void> _saveFile({bool saveAs = false}) async {
    String? path = _activeTab.filePath;

    if (saveAs || path == null) {
      final FileSaveLocation? location = await getSaveLocation(
        suggestedName: _activeTab.title.replaceAll(' *', ''),
      );
      if (location == null) return;
      path = location.path;
    }

    final FileResult result = saveFileContent(
      path: path,
      content: _activeTab.controller.text,
      encoding: _activeTab.encoding,
    );

    if (!result.success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save file: ${result.errorMessage}')),
        );
      }
      return;
    }

    setState(() {
      _activeTab.markAsSaved(path: path!, newEncoding: result.encoding);
      _statusMessage = 'Saved: $path';
    });
  }

  void _onReorderTabs(int oldIndex, int newIndex) {
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _tabs.removeAt(oldIndex);
      _tabs.insert(newIndex, item);
    });
  }

  @override
  void dispose() {
    _lineNumScrollController.dispose();
    _textScrollController.dispose();
    for (final tab in _tabs) {
      tab.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final text = _activeTab.controller.text;
    final lines = text.split('\n');
    final lineCount = lines.length;
    final charCount = text.length;

    // Liquid Glass background gradient (macOS Sequoia inspired)
    final bgGradient = isDark
        ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F0F1A),
              Color(0xFF181825),
              Color(0xFF1E1E2E),
              Color(0xFF2B183B),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE2EAFC),
              Color(0xFFEDF2F7),
              Color(0xFFF3E8FF),
              Color(0xFFE0F2FE),
            ],
          );

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): _openFile,
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => _saveFile(saveAs: false),
        const SingleActivator(LogicalKeyboardKey.keyS, control: true, shift: true): () => _saveFile(saveAs: true),
        const SingleActivator(LogicalKeyboardKey.keyT, control: true): _createNewTab,
        const SingleActivator(LogicalKeyboardKey.keyW, control: true): () => _closeTab(_activeTab),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              decoration: BoxDecoration(gradient: bgGradient),
              child: Column(
                children: [
                  // macOS Glass Titlebar (Window Drag Area & Traffic Light Controls)
                  MacosTitleBar(
                    isDark: isDark,
                    onToggleTheme: widget.onToggleTheme,
                    onNewTab: _createNewTab,
                    onOpenFile: _openFile,
                    onSaveFile: () => _saveFile(saveAs: false),
                    onSaveAsFile: () => _saveFile(saveAs: true),
                    currentEncoding: _activeTab.encoding,
                    onSelectEncoding: (enc) {
                      setState(() {
                        _activeTab.encoding = enc;
                        _activeTab.isModified = true;
                      });
                    },
                  ),

                  const SizedBox(height: 6),

                  // Liquid Glass Tab Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: NotepadTabBar(
                      tabs: _tabs,
                      activeTab: _activeTab,
                      onSelectTab: (tab) {
                        setState(() {
                          _activeTab = tab;
                        });
                        tab.focusNode.requestFocus();
                        _runAnalyzer();
                      },
                      onCloseTab: _closeTab,
                      onNewTab: _createNewTab,
                      onReorderTabs: _onReorderTabs,
                      isDark: isDark,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Liquid Glass Editor Area with Line Numbers Gutter
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: LiquidGlassContainer(
                        isDark: isDark,
                        borderRadius: 14.0,
                        blurSigma: 16.0,
                        padding: const EdgeInsets.all(0),
                        child: Row(
                          children: [
                            // Line numbers gutter
                            Container(
                              width: 44,
                              padding: const EdgeInsets.only(top: 12, right: 8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0x18000000)
                                    : const Color(0x20FFFFFF),
                                border: Border(
                                  right: BorderSide(
                                    color: isDark
                                        ? const Color(0x1AFFFFFF)
                                        : const Color(0x33FFFFFF),
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: ListView.builder(
                                controller: _lineNumScrollController,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: lineCount,
                                itemBuilder: (context, index) {
                                  return Text(
                                    '${index + 1}',
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontFamily: 'Consolas',
                                      fontSize: 13,
                                      height: 1.4,
                                      color: isDark
                                          ? const Color(0x80CDD6F4)
                                          : const Color(0x804C4F69),
                                    ),
                                  );
                                },
                              ),
                            ),

                            // Main Text Editor Area
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: TextField(
                                  controller: _activeTab.controller,
                                  focusNode: _activeTab.focusNode,
                                  scrollController: _textScrollController,
                                  maxLines: null,
                                  expands: true,
                                  keyboardType: TextInputType.multiline,
                                  style: TextStyle(
                                    fontFamily: 'Consolas',
                                    fontSize: 13.5,
                                    height: 1.4,
                                    color: isDark
                                        ? const Color(0xFFCDD6F4)
                                        : const Color(0xFF1E1E2E),
                                  ),
                                  cursorColor: isDark
                                      ? const Color(0xFF89B4FA)
                                      : const Color(0xFF1E66F5),
                                  cursorWidth: 2.0,
                                  decoration: InputDecoration(
                                    contentPadding: const EdgeInsets.symmetric(
                                        vertical: 12, horizontal: 4),
                                    border: InputBorder.none,
                                    hintText: 'Type your text or code here...',
                                    hintStyle: TextStyle(
                                      color: isDark
                                          ? const Color(0x40CDD6F4)
                                          : const Color(0x404C4F69),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  if (_showDiagnosticsPanel) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: LiquidGlassContainer(
                        isDark: isDark,
                        borderRadius: 12.0,
                        blurSigma: 12.0,
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          height: 130,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.rule_rounded, size: 15, color: isDark ? const Color(0xFF89B4FA) : const Color(0xFF1E66F5)),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Code Analyzer & Typo Tracker (${_diagnostics.length} issues)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isDark ? const Color(0xFFCDD6F4) : const Color(0xFF313244),
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 14),
                                    onPressed: () => setState(() => _showDiagnosticsPanel = false),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: _diagnostics.isEmpty
                                    ? Center(
                                        child: Text(
                                          'No issues found. Clean code!',
                                          style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFFA6ADC8) : const Color(0xFF585B70)),
                                        ),
                                      )
                                    : ListView.builder(
                                        itemCount: _diagnostics.length,
                                        itemBuilder: (context, index) {
                                          final d = _diagnostics[index];
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 3),
                                            child: Row(
                                              children: [
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                                  decoration: BoxDecoration(
                                                    color: d.diagnosticType == 'Typo'
                                                        ? (isDark ? const Color(0x33FAB387) : const Color(0x33FE640B))
                                                        : (isDark ? const Color(0x3389B4FA) : const Color(0x331E66F5)),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: Text(
                                                    '${d.diagnosticType} [L${d.line}:C${d.column}]',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.w500,
                                                      color: d.diagnosticType == 'Typo'
                                                          ? (isDark ? const Color(0xFFFAB387) : const Color(0xFFFE640B))
                                                          : (isDark ? const Color(0xFF89B4FA) : const Color(0xFF1E66F5)),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    d.message,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: isDark ? const Color(0xFFA6ADC8) : const Color(0xFF4C4F69),
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (d.suggestion != null) ...[
                                                  const SizedBox(width: 8),
                                                  OutlinedButton(
                                                    style: OutlinedButton.styleFrom(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                                      minimumSize: const Size(0, 24),
                                                      side: BorderSide(color: isDark ? const Color(0x4089B4FA) : const Color(0x401E66F5)),
                                                    ),
                                                    onPressed: () {
                                                      setState(() {
                                                        _statusMessage = 'Suggestion (${d.diagnosticType}): ${d.suggestion}';
                                                      });
                                                    },
                                                    child: Text(
                                                      'Fix: ${d.suggestion}',
                                                      style: TextStyle(fontSize: 10, color: isDark ? const Color(0xFF89B4FA) : const Color(0xFF1E66F5)),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),

                  // Liquid Glass Status Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                    child: Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0x20000000)
                            : const Color(0x30FFFFFF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isDark
                              ? const Color(0x1AFFFFFF)
                              : const Color(0x40FFFFFF),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 13,
                            color: isDark
                                ? const Color(0xFFA6ADC8)
                                : const Color(0xFF585B70),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _statusMessage,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? const Color(0xFFA6ADC8)
                                    : const Color(0xFF585B70),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _showDiagnosticsPanel = !_showDiagnosticsPanel;
                              });
                            },
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: _diagnostics.isNotEmpty
                                    ? (isDark
                                        ? const Color(0x33FAB387)
                                        : const Color(0x33FE640B))
                                    : (isDark
                                        ? const Color(0x25FFFFFF)
                                        : const Color(0x44FFFFFF)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '🔍 Issues: ${_diagnostics.length}  |  Lines: $lineCount  |  Length: $charCount  |  ${_activeTab.encoding}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: _diagnostics.isNotEmpty
                                      ? (isDark
                                          ? const Color(0xFFFAB387)
                                          : const Color(0xFFFE640B))
                                      : (isDark
                                          ? const Color(0xFFCDD6F4)
                                          : const Color(0xFF313244)),
                                ),
                              ),
                            ),
                          ),
                        ],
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
  }
}
