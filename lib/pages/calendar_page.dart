import 'package:flutter/material.dart';
import '../services/task_store.dart';

/// 月のカレンダー画面。
/// ・上部の ‹ › で月を移動
/// ・今日の日付を丸で強調
/// ・日曜は赤 / 土曜は青
/// ・期日付きタスクのある日には点を表示
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late int _year;
  late int _month; // 1〜12
  DateTime? _selected; // タップで選択中の日

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
  }

  void _prevMonth() {
    setState(() {
      _month--;
      if (_month < 1) {
        _month = 12;
        _year--;
      }
      _selected = null;
    });
  }

  void _nextMonth() {
    setState(() {
      _month++;
      if (_month > 12) {
        _month = 1;
        _year++;
      }
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // その月の1日が何曜日か（DateTime は 月=1〜日=7）。
    // 日曜始まりの列に合わせるため %7 して 日=0〜土=6 に変換。
    final firstDay = DateTime(_year, _month, 1);
    final leadingBlanks = firstDay.weekday % 7;
    final daysInMonth = DateTime(_year, _month + 1, 0).day;

    return ListenableBuilder(
      listenable: TaskStore.instance,
      builder: (context, _) {
        final taskDays = TaskStore.instance.taskDaysFor(_year, _month);

        // カレンダーのマス目を組み立てる。
        final cells = <Widget>[];
        for (var i = 0; i < leadingBlanks; i++) {
          cells.add(const SizedBox.shrink());
        }
        for (var d = 1; d <= daysInMonth; d++) {
          final date = DateTime(_year, _month, d);
          final weekday = date.weekday % 7; // 日=0〜土=6
          final isToday = date == today;
          final isSelected = _selected == date;
          final hasTask = taskDays.contains(d);

          Color? numberColor;
          if (weekday == 0) {
            numberColor = Colors.red.shade400; // 日曜
          } else if (weekday == 6) {
            numberColor = Colors.blue.shade400; // 土曜
          }

          cells.add(
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(
                () => _selected = isSelected ? null : date,
              ),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isSelected ? scheme.surfaceContainerHighest : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isToday ? scheme.primary : null,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$d',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              isToday ? FontWeight.w600 : FontWeight.w400,
                          color: isToday ? scheme.onPrimary : numberColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: hasTask ? scheme.primary : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        const weekdayLabels = ['日', '月', '火', '水', '木', '金', '土'];

        return Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              // 月の見出しと前後ボタン
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: _prevMonth,
                    icon: const Icon(Icons.chevron_left),
                    tooltip: '前の月',
                  ),
                  SizedBox(
                    width: 130,
                    child: Text(
                      '$_year年$_month月',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _nextMonth,
                    icon: const Icon(Icons.chevron_right),
                    tooltip: '次の月',
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // 曜日の見出し
              Row(
                children: List.generate(7, (i) {
                  Color? c;
                  if (i == 0) {
                    c = Colors.red.shade400;
                  } else if (i == 6) {
                    c = Colors.blue.shade400;
                  }
                  return Expanded(
                    child: Center(
                      child: Text(
                        weekdayLabels[i],
                        style: TextStyle(
                          fontSize: 13,
                          color: c ?? scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 4),
              // 日付グリッド
              Expanded(
                child: GridView.count(
                  crossAxisCount: 7,
                  childAspectRatio: 0.72,
                  physics: const NeverScrollableScrollPhysics(),
                  children: cells,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
