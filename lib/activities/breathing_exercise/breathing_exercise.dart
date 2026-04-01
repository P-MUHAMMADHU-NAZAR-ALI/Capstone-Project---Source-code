import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Breathing Exercise',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        fontFamily: 'Poppins', // Use a custom font
      ),
      home: BreathingExerciseHomePage(),
    );
  }
}

class BreathingExerciseHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        )
            : null, // Only show back button if possible
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFC0CB), // Light Pink
              Color(0xFFFF69B4), // Hot Pink
              Color(0xFFFF1493), // Deep Pink
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Logo
              Image.asset(
                'assets/breathing_exercise/logo.png', // Replace with your logo path
                width: 200,
                height: 200,
              ),
              SizedBox(height: 30),

              // Quote about breathing exercise
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  '"Breathing is the greatest pleasure in life." - Giovanni Papini',
                  style: TextStyle(
                    fontSize: 24,
                    fontStyle: FontStyle.italic,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black.withOpacity(0.3),
                        offset: Offset(2.0, 2.0),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 50),

              // Start Button
              ElevatedButton(
                onPressed: () {
                  // Navigate to the second page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BreathingExerciseSelectionPage(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 10,
                  shadowColor: Colors.pink.withOpacity(0.5),
                ),
                child: Text(
                  'Start',
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.pink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BreathingExerciseSelectionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFC0CB), // Light Pink
              Color(0xFFFF69B4), // Hot Pink
              Color(0xFFFF1493), // Deep Pink
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // 10-second Button
              _buildExerciseButton(context, "10 Seconds", 10),
              SizedBox(height: 30),

              // 20-second Button
              _buildExerciseButton(context, "20 Seconds", 20),
              SizedBox(height: 30),

              // 30-second Button
              _buildExerciseButton(context, "30 Seconds", 30),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to build exercise buttons
  Widget _buildExerciseButton(BuildContext context, String label, int duration) {
    return ElevatedButton(
      onPressed: () {
        // Navigate to the breathing exercise page with the selected duration
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BreathingExercisePage(duration: duration),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 60, vertical: 25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        elevation: 15,
        shadowColor: Colors.pink.withOpacity(0.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 24,
          color: Colors.pink,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class BreathingExercisePage extends StatefulWidget {
  final int duration;

  BreathingExercisePage({required this.duration});

  @override
  _BreathingExercisePageState createState() => _BreathingExercisePageState();
}

class _BreathingExercisePageState extends State<BreathingExercisePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Timer _timer;
  int _remainingSeconds = 0;
  bool _isInhale = true;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.duration;

    // Initialize animation controller
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 5), // 5 seconds for inhale/exhale cycle
    );

    // Define the animation (scaling up and down)
    _animation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    // Start the animation immediately
    _controller.forward();

    // Start the timer
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
            // Toggle between inhale and exhale every 5 seconds
            if (_remainingSeconds % 5 == 0) {
              _isInhale = !_isInhale;
              if (_isInhale) {
                _controller.forward();
              } else {
                _controller.reverse();
              }
            }
          } else {
            _timer.cancel();
            // Show a message when the exercise is complete
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Breathing Exercise Complete!'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        });
      }
    });
  }

  void _restartExercise() {
    setState(() {
      _remainingSeconds = widget.duration;
      _isInhale = true;
      _isPaused = false;
      _controller.reset();
      _controller.forward(); // Start the animation immediately
      _startTimer();
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _controller.stop();
      } else {
        if (_isInhale) {
          _controller.forward();
        } else {
          _controller.reverse();
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink, // Set AppBar color to pink
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: _restartExercise,
          ),
          IconButton(
            icon: Icon(
              _isPaused ? Icons.play_arrow : Icons.pause,
              color: Colors.white,
            ),
            onPressed: _togglePause,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFC0CB), // Light Pink
              Color(0xFFFF69B4), // Hot Pink
              Color(0xFFFF1493), // Deep Pink
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Breathing Animation
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _animation.value,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _isInhale ? 'Inhale' : 'Exhale',
                          style: TextStyle(
                            fontSize: 32,
                            color: Colors.pink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 30),

              // Circular Progress Indicator
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: _remainingSeconds / widget.duration,
                  strokeWidth: 10,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.pink),
                ),
              ),
              SizedBox(height: 30),

              // Timer Display
              Text(
                '$_remainingSeconds seconds remaining',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}