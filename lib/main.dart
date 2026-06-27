import 'package:flutter/material.dart';
import 'package:flutter_notification_listener/flutter_notification_listener.dart';

void main() => runApp(const QuietBoxApp());

class QuietBoxApp extends StatelessWidget {
  const QuietBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0E15),
        primaryColor: Colors.white,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  List<NotificationEvent> messages = [];
  List<String> keywords = ['guruh', 'dars', 'vazifa', 'sat', 'ielts'];
  bool isFocusMode = true;

  @override
  void initState() {
    super.initState();
    initListener();
  }

  void initListener() async {
    await NotificationsListener.initialize();
    NotificationsListener.receivePort?.listen((m) {
      if (m is NotificationEvent) setState(() => messages.insert(0, m));
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      InboxScreen(messages: messages, keywords: keywords, isFocus: isFocusMode),
      FiltersScreen(keywords: keywords, onUpdate: (k) => setState(() => keywords = k)),
      SettingsScreen(isFocus: isFocusMode, onToggle: (v) => setState(() => isFocusMode = v), onClear: () => setState(() => messages.clear())),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF0D0E15),
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.mail), label: 'Inbox'),
          BottomNavigationBarItem(icon: Icon(Icons.filter_list), label: 'Filters'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class InboxScreen extends StatelessWidget {
  final List<NotificationEvent> messages;
  final List<String> keywords;
  final bool isFocus;

  const InboxScreen({super.key, required this.messages, required this.keywords, required this.isFocus});

  @override
  Widget build(BuildContext context) {
    final filtered = isFocus 
        ? messages.where((m) => keywords.any((k) => (m.text ?? "").toLowerCase().contains(k))).toList() 
        : messages;

    return SafeArea(
      child: Column(
        children: [
          const Padding(padding: EdgeInsets.all(20), child: Text("Quiet Box", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF1D1F2A), borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  title: Text(filtered[i].title ?? "No Title", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(filtered[i].text ?? "No Content"),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FiltersScreen extends StatefulWidget {
  final List<String> keywords;
  final Function(List<String>) onUpdate;
  const FiltersScreen({super.key, required this.keywords, required this.onUpdate});

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Filters")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _controller, decoration: InputDecoration(hintText: "Add keyword...", suffixIcon: IconButton(icon: const Icon(Icons.add), onPressed: () {
              widget.onUpdate([...widget.keywords, _controller.text]);
              _controller.clear();
            }))),
            const SizedBox(height: 20),
            Wrap(spacing: 10, children: widget.keywords.map((k) => Chip(label: Text(k), onDeleted: () => widget.onUpdate(widget.keywords.where((i) => i != k).toList()))).toList()),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final bool isFocus;
  final Function(bool) onToggle;
  final VoidCallback onClear;
  const SettingsScreen({super.key, required this.isFocus, required this.onToggle, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Column(
        children: [
          SwitchListTile(title: const Text("Focus Mode"), value: isFocus, onChanged: onToggle),
          ListTile(leading: const Icon(Icons.delete, color: Colors.red), title: const Text("Clear All"), onTap: onClear),
        ],
      ),
    );
  }
}