import 'package:allinone/AITravelPlan/SelectBudget.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:flutter/material.dart';

class SelectDate extends StatefulWidget {
  final List<String> places; // Changed to accept list of places
  final String travelerType;

  const SelectDate({
    required this.places,
    required this.travelerType,
    super.key,
  });

  @override
  _SelectDateState createState() => _SelectDateState();
}

class _SelectDateState extends State<SelectDate> {
  DateTime? _startDate;
  DateTime? _endDate;
  DateTime _focusedDay = DateTime.now();
  final DateTime _firstDate = DateTime.now();
  final DateTime _lastDate = DateTime.now().add(Duration(days: 365));

  String getTravelerText(String type) {
    switch (type) {
      case 'single':
        return 'Just Me';
      case 'couple':
        return 'A Couple';
      case 'family':
        return 'Family';
      case 'friends':
        return 'Friends';
      default:
        return type;
    }
  }

  void _onDaySelected(DateTime selectedDay) {
    setState(() {
      if (_startDate == null) {
        // First date selection
        _startDate = selectedDay;
        _endDate = null;
      } else if (_endDate == null && selectedDay.isAfter(_startDate!)) {
        // Second date selection (end date after start date)
        _endDate = selectedDay;
      } else if (selectedDay.isAtSameMomentAs(_startDate!)) {
        // Tapping the same start date again resets selection
        _startDate = null;
        _endDate = null;
      } else {
        // Reset selection and start new one
        _startDate = selectedDay;
        _endDate = null;
      }
    });
  }

  bool _isSelected(DateTime date) {
    if (_startDate == null) return false;
    if (_endDate == null) {
      return date.isAtSameMomentAs(_startDate!);
    } else {
      return (date.isAfter(_startDate!.subtract(Duration(days: 1)))) &&
          (date.isBefore(_endDate!.add(Duration(days: 1))));
    }
  }

  bool _isStartDate(DateTime date) {
    return _startDate != null && date.isAtSameMomentAs(_startDate!);
  }

  bool _isEndDate(DateTime date) {
    return _endDate != null && date.isAtSameMomentAs(_endDate!);
  }

  bool _isInRange(DateTime date) {
    if (_startDate == null || _endDate == null) return false;
    return date.isAfter(_startDate!) && date.isBefore(_endDate!);
  }

  String _getDateRangeText() {
    if (_startDate == null) {
      return 'Select your travel dates';
    } else if (_endDate == null) {
      return 'Start: ${_startDate!.toString().split(' ')[0]} - Select end date';
    } else {
      final duration = _endDate!.difference(_startDate!).inDays + 1;
      return '${_startDate!.toString().split(' ')[0]} to ${_endDate!.toString().split(' ')[0]} ($duration days)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 30),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(''),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Calendar title
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 4.0,
            ),
            child: Text(
              'Travel Dates',
              style: TextStyle(fontSize: 60, fontWeight: FontWeight.bold),
            ),
          ),

          // Instructions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 1),
            child: Text(
              'Tap to select start date, then tap end date',
              style: TextStyle(color: Colors.grey, fontSize: 20),
            ),
          ),

          // Calendar
          Expanded(child: _buildCalendar()),

          // Summary of previous selections
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selected days',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 4, 19, 31),
                  ),
                ),
                Text(
                  _getDateRangeText(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _startDate == null ? Colors.grey : Colors.blue,
                  ),
                ),
              ],
            ),
          ),

          // Continue button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _startDate == null || _endDate == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SelectBudget(
                            places: widget.places, // Pass the list of places
                            travelerType: widget.travelerType,
                            startDate: _startDate!,
                            endDate: _endDate!,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: Text('Continue', style: TextStyle(fontSize: 18)),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      margin: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: _buildCustomCalendar(),
    );
  }

  Widget _buildCustomCalendar() {
    return Column(
      children: [
        // Month navigation
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(
                      _focusedDay.year,
                      _focusedDay.month - 1,
                    );
                  });
                },
              ),
              Text(
                '${_getMonthName(_focusedDay.month)} ${_focusedDay.year}',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime(
                      _focusedDay.year,
                      _focusedDay.month + 1,
                    );
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(child: _buildMonthGrid(_focusedDay)),
      ],
    );
  }

  Widget _buildMonthGrid(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDay.day;
    final firstWeekday = firstDay.weekday;

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
      ),
      itemCount: 42, // 6 weeks * 7 days
      itemBuilder: (context, index) {
        final dayOffset = index - firstWeekday + 1;
        if (dayOffset < 1 || dayOffset > daysInMonth) {
          return Container(); // Empty cell for days outside current month
        }

        final currentDate = DateTime(month.year, month.month, dayOffset);
        final isSelected = _isSelected(currentDate);
        final isStart = _isStartDate(currentDate);
        final isEnd = _isEndDate(currentDate);
        final isInRange = _isInRange(currentDate);
        final isToday = currentDate.isAtSameMomentAs(DateTime.now());
        final isPast = currentDate.isBefore(
          DateTime.now().subtract(Duration(days: 1)),
        );

        return GestureDetector(
          onTap: isPast ? null : () => _onDaySelected(currentDate),
          child: Container(
            margin: EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isStart || isEnd
                        ? Colors.blue
                        : Colors.blue.withOpacity(0.3))
                  : (isToday
                        ? Colors.blue.withOpacity(0.1)
                        : Colors.transparent),
              borderRadius: BorderRadius.circular(6),
              border: isToday ? Border.all(color: Colors.blue, width: 1) : null,
            ),
            child: Center(
              child: Text(
                dayOffset.toString(),
                style: TextStyle(
                  color: isPast
                      ? Colors.grey
                      : (isSelected ? Colors.white : Colors.black),
                  fontWeight: (isStart || isEnd)
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _getMonthName(int month) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
