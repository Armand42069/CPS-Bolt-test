import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/constants.dart';

/// Johannesburg clock widget
class JohannesburgClock extends StatefulWidget {
  final bool showSeconds;
  final bool showDate;
  final TextStyle? timeStyle;
  final TextStyle? dateStyle;

  const JohannesburgClock({
    super.key,
    this.showSeconds = true,
    this.showDate = true,
    this.timeStyle,
    this.dateStyle,
  });

  @override
  State<JohannesburgClock> createState() => _JohannesburgClockState();
}

class _JohannesburgClockState extends State<JohannesburgClock> {
  late Timer _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _formatTime(_currentTime),
          style: widget.timeStyle ??
              const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
        ),
        if (widget.showDate) ...[
          const SizedBox(height: 4),
          Text(
            _formatDate(_currentTime),
            style: widget.dateStyle ??
                TextStyle(
                  fontSize: 12,
                  color: AppConstants.textSecondaryColor,
                ),
          ),
        ],
      ],
    );
  }

  String _formatTime(DateTime time) {
    if (widget.showSeconds) {
      return DateFormat('HH:mm:ss').format(time);
    } else {
      return DateFormat('HH:mm').format(time);
    }
  }

  String _formatDate(DateTime time) {
    return DateFormat('EEEE, dd MMMM yyyy').format(time);
  }
}

/// Compact Johannesburg clock
class CompactJohannesburgClock extends StatefulWidget {
  const CompactJohannesburgClock({super.key});

  @override
  State<CompactJohannesburgClock> createState() => _CompactJohannesburgClockState();
}

class _CompactJohannesburgClockState extends State<CompactJohannesburgClock> {
  late Timer _timer;
  late DateTime _currentTime;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      DateFormat('HH:mm').format(_currentTime),
      style: const TextStyle(fontSize: 14),
    );
  }
}
