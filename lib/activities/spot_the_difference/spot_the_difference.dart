import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
// import 'package:video_player/video_player.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spot the Difference',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'BubblegumSans', // Use custom font
      ),
      home: const SpotTheDifferencePage(),
    );
  }
}

class SpotTheDifferencePage extends StatefulWidget {
  const SpotTheDifferencePage({super.key});

  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<SpotTheDifferencePage>
    with TickerProviderStateMixin {
  late AnimationController _rocketController;
  late Animation<Offset> _rocketAnimation;
  late AnimationController _textController;
  late Animation<double> _textAnimation;

  bool _isRocketFlying = false;

  @override
  void initState() {
    super.initState();

    // Initialize the rocket animation controller
    _rocketController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Define the rocket's flying animation
    _rocketAnimation = Tween<Offset>(
      begin: Offset.zero, // Start position
      end: const Offset(2, -2), // End position (move right and up)
    ).animate(CurvedAnimation(
      parent: _rocketController,
      curve: Curves.easeInOut,
    ));

    // Initialize the text animation controller
    _textController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    // Define the text's bouncing animation
    _textAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(
        parent: _textController,
        curve: Curves.easeInOut,
      ),
    );
  }

  void _startRocketAnimation() {
    setState(() {
      _isRocketFlying = true;
    });

    // Start the rocket animation
    _rocketController.forward().then((_) {
      // Navigate to the next page after the animation completes
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ImageSelectionPage()),
      );

      // Reset the rocket position
      setState(() {
        _isRocketFlying = false;
      });
      _rocketController.reset();
    });
  }

  @override
  void dispose() {
    _rocketController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Back Arrow in Top Left Corner
            Positioned(
              top: 40,
              left: 20,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () {
                  // Add back navigation logic here
                  Navigator.pop(context);
                },
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top Section: Animated "Welcome Buddy" with Image
                  AnimatedBuilder(
                    animation: _textAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, -_textAnimation.value),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Welcome Buddy",
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Image(
                              image: AssetImage('assets/spot_the_difference/thinking_emoji.png'),
                              width: 40,
                              height: 40,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Middle Section: Animated "There are existing things waiting for you"
                  const AnimatedText(
                    text: "There are existing things waiting for you",
                    textStyle: TextStyle(
                      fontSize: 18,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Rocket Animation
                  AnimatedBuilder(
                    animation: _rocketAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: _isRocketFlying
                            ? _rocketAnimation.value * 100
                            : Offset.zero,
                        child: Image.asset(
                          'assets/spot_the_difference/rocket.png', // Replace with your rocket image path
                          width: 100,
                          height: 100,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),

                  // Continue Button: CustomButton
                  GestureDetector(
                    onTap: _startRocketAnimation,
                    child: const ButtonTextAqua(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Widget for Animated Text
class AnimatedText extends StatefulWidget {
  final String text;
  final TextStyle textStyle;

  const AnimatedText({
    required this.text,
    required this.textStyle,
    Key? key,
  }) : super(key: key);

  @override
  _AnimatedTextState createState() => _AnimatedTextState();
}

class _AnimatedTextState extends State<AnimatedText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, 0.1),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _animation,
      child: Text(
        widget.text,
        style: widget.textStyle,
        textAlign: TextAlign.center,
      ),
    );
  }
}

// Custom Button Design
class ButtonTextAqua extends StatelessWidget {
  const ButtonTextAqua({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Background Button with Gradient & Curved Edges
        Container(
          width: 168,
          height: 67,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.orange, Colors.yellow],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10), // 10% rounded
              topRight: Radius.circular(10), // 10% rounded
              bottomLeft: Radius.circular(50), // 75% rounded
              bottomRight: Radius.circular(50),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black38,
                blurRadius: 8, // Slightly more blur for a softer look
                offset: Offset(3, 5),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.15), // Reduce opacity for subtle highlight
                blurRadius: 6,
                spreadRadius: -3, // More inset effect
                offset: Offset(-2, -2),
              ),
            ],
          ),
        ),

        // Light Reflection Effect
        Positioned(
          top: 5,
          left: 20,
          right: 20,
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),

        // PLAY Text with 3D & Glow Effect
        Positioned.fill(
          child: Center(
            child: Text(
              "PLAY",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white, // White Text
                fontFamily: 'BubblegumSans', // Bubble pop style font
                shadows: [
                  Shadow(
                    blurRadius: 10,
                    color: Colors.black54,
                    offset: Offset(4, 4), // 3D Effect
                  ),
                  Shadow(
                    blurRadius: 14,
                    color: Colors.yellow.withOpacity(0.6), // Soft glow effect
                    offset: Offset(0, 0),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Image Selection Page
class ImageSelectionPage extends StatelessWidget {
  const ImageSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 40, left: 20),
              child: Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                "Select an Image",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const VegetablesPage(),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.asset(
                                    'assets/spot_the_difference/vegetables.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Vegetables',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else if (index == 1) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FruitsPage(),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.asset(
                                    'assets/spot_the_difference/fruits.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Fruits',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else if (index == 2) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SportsPage(),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.asset(
                                    'assets/spot_the_difference/sports.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Sports',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      return Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: Text(
                            "Coming Soon",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// Vegetables Page
class VegetablesPage extends StatefulWidget {
  const VegetablesPage({super.key});

  @override
  State<VegetablesPage> createState() => _VegetablesPageState();
}

class _VegetablesPageState extends State<VegetablesPage> with TickerProviderStateMixin {
  late Timer _roundTimer;
  late Timer _gameTimer;
  int _timeLeftInRound = 20;
  int _timeLeftInGame = 180;
  bool _isRoundTimeUp = false;
  late String _missingImage;
  late List<String> _displayedImages;
  late List<String> _allImages;
  final List<String> _fixedOptions = ['beetroot', 'cabbage', 'ladiesfinger', 'eggplant'];
  late List<String> _currentOptions;
  int _score = 0;
  bool _gameEnded = false;
  late AnimationController _scoreAnimationController;
  late Animation<double> _scoreAnimation;

  String _getImagePath(String imageName) {
    if (['beans', 'carrot', 'onion', 'potato'].contains(imageName)) {
      return 'assets/spot_the_difference/$imageName.jpg';
    }
    return 'assets/spot_the_difference/$imageName.jpeg';
  }

  @override
  void initState() {
    super.initState();
    _allImages = ['beans', 'carrot', 'onion', 'potato'];
    _displayedImages = List.from(_allImages);
    _currentOptions = List.from(_fixedOptions);

    _scoreAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scoreAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scoreAnimationController,
      curve: Curves.easeInOut,
    ));

    _startGameTimer();
    _startRoundTimer();
  }

  void _startGameTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeftInGame > 0) {
          _timeLeftInGame--;
        } else {
          _endGame();
        }
      });
    });
  }

  void _startRoundTimer() {
    _timeLeftInRound = 20;
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeftInRound > 0) {
          _timeLeftInRound--;
        } else {
          _isRoundTimeUp = true;
          _roundTimer.cancel();
          _removeRandomImage();
        }
      });
    });
  }

  void _removeRandomImage() {
    final random = Random();
    _missingImage = _allImages[random.nextInt(_allImages.length)];
    _displayedImages = List.from(_allImages)..remove(_missingImage);

    // Randomly select 3 options from _fixedOptions
    _currentOptions = List.from(_fixedOptions)..shuffle();
    _currentOptions = _currentOptions.sublist(0, 3);
    // Add the missing image as the 4th option
    _currentOptions.insert(random.nextInt(_currentOptions.length + 1), _missingImage);
  }

  void _checkAnswer(String selectedOption) {
    if (_gameEnded) return;

    setState(() {
      if (selectedOption == _missingImage) {
        _score += 10;
      } else {
        _score -= 5;
      }
    });

    _isRoundTimeUp = false;
    _displayedImages = List.from(_allImages);
    _startRoundTimer();
  }

  void _endGame() {
    _gameTimer.cancel();
    _roundTimer.cancel();
    setState(() {
      _gameEnded = true;
    });
    _showFinalScore();
  }

  void _showFinalScore() {
    _scoreAnimationController.forward();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AnimatedBuilder(
          animation: _scoreAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scoreAnimation.value,
              child: AlertDialog(
                backgroundColor: Colors.white.withOpacity(0.9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text(
                  'Game Over!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars,
                      color: Colors.amber,
                      size: 50 * _scoreAnimation.value,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Final Score: $_score',
                      style: TextStyle(
                        fontSize: 24 * _scoreAnimation.value,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacementNamed(context, '/image_selection');
                        },
                        child: const Text(
                          'Exit',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const VegetablesPage()),
                          );
                        },
                        child: const Text(
                          'Play Again',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _roundTimer.cancel();
    _gameTimer.cancel();
    _scoreAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Column(
                        children: [
                          Text(
                            'Game Time: ${_formatTime(_timeLeftInGame)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Round: $_timeLeftInRound s',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Score: $_score',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: _displayedImages.length,
                    itemBuilder: (context, index) {
                      final imageName = _displayedImages[index];
                      return Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  _getImagePath(imageName),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            imageName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (_isRoundTimeUp && !_gameEnded)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          "Which image is missing?",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: 1,
                          ),
                          itemCount: _currentOptions.length,
                          itemBuilder: (context, index) {
                            final option = _currentOptions[index];
                            return GestureDetector(
                              onTap: () => _checkAnswer(option),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  gradient: LinearGradient(
                                    colors: [Colors.purple.shade300, Colors.blue.shade300],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.asset(
                                    _getImagePath(option),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// Fruits Page
class FruitsPage extends StatefulWidget {
  const FruitsPage({super.key});

  @override
  _FruitsPageState createState() => _FruitsPageState();
}

class _FruitsPageState extends State<FruitsPage> with TickerProviderStateMixin {
  late Timer _roundTimer;
  late Timer _gameTimer;
  int _timeLeftInRound = 20;
  int _timeLeftInGame = 180; // 3 minutes in seconds
  bool _isRoundTimeUp = false;
  late String _missingImage;
  late List<String> _displayedImages;
  late List<String> _allImages;
  final List<String> _fixedOptions = ['banana', 'watermelon', 'mango', 'cherry'];
  late List<String> _currentOptions;
  int _score = 0;
  bool _gameEnded = false;
  late AnimationController _scoreAnimationController;
  late Animation<double> _scoreAnimation;

  String _getImagePath(String imageName) {
    if (['apple', 'pomegranate', 'orange', 'strawberry'].contains(imageName)) {
      return 'assets/spot_the_difference/$imageName.jpg';
    }
    return 'assets/spot_the_difference/$imageName.jpeg';
  }

  @override
  void initState() {
    super.initState();
    _allImages = ['apple', 'pomegranate', 'orange', 'strawberry'];
    _displayedImages = List.from(_allImages);
    _currentOptions = List.from(_fixedOptions);

    _scoreAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scoreAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scoreAnimationController,
      curve: Curves.easeInOut,
    ));

    _startGameTimer();
    _startRoundTimer();
  }

  void _startGameTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeftInGame > 0) {
          _timeLeftInGame--;
        } else {
          _endGame();
        }
      });
    });
  }

  void _startRoundTimer() {
    _timeLeftInRound = 20;
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeftInRound > 0) {
          _timeLeftInRound--;
        } else {
          _isRoundTimeUp = true;
          _roundTimer.cancel();
          _removeRandomImage();
        }
      });
    });
  }

  void _removeRandomImage() {
    final random = Random();
    _missingImage = _allImages[random.nextInt(_allImages.length)];
    _displayedImages = List.from(_allImages)..remove(_missingImage);

    // Randomly select 3 options from _fixedOptions
    _currentOptions = List.from(_fixedOptions)..shuffle();
    _currentOptions = _currentOptions.sublist(0, 3);
    // Add the missing image as the 4th option
    _currentOptions.insert(random.nextInt(_currentOptions.length + 1), _missingImage);
  }

  void _checkAnswer(String selectedOption) {
    if (_gameEnded) return;

    setState(() {
      if (selectedOption == _missingImage) {
        _score += 10;
      } else {
        _score -= 5;
      }
    });

    _isRoundTimeUp = false;
    _displayedImages = List.from(_allImages);
    _startRoundTimer();
  }

  void _endGame() {
    _gameTimer.cancel();
    _roundTimer.cancel();
    setState(() {
      _gameEnded = true;
    });
    _showFinalScore();
  }

  void _showFinalScore() {
    _scoreAnimationController.forward();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AnimatedBuilder(
          animation: _scoreAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scoreAnimation.value,
              child: AlertDialog(
                backgroundColor: Colors.white.withOpacity(0.9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text(
                  'Game Over!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars,
                      color: Colors.amber,
                      size: 50 * _scoreAnimation.value,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Final Score: $_score',
                      style: TextStyle(
                        fontSize: 24 * _scoreAnimation.value,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacementNamed(context, '/image_selection');
                        },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const FruitsPage()),
                          );
                        },
                        child: const Text(
                          'Play Again',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _roundTimer.cancel();
    _gameTimer.cancel();
    _scoreAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Column(
                        children: [
                          Text(
                            'Game Time: ${_formatTime(_timeLeftInGame)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Round: $_timeLeftInRound s',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Score: $_score',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: _displayedImages.length,
                    itemBuilder: (context, index) {
                      final imageName = _displayedImages[index];
                      return Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  _getImagePath(imageName),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            imageName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (_isRoundTimeUp && !_gameEnded)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          "Which image is missing?",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: 1,
                          ),
                          itemCount: _currentOptions.length,
                          itemBuilder: (context, index) {
                            final option = _currentOptions[index];
                            return GestureDetector(
                              onTap: () => _checkAnswer(option),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  gradient: LinearGradient(
                                    colors: [Colors.purple.shade300, Colors.blue.shade300],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.asset(
                                    _getImagePath(option),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// Sports Page
class SportsPage extends StatefulWidget {
  const SportsPage({super.key});

  @override
  _SportsPageState createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> with TickerProviderStateMixin {
  late Timer _roundTimer;
  late Timer _gameTimer;
  int _timeLeftInRound = 20;
  int _timeLeftInGame = 180; // 3 minutes in seconds
  bool _isRoundTimeUp = false;
  late String _missingImage;
  late List<String> _displayedImages;
  late List<String> _allImages;
  final List<String> _fixedOptions = ['tennis', 'volleyball', 'skating', 'swimming'];
  late List<String> _currentOptions;
  int _score = 0;
  bool _gameEnded = false;
  late AnimationController _scoreAnimationController;
  late Animation<double> _scoreAnimation;

  String _getImagePath(String imageName) {
    if (['cricket', 'football', 'kabaddi', 'basketball'].contains(imageName)) {
      return 'assets/spot_the_difference/$imageName.jpg';
    }
    return 'assets/spot_the_difference/$imageName.jpeg';
  }

  @override
  void initState() {
    super.initState();
    _allImages = ['cricket', 'football', 'kabaddi', 'basketball'];
    _displayedImages = List.from(_allImages);
    _currentOptions = List.from(_fixedOptions);

    _scoreAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scoreAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scoreAnimationController,
      curve: Curves.easeInOut,
    ));

    _startGameTimer();
    _startRoundTimer();
  }

  void _startGameTimer() {
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeftInGame > 0) {
          _timeLeftInGame--;
        } else {
          _endGame();
        }
      });
    });
  }

  void _startRoundTimer() {
    _timeLeftInRound = 20;
    _roundTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeftInRound > 0) {
          _timeLeftInRound--;
        } else {
          _isRoundTimeUp = true;
          _roundTimer.cancel();
          _removeRandomImage();
        }
      });
    });
  }

  void _removeRandomImage() {
    final random = Random();
    _missingImage = _allImages[random.nextInt(_allImages.length)];
    _displayedImages = List.from(_allImages)..remove(_missingImage);

    // Randomly select 3 options from _fixedOptions
    _currentOptions = List.from(_fixedOptions)..shuffle();
    _currentOptions = _currentOptions.sublist(0, 3);
    // Add the missing image as the 4th option
    _currentOptions.insert(random.nextInt(_currentOptions.length + 1), _missingImage);
  }

  void _checkAnswer(String selectedOption) {
    if (_gameEnded) return;

    setState(() {
      if (selectedOption == _missingImage) {
        _score += 10;
      } else {
        _score -= 5;
      }
    });

    _isRoundTimeUp = false;
    _displayedImages = List.from(_allImages);
    _startRoundTimer();
  }

  void _endGame() {
    _gameTimer.cancel();
    _roundTimer.cancel();
    setState(() {
      _gameEnded = true;
    });
    _showFinalScore();
  }

  void _showFinalScore() {
    _scoreAnimationController.forward();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AnimatedBuilder(
          animation: _scoreAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scoreAnimation.value,
              child: AlertDialog(
                backgroundColor: Colors.white.withOpacity(0.9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text(
                  'Game Over!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars,
                      color: Colors.amber,
                      size: 50 * _scoreAnimation.value,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Final Score: $_score',
                      style: TextStyle(
                        fontSize: 24 * _scoreAnimation.value,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacementNamed(context, '/image_selection');
                        },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const SportsPage()),
                          );
                        },
                        child: const Text(
                          'Play Again',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _roundTimer.cancel();
    _gameTimer.cancel();
    _scoreAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Column(
                        children: [
                          Text(
                            'Game Time: ${_formatTime(_timeLeftInGame)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Round: $_timeLeftInRound s',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Score: $_score',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: _displayedImages.length,
                    itemBuilder: (context, index) {
                      final imageName = _displayedImages[index];
                      return Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.asset(
                                  _getImagePath(imageName),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            imageName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (_isRoundTimeUp && !_gameEnded)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Text(
                          "Which image is missing?",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: 1,
                          ),
                          itemCount: _currentOptions.length,
                          itemBuilder: (context, index) {
                            final option = _currentOptions[index];
                            return GestureDetector(
                              onTap: () => _checkAnswer(option),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  gradient: LinearGradient(
                                    colors: [Colors.purple.shade300, Colors.blue.shade300],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.asset(
                                    _getImagePath(option),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class MissingImageChallengePage extends StatefulWidget {
  final String category;
  final List<String> images;

  const MissingImageChallengePage({
    super.key,
    required this.category,
    required this.images,
  });

  @override
  _MissingImageChallengePageState createState() => _MissingImageChallengePageState();
}

class _MissingImageChallengePageState extends State<MissingImageChallengePage> {
  late Timer _timer;
  int _timeLeft = 20;
  bool _isTimeUp = false;
  late String _missingImage;
  late List<String> _displayedImages;
  int _score = 0;
  bool _isGameCompleted = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _initializeGame();
  }

  void _initializeGame() {
    final random = Random();
    _missingImage = widget.images[random.nextInt(widget.images.length)];
    _displayedImages = List.from(widget.images)..remove(_missingImage);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          _isTimeUp = true;
          _timer.cancel();
          _showTimeUpDialog();
        }
      });
    });
  }

  void _checkAnswer(String selectedOption) {
    if (selectedOption == _missingImage) {
      setState(() {
        _score += 10;
        _isGameCompleted = true;
        _showSuccessDialog();
      });
    } else {
      setState(() {
        _score -= 10;
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Congratulations!'),
          content: Text('You won! Score: $_score'),
          actions: <Widget>[
            TextButton(
              child: const Text('Play Again'),
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
            ),
          ],
        );
      },
    );
  }

  void _showTimeUpDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Time\'s Up!'),
          content: Text('Your final score: $_score'),
          actions: <Widget>[
            TextButton(
              child: const Text('Try Again'),
              onPressed: () {
                Navigator.of(context).pop();
                _resetGame();
              },
            ),
          ],
        );
      },
    );
  }

  void _resetGame() {
    setState(() {
      _timeLeft = 20;
      _isTimeUp = false;
      _isGameCompleted = false;
      _initializeGame();
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Text(
                      'Time: $_timeLeft',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      'Score: $_score',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "Which image is missing?",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: _displayedImages.length,
                    itemBuilder: (context, index) {
                      final imageName = _displayedImages[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.asset(
                          'assets/spot_the_difference/$imageName.jpg',
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (_isTimeUp || _isGameCompleted)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: widget.images.length,
                    itemBuilder: (context, index) {
                      final option = widget.images[index];
                      return GestureDetector(
                        onTap: () => _checkAnswer(option),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.asset(
                            'assets/spot_the_difference/$option.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}