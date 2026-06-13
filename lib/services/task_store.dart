import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

/// タスクの一覧をまとめて管理する場所。
/// ChangeNotifier を継承しているので、変更があると画面が自動で更新される。
/// アプリ全体で1つだけ使う（TaskStore.instance）。
class TaskStore extends ChangeNotifier {
  TaskStore._();
  static final TaskStore instance = TaskStore._();

  final List<Task> _tasks = [];

  /// 外部からは読み取り専用で渡す（直接書き換えさせない）。
  List<Task> get tasks => List.unmodifiable(_tasks);

  static const String _storageKey = 'tasks_v1';

  /// アプリ起動時に呼ぶ。保存済みデータがあれば読み込み、なければサンプルを用意する。
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) {
      _seedSampleTasks();
      await save();
    } else {
      final list = jsonDecode(raw) as List<dynamic>;
      _tasks
        ..clear()
        ..addAll(
          list.map((e) => Task.fromJson(e as Map<String, dynamic>)),
        );
    }
    notifyListeners();
  }

  /// 現在のタスク一覧を端末に保存する。
  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString(_storageKey, raw);
  }

  /// タスクを追加する。dueDate を指定すると期日付きで登録される。
  void addTask(String title, {DateTime? dueDate}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _tasks.add(Task(title: trimmed, dueDate: dueDate));
    notifyListeners();
    save();
  }

  /// 完了 / 未完了を切り替える。
  void toggle(Task task) {
    task.done = !task.done;
    notifyListeners();
    save();
  }

  /// タスクを削除する。
  void remove(Task task) {
    _tasks.remove(task);
    notifyListeners();
    save();
  }

  /// 指定した年・月のうち、期日が設定されたタスクがある「日」の集合を返す。
  /// カレンダー上の点（ドット）表示に使う。
  Set<int> taskDaysFor(int year, int month) {
    return _tasks
        .where((t) =>
            t.dueDate != null &&
            t.dueDate!.year == year &&
            t.dueDate!.month == month)
        .map((t) => t.dueDate!.day)
        .toSet();
  }

  /// 初回起動時に入れておくサンプルのタスク。
  void _seedSampleTasks() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _tasks.addAll([
      Task(title: '牛乳とパンを買う', dueDate: today),
      Task(title: 'ジムに行く', done: true, dueDate: today),
      Task(title: '歯医者の予約を取る', dueDate: today.add(const Duration(days: 2))),
      Task(title: 'レポートを提出する', dueDate: today.add(const Duration(days: 7))),
      Task(title: '友達に電話する'),
    ]);
  }
}
