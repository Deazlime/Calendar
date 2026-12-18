import 'package:flutter/material.dart';

const Color lavender = Color(0xFFe5d5f6);
const Color accent = Color(0xFFb3757c);

const List<String> monthNames = [
  'Январь',
  'Февраль',
  'Март',
  'Апрель',
  'Май',
  'Июнь',
  'Июль',
  'Август',
  'Сентябрь',
  'Октябрь',
  'Ноябрь',
  'Декабрь',
];

const List<String> monthNamesGenitive = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String formatTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

int timeToMinutes(TimeOfDay time) => time.hour * 60 + time.minute;

String formatRussianDate(DateTime date) {
  return '${date.day} ${monthNamesGenitive[date.month - 1]} ${date.year}';
}

String eventsCountText(int count) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  final String word;
  if (mod10 == 1 && mod100 != 11) {
    word = 'событие';
  } else if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    word = 'события';
  } else {
    word = 'событий';
  }
  return '$count $word';
}

class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final TimeOfDay start;
  final TimeOfDay end;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.start,
    required this.end,
  });
}

void main() {
  runApp(const CalendarApp());
}

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Календарь',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: accent),
        scaffoldBackgroundColor: lavender,
        appBarTheme: const AppBarTheme(
          backgroundColor: lavender,
          foregroundColor: accent,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: accent,
            elevation: 0,
          ),
        ),
      ),
      home: const CalendarScreen(),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime currentDate = DateTime.now();
  DateTime selectedDate = DateTime.now();
  final Map<String, List<CalendarEvent>> _events = {};

  int calculateWeekday(int year, int month, int day) {
    if (month < 3) {
      month += 12;
      year -= 1;
    }
    int k = year % 100;
    int j = year ~/ 100;
    int h = (day + ((13 * (month + 1)) ~/ 5) + k + (k ~/ 4) + (j ~/ 4) - (2 * j)) % 7;

    return ((h + 5) % 7) + 1;
  }

  int getDaysInMonth(int year, int month) {
    if (month == 2) {
      if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
        return 29;
      }
      return 28;
    }
    if ([4, 6, 9, 11].contains(month)) {
      return 30;
    }
    return 31;
  }

  void _goToToday() {
    final today = DateTime.now();
    setState(() {
      currentDate = DateTime(today.year, today.month, today.day);
      selectedDate = DateTime(today.year, today.month, today.day);
    });
  }

  void _openDayEvents() {
    final key = dateKey(selectedDate);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DayEventsPage(
          date: selectedDate,
          initialEvents: List<CalendarEvent>.from(_events[key] ?? const []),
          onChanged: (updated) {
            if (!mounted) return;
            setState(() {
              if (updated.isEmpty) {
                _events.remove(key);
              } else {
                _events[key] = updated;
              }
            });
          },
        ),
      ),
    );
  }

  String _selectionText() {
    final count = _events[dateKey(selectedDate)]?.length ?? 0;
    final todayMark = isSameDay(selectedDate, DateTime.now()) ? ' · сегодня' : '';
    final eventsMark = count == 0 ? ' · нет событий' : ' · ${eventsCountText(count)}';
    return 'Выбрано: ${formatRussianDate(selectedDate)}$todayMark$eventsMark';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lavender,
      appBar: AppBar(
        title: const Text('Календарь'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: accent),
                    onPressed: () {
                      setState(() {
                        currentDate = DateTime(currentDate.year - 1, currentDate.month);
                      });
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      currentDate.year.toString(),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, color: accent),
                    onPressed: () {
                      setState(() {
                        currentDate = DateTime(currentDate.year + 1, currentDate.month);
                      });
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: accent),
                    onPressed: () {
                      setState(() {
                        if (currentDate.month == 1) {
                          currentDate = DateTime(currentDate.year - 1, 12);
                        } else {
                          currentDate = DateTime(currentDate.year, currentDate.month - 1);
                        }
                      });
                    },
                  ),
                  Text(
                    monthNames[currentDate.month - 1],
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, color: accent),
                    onPressed: () {
                      setState(() {
                        if (currentDate.month == 12) {
                          currentDate = DateTime(currentDate.year + 1, 1);
                        } else {
                          currentDate = DateTime(currentDate.year, currentDate.month + 1);
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                _selectionText(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _goToToday,
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Сегодня',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _openDayEvents,
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'События дня',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                'Нажмите на день, затем откройте «События дня»',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: accent),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'].map((day) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: accent,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(child: _buildCalendar()),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    final year = currentDate.year;
    final month = currentDate.month;
    final firstDayWeekday = calculateWeekday(year, month, 1);
    final daysInMonth = getDaysInMonth(year, month);
    final today = DateTime.now();

    final rows = <Widget>[];
    var week = <Widget>[];

    for (int i = 0; i < firstDayWeekday - 1; i++) {
      week.add(const Expanded(child: SizedBox.shrink()));
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final isToday = isSameDay(date, today);
      final isSelected = isSameDay(date, selectedDate);
      final eventCount = _events[dateKey(date)]?.length ?? 0;

      week.add(
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedDate = date;
              });
            },
            child: Container(
              margin: const EdgeInsets.all(4),
              height: 64,
              decoration: BoxDecoration(
                color: isToday
                    ? Colors.white
                    : (isSelected ? Colors.white70 : Colors.transparent),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? accent : Colors.white,
                  width: isSelected ? 2.5 : 2,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    day.toString(),
                    style: TextStyle(
                      color: accent,
                      fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: eventCount > 0 ? accent : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      if (week.length == 7) {
        rows.add(Row(children: week));
        week = [];
      }
    }

    if (week.isNotEmpty) {
      while (week.length < 7) {
        week.add(const Expanded(child: SizedBox.shrink()));
      }
      rows.add(Row(children: week));
    }

    return SingleChildScrollView(
      child: Column(children: rows),
    );
  }
}

class DayEventsPage extends StatefulWidget {
  final DateTime date;
  final List<CalendarEvent> initialEvents;
  final ValueChanged<List<CalendarEvent>> onChanged;

  const DayEventsPage({
    super.key,
    required this.date,
    required this.initialEvents,
    required this.onChanged,
  });

  @override
  State<DayEventsPage> createState() => _DayEventsPageState();
}

class _DayEventsPageState extends State<DayEventsPage> {
  late List<CalendarEvent> events;

  @override
  void initState() {
    super.initState();
    events = List<CalendarEvent>.from(widget.initialEvents);
    _sortEvents();
  }

  void _sortEvents() {
    events.sort((a, b) {
      final byStart = timeToMinutes(a.start).compareTo(timeToMinutes(b.start));
      if (byStart != 0) return byStart;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
  }

  void _publish() {
    widget.onChanged(List<CalendarEvent>.from(events));
  }

  Future<void> _openEditor({CalendarEvent? event}) async {
    final result = await showDialog<CalendarEvent>(
      context: context,
      builder: (_) => EventEditorDialog(
        date: widget.date,
        event: event,
      ),
    );
    if (result == null || !mounted) return;

    setState(() {
      final index = events.indexWhere((item) => item.id == result.id);
      if (index >= 0) {
        events[index] = result;
      } else {
        events.add(result);
      }
      _sortEvents();
    });
    _publish();
  }

  Future<void> _confirmDelete(CalendarEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить событие?'),
        content: Text('«${event.title}» будет удалено.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Удалить', style: TextStyle(color: accent)),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() {
      events.removeWhere((item) => item.id == event.id);
    });
    _publish();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lavender,
      appBar: AppBar(
        title: const Text('События дня'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                formatRussianDate(widget.date),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
            ),
            Expanded(
              child: events.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'На этот день событий пока нет.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, color: accent),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: events.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final event = events[index];
                        return Card(
                          color: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        event.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${formatTime(event.start)} – ${formatTime(event.end)}',
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      if (event.description.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(event.description),
                                      ],
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Редактировать',
                                  icon: const Icon(Icons.edit, color: accent),
                                  onPressed: () => _openEditor(event: event),
                                ),
                                IconButton(
                                  tooltip: 'Удалить',
                                  icon: const Icon(Icons.delete_outline, color: accent),
                                  onPressed: () => _confirmDelete(event),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openEditor(),
                  icon: const Icon(Icons.add),
                  label: const Text('Добавить событие'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EventEditorDialog extends StatefulWidget {
  final DateTime date;
  final CalendarEvent? event;

  const EventEditorDialog({
    super.key,
    required this.date,
    this.event,
  });

  @override
  State<EventEditorDialog> createState() => _EventEditorDialogState();
}

class _EventEditorDialogState extends State<EventEditorDialog> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late TimeOfDay start;
  late TimeOfDay end;
  String? errorText;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.event?.title ?? '');
    descriptionController = TextEditingController(text: widget.event?.description ?? '');
    start = widget.event?.start ?? const TimeOfDay(hour: 9, minute: 0);
    end = widget.event?.end ?? const TimeOfDay(hour: 10, minute: 0);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? start : end,
      helpText: 'Выберите время',
      cancelText: 'Отмена',
      confirmText: 'ОК',
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        start = picked;
      } else {
        end = picked;
      }
      errorText = null;
    });
  }

  void _save() {
    final title = titleController.text.trim();
    if (title.isEmpty) {
      setState(() => errorText = 'Введите название события');
      return;
    }
    if (timeToMinutes(end) <= timeToMinutes(start)) {
      setState(() {
        errorText = 'Время окончания должно быть позже времени начала в тот же день';
      });
      return;
    }

    Navigator.pop(
      context,
      CalendarEvent(
        id: widget.event?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        description: descriptionController.text.trim(),
        start: start,
        end: end,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.event == null ? 'Новое событие' : 'Редактировать событие'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatRussianDate(widget.date),
            style: const TextStyle(color: accent, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Название',
              hintText: 'Например, Встреча',
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: descriptionController,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Описание',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickTime(isStart: true),
                  child: Text(
                    'Начало\n${formatTime(start)}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _pickTime(isStart: false),
                  child: Text(
                    'Конец\n${formatTime(end)}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
          if (errorText != null) ...[
            const SizedBox(height: 12),
            Text(errorText!, style: const TextStyle(color: Colors.red)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
          ),
          onPressed: _save,
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}