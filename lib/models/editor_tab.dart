import 'package:flutter/material.dart';

class EditorTab {
  final String id;
  String? filePath;
  String title;
  bool isModified;
  String encoding;
  final TextEditingController controller;
  final FocusNode focusNode;

  EditorTab({
    required this.id,
    this.filePath,
    required this.title,
    String initialContent = '',
    this.isModified = false,
    this.encoding = 'UTF-8',
  })  : controller = TextEditingController(text: initialContent),
        focusNode = FocusNode();

  String get displayTitle => isModified ? '$title *' : title;

  void markAsSaved({required String path, required String newEncoding}) {
    filePath = path;
    title = path.split(RegExp(r'[/\\]')).last;
    encoding = newEncoding;
    isModified = false;
  }

  void dispose() {
    controller.dispose();
    focusNode.dispose();
  }
}
