import 'package:dr_ai/view/screen/chat/chat_screen.dart';
import 'package:dr_ai/view/screen/report_analyzer/report_analyzer_screen.dart';
import 'package:flutter/material.dart';

class AiAssistantScreen extends StatelessWidget {
  final int initialIndex;

  const AiAssistantScreen({super.key, this.initialIndex = 0});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialIndex.clamp(0, 1),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dr AI Assistant'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.chat_bubble_outline_rounded), text: 'Chatbot'),
              Tab(icon: Icon(Icons.picture_as_pdf_rounded), text: 'Report Analyzer'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ChatScreen(embedded: true, showAppBar: false),
            ReportAnalyzerScreen(embedded: true, showAppBar: false),
          ],
        ),
      ),
    );
  }
}
