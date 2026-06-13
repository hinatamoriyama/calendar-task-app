import 'package:flutter/material.dart';
import 'services/task_store.dart';
import 'pages/calendar_page.dart';
import 'pages/tasks_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'カレンダー & タスク',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // アプリのテーマ色（プロトタイプと同じ青）。明暗どちらにも自動対応する。
        colorSchemeSeed: const Color(0xFF185FA5),
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF185FA5),
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
    );
  }
}

/// アプリの土台。画面下のタブでカレンダーとタスクを切り替える。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0; // 0 = カレンダー, 1 = タスク

  @override
  void initState() {
    super.initState();
    // 起動時に保存済みのタスクを読み込む。
    TaskStore.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    const titles = ['カレンダー', 'タスク'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_index]),
        centerTitle: false,
      ),
      // IndexedStack を使うと、タブを切り替えても各画面の状態が保たれる。
      body: IndexedStack(
        index: _index,
        children: const [CalendarPage(), TasksPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'カレンダー',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'タスク',
          ),
        ],
      ),
    );
  }
}
