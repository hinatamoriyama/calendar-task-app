/// タスク1件分のデータを表すクラス。
/// title: タスクの内容 / done: 完了したか / dueDate: 期日（なければ null）
class Task {
  String title;
  bool done;
  DateTime? dueDate;

  Task({required this.title, this.done = false, this.dueDate});

  /// 保存用に Map（JSON）へ変換する。
  Map<String, dynamic> toJson() => {
        'title': title,
        'done': done,
        'dueDate': dueDate?.toIso8601String(),
      };

  /// 保存された Map（JSON）から Task を復元する。
  factory Task.fromJson(Map<String, dynamic> json) => Task(
        title: json['title'] as String,
        done: json['done'] as bool? ?? false,
        dueDate: json['dueDate'] != null
            ? DateTime.parse(json['dueDate'] as String)
            : null,
      );
}
