import 'package:flutter/material.dart';
import '../services/task_store.dart';

/// タスクのチェックリスト画面。
/// ・上の入力欄から追加
/// ・行をタップで完了 / 未完了を切り替え（完了は取り消し線）
/// ・左へスワイプで削除
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final TextEditingController _controller = TextEditingController();

  void _add() {
    TaskStore.instance.addTask(_controller.text);
    _controller.clear();
  }

  /// 期日を「今日 / 明日 / M/D」の形にして返す。
  String _formatDate(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(d.year, d.month, d.day);
    final diff = date.difference(today).inDays;
    if (diff == 0) return '今日';
    if (diff == 1) return '明日';
    return '${d.month}/${d.day}';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // 追加用の入力欄
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: '新しいタスクを追加',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _add(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _add,
                icon: const Icon(Icons.add),
                tooltip: '追加',
              ),
            ],
          ),
          const SizedBox(height: 8),
          // タスク一覧
          Expanded(
            child: ListenableBuilder(
              listenable: TaskStore.instance,
              builder: (context, _) {
                final tasks = TaskStore.instance.tasks;
                if (tasks.isEmpty) {
                  return Center(
                    child: Text(
                      'タスクはありません',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  );
                }
                return ListView.separated(
                  itemCount: tasks.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final task = tasks[i];
                    return Dismissible(
                      key: ObjectKey(task),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: scheme.errorContainer,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: Icon(
                          Icons.delete_outline,
                          color: scheme.onErrorContainer,
                        ),
                      ),
                      onDismissed: (_) => TaskStore.instance.remove(task),
                      child: ListTile(
                        onTap: () => TaskStore.instance.toggle(task),
                        leading: Icon(
                          task.done
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color:
                              task.done ? scheme.primary : scheme.outline,
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            decoration: task.done
                                ? TextDecoration.lineThrough
                                : null,
                            color:
                                task.done ? scheme.onSurfaceVariant : null,
                          ),
                        ),
                        trailing: task.dueDate != null
                            ? Text(
                                _formatDate(task.dueDate!),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: scheme.onSurfaceVariant,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
