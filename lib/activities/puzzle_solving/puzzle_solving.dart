import 'package:flutter/material.dart';

void main() {
  runApp(BlockPuzzleApp());
}

class BlockPuzzleApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlockPuzzleHome(); // Just return the home widget directly.
  }
}


class BlockPuzzleHome extends StatefulWidget {
  @override
  _BlockPuzzleHomeState createState() => _BlockPuzzleHomeState();
}

class _BlockPuzzleHomeState extends State<BlockPuzzleHome> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: Duration(seconds: 1),
      vsync: this,
    );

    _fadeInAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image from Asset
          Positioned.fill(
            child: Image.asset(
              'assets/puzzle_solving/back.jpg', // Add your background image asset
              fit: BoxFit.cover,
            ),
          ),
          // Dark Overlay for Better Text Visibility
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0),
            ),
          ),
          // Main Content
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Logo or Icon
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: AssetImage('assets/puzzle_solving/activity1.jpg'),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.5),
                        blurRadius: 10,
                        offset: Offset(4, 4),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                // Fade-In Title
                FadeTransition(
                  opacity: _fadeInAnimation,
                  child: Text(
                    'PUZZLE SOLVING',
                    style: TextStyle(
                      fontSize: 50,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 3.0,
                      shadows: [
                        Shadow(
                          blurRadius: 10,
                          color: Colors.black,
                          offset: Offset(4, 4),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 30),
                // Animated Buttons
                AnimatedMenuButton(
                  label: 'PLAY',
                  color: Colors.green,
                  icon: Icons.play_arrow,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => PlayScreen()),
                    );
                  },
                  animation: _scaleAnimation,
                ),
                SizedBox(height: 30),
                AnimatedMenuButton(
                  label: 'SETTINGS',
                  color: Colors.blue,
                  icon: Icons.settings,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SettingsScreen()),
                    );
                  },
                  animation: _scaleAnimation,
                ),
                SizedBox(height: 30),
                AnimatedMenuButton(
                  label: 'EXIT',
                  color: Colors.red,
                  icon: Icons.exit_to_app,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  animation: _scaleAnimation,
                ),
              ],
            ),
          ),
          // Back Button
          Positioned(
            top: 40,
            left: 20,
            child: IconButton(
              icon: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 40),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedMenuButton extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onPressed;
  final Animation<double> animation;

  const AnimatedMenuButton({
    required this.label,
    required this.color,
    required this.icon,
    required this.onPressed,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.scale(
          scale: animation.value,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              padding: EdgeInsets.symmetric(horizontal: 50, vertical: 25),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 12,
              shadowColor: Colors.black87,
            ),
            icon: Icon(icon, color: Colors.white, size: 32),
            label: Text(
              label,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            onPressed: onPressed,
          ),
        );
      },
    );
  }
}

class PlayScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Play"),
        backgroundColor: Colors.blue.shade900,
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: EdgeInsets.all(16),
        children: List.generate(5, (index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PuzzleGameScreen(index: index + 1)),
              );
            },
            child: Container(
              margin: EdgeInsets.all(10),
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/puzzle_solving/game${index + 1}.jpg'),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 10,
                    offset: Offset(4, 4),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class PuzzleGameScreen extends StatefulWidget {
  final int index;

  PuzzleGameScreen({required this.index});

  @override
  _PuzzleGameScreenState createState() => _PuzzleGameScreenState();
}

class _PuzzleGameScreenState extends State<PuzzleGameScreen> with SingleTickerProviderStateMixin {
  late List<String> pieces;
  late List<String> placedPieces;
  bool isCompleted = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    pieces = [
      'assets/puzzle_solving/game${widget.index}_part1.jpg',
      'assets/puzzle_solving/game${widget.index}_part2.jpg',
      'assets/puzzle_solving/game${widget.index}_part3.jpg',
      'assets/puzzle_solving/game${widget.index}_part4.jpg',
    ];
    placedPieces = List.filled(4, '');

    _controller = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Game ${widget.index}"),
        backgroundColor: Colors.blue.shade900,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              setState(() {
                placedPieces = List.filled(4, '');
                isCompleted = false;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (!isCompleted)
            Expanded(
              flex: 2,
              child: Center(
                child: Image.asset(
                  'assets/puzzle_solving/game${widget.index}.jpg',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          if (!isCompleted)
            Expanded(
              flex: 3,
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2),
                itemCount: 4,
                itemBuilder: (context, index) {
                  return DragTarget<String>(
                    onAccept: (data) {
                      setState(() {
                        placedPieces[index] = data;
                        checkCompletion();
                      });
                    },
                    builder: (context, candidateData, rejectedData) {
                      return Container(
                        margin: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black, width: 2),
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.black.withOpacity(0.3),
                        ),
                        child: placedPieces[index].isEmpty
                            ? Center(
                          child: Text(
                            'Drop here',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        )
                            : Image.asset(
                          placedPieces[index],
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          if (!isCompleted)
            Container(
              height: 120,
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 1),
                itemCount: 4,
                itemBuilder: (context, index) {
                  return Draggable<String>(
                    data: pieces[index],
                    feedback: Material(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 10,
                              offset: Offset(4, 4),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          pieces[index],
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    childWhenDragging: Container(),
                    child: Container(
                      margin: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 10,
                            offset: Offset(4, 4),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        pieces[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),
          if (isCompleted)
            Expanded(
              flex: 5,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Image.asset(
                        'assets/puzzle_solving/game${widget.index}.jpg',
                        fit: BoxFit.cover,
                        width: 300,
                        height: 300,
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Congratulations! You solved the puzzle!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void checkCompletion() {
    bool completed = true;
    for (int i = 0; i < 4; i++) {
      if (placedPieces[i] != pieces[i]) {
        completed = false;
        break;
      }
    }
    if (completed) {
      setState(() {
        isCompleted = true;
      });
    }
  }
}

class SettingsScreen extends StatelessWidget {
  final ValueNotifier<bool> soundNotifier = ValueNotifier<bool>(true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Settings"),
        backgroundColor: Colors.blue.shade900,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Sound Settings",
              style: TextStyle(fontSize: 24, color: Colors.white),
            ),
            SizedBox(height: 20),
            ValueListenableBuilder<bool>(
              valueListenable: soundNotifier,
              builder: (context, isSoundOn, child) {
                return SwitchListTile(
                  title: Text(
                    "Sound ${isSoundOn ? 'On' : 'Off'}",
                    style: TextStyle(color: Colors.black),
                  ),
                  value: isSoundOn,
                  onChanged: (value) {
                    soundNotifier.value = value;
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}