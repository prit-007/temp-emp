import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simple_ripple_animation/simple_ripple_animation.dart';
import 'package:emp_manage_system/screens/commons/widgets/time_card_widget.dart';

class PunchClock extends StatefulWidget {
  final void Function(bool isClockedIn) onClockInOut;
  final void Function(bool isOnBreak) onBreak;

  const PunchClock({
    Key? key,
    required this.onClockInOut,
    required this.onBreak,
  }) : super(key: key);

  @override
  _PunchClockState createState() => _PunchClockState();
}

class _PunchClockState extends State<PunchClock>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  Timer? _timer;
  bool _isClockedIn = false;
  bool _isOnBreak = false;
  int _elapsedSeconds = 0;
  int _rippleKey = 0;
  int _breakStartTime = 0;
  int _totalBreakTime = 0;
  late int _lastClockInTimestamp;
  int? _lastClockOutTimestamp;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadClockInOutStatus();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadClockInOutStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _lastClockInTimestamp = prefs.getInt('lastClockInTimestamp') ?? 0;
    _lastClockOutTimestamp = prefs.getInt('lastClockOutTimestamp');
    _isClockedIn = prefs.getBool('isClockedIn') ?? false;

    if (_isClockedIn) {
      final now = DateTime.now().millisecondsSinceEpoch;
      _elapsedSeconds = ((now - _lastClockInTimestamp) / 1000).round();
    } else if (_lastClockInTimestamp != 0 && _lastClockOutTimestamp != null) {
      _elapsedSeconds =
          ((_lastClockOutTimestamp! - _lastClockInTimestamp) / 1000).round();
    }

    _startTimer();
  }

  Future<void> _saveClockInOutStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;

    if (_isClockedIn) {
      _lastClockInTimestamp = now;
      await prefs.setInt('lastClockInTimestamp', _lastClockInTimestamp);
    } else {
      _lastClockOutTimestamp = now;
      await prefs.setInt('lastClockOutTimestamp', _lastClockOutTimestamp!);
    }

    await prefs.setBool('isClockedIn', _isClockedIn);
  }

  void _startTimer() {
    _timer?.cancel(); // Cancel any existing timer before starting a new one
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_isClockedIn && !_isOnBreak) {
        setState(() {
          _elapsedSeconds++;
        });
      }
    });
  }

  void _onClockButtonPressed() {
    _animationController.forward().then((_) {
      _animationController.reverse();
    });
    setState(() {
      _isClockedIn = !_isClockedIn;
      if (_isClockedIn) {
        _elapsedSeconds = 0;
        _totalBreakTime = 0;
        _rippleKey++;
        _startTimer(); // Start the timer when clocking in
      } else {
        _timer?.cancel(); // Stop the timer when clocking out
        _rippleKey = -1;
      }
      _saveClockInOutStatus();
    });
    widget.onClockInOut(_isClockedIn);
  }

  void _onBreakButtonPressed() {
    setState(() {
      if (_isOnBreak) {
        // End break
        int breakDuration =
            DateTime.now().millisecondsSinceEpoch - _breakStartTime;
        _totalBreakTime += breakDuration ~/ 1000; // Add break duration in seconds
        _startTimer(); // Restart the timer
        _rippleKey++;
      } else {
        // Start break
        _timer?.cancel(); // Stop the timer during break
        _breakStartTime = DateTime.now().millisecondsSinceEpoch;
        _rippleKey = 0;
      }
      _isOnBreak = !_isOnBreak;
      widget.onBreak(_isOnBreak);

      // Save the total break time when a break ends
      _saveClockInOutStatus();
    });
  }


  String _formatDuration(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int remainingSeconds = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final buttonSize = size.height / 4;

    return Column(
      children: [
        ScaleTransition(
          scale: _scaleAnimation,
          child: RippleAnimation(
            key: ValueKey(_rippleKey),
            color: Colors.deepPurple.withOpacity(0.4),
            delay: Duration(milliseconds: 300),
            repeat: _isClockedIn && !_isOnBreak,
            minRadius: 75,
            ripplesCount: 8,
            duration: Duration(milliseconds: 6 * 300),
            child: Container(
              width: buttonSize,
              height: buttonSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.deepPurple, width: 2),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor:
                      _isClockedIn ? Colors.yellowAccent : Colors.deepPurple,
                  backgroundColor:
                      _isClockedIn ? Colors.deepPurple : Colors.transparent,
                  shape: CircleBorder(),
                  padding: EdgeInsets.all(20),
                  elevation: 0,
                ),
                onPressed: _onClockButtonPressed,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _isClockedIn
                          ? Icons.punch_clock_rounded
                          : Icons.timer_rounded,
                      size: 60,
                    ),
                    SizedBox(height: 10),
                    Text(
                      _isClockedIn ? 'Clock Out' : 'Clock In',
                      style: TextStyle(fontSize: 34),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 20),
        Text(
          'Elapsed Time: ${_formatDuration(_elapsedSeconds)}',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 20),
        TimeCardWidget(
          lastClockInTime: _isClockedIn
              ? DateTime.fromMillisecondsSinceEpoch(_lastClockInTimestamp)
              : null,
          lastClockOutTime: !_isClockedIn && _lastClockOutTimestamp != null
              ? DateTime.fromMillisecondsSinceEpoch(_lastClockOutTimestamp!)
              : null,
          liveDuration: Duration(seconds: _elapsedSeconds),
          isClockedIn: _isClockedIn,
        ),
        SizedBox(height: 20),
        if (_isClockedIn)
          AnimatedContainer(
            duration: Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            transform: Matrix4.identity()..scale(_isOnBreak ? 1.05 : 1.0),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                backgroundColor: Colors.orangeAccent,
              ),
              icon: Icon(
                _isOnBreak ? Icons.pause_circle_filled : Icons.play_circle_fill,
              ),
              label: Text(
                _isOnBreak ? 'End Break' : 'Take a Break',
              ),
              onPressed: _onBreakButtonPressed,
            ),
          ),
      ],
    );
  }
}
