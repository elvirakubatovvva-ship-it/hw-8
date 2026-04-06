import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarPage extends StatefulWidget {
  final VoidCallback onToggleLanguage;
  const CalendarPage({super.key, required this.onToggleLanguage});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final Map<DateTime, List<String>> _events = {};

  DateTime _getCleanDate(DateTime day) => DateTime(day.year, day.month, day.day);

  List<String> _getEventsForDay(DateTime day) => _events[_getCleanDate(day)] ?? [];

  void _openEventDialog({int? index, String? initialText}) {
    final controller = TextEditingController(text: initialText);
    final isEdit = index != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Редактировать' : 'Новое событие'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Что планируем?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  final key = _getCleanDate(_selectedDay);
                  if (isEdit) {
                    _events[key]![index] = controller.text;
                  } else {
                    _events.putIfAbsent(key, () => []).add(controller.text);
                  }
                });
              }
              Navigator.pop(context);
            },
            child: const Text('ОК'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRu = Localizations.localeOf(context).languageCode == 'ru';
    final events = _getEventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: Text(isRu ? 'Мой Календарь' : 'My Calendar'),
        actions: [IconButton(icon: const Icon(Icons.language), onPressed: widget.onToggleLanguage)],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEventDialog(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          TableCalendar(
            locale: Localizations.localeOf(context).languageCode,
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2030),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            onDaySelected: (selectedDay, focusedDay) => setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            }),
            eventLoader: _getEventsForDay,
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
              selectedDecoration: BoxDecoration(color: Colors.deepPurple, shape: BoxShape.circle),
              markerDecoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle),
            ),
          ),
          const Divider(),
          Text(
            isRu ? 'Выбрано: ${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}' 
                 : 'Date: ${_selectedDay.month}/${_selectedDay.day}/${_selectedDay.year}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: events.isEmpty 
              ? Center(child: Text(isRu ? 'Событий нет' : 'No events'))
              : ListView.builder(


itemCount: events.length,
                  itemBuilder: (context, index) => Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: ListTile(
                      title: Text(events[index]),
                      onTap: () => _openEventDialog(index: index, initialText: events[index]),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
                        onPressed: () => setState(() => _events[_getCleanDate(_selectedDay)]!.removeAt(index)),
                      ),
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}