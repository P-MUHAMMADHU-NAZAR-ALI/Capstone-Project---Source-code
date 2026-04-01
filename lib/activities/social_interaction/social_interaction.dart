import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Social Interactions',
      theme: ThemeData(
        primarySwatch: Colors.pink,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const SocialInteractionsScreen(),
    );
  }
}

// Internet Video Player Screen
class InternetVideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  final bool isFullScreen;
  final bool isPartialScreen;

  const InternetVideoPlayerScreen({
    Key? key,
    required this.videoUrl,
    this.isFullScreen = false,
    this.isPartialScreen = false,
  }) : super(key: key);

  @override
  _InternetVideoPlayerScreenState createState() {
    return _InternetVideoPlayerScreenState();
  }
}

class _InternetVideoPlayerScreenState extends State<InternetVideoPlayerScreen> {
  late dynamic _playerController;
  bool _isYouTubeVideo = false;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  void _initializePlayer() async {
    try {
      // Check if it's a YouTube URL
      if (widget.videoUrl.contains('youtube.com') || widget.videoUrl.contains('youtu.be')) {
        _isYouTubeVideo = true;
        String? videoId = YoutubePlayer.convertUrlToId(widget.videoUrl);

        if (videoId == null) {
          throw Exception('Invalid YouTube URL');
        }

        _playerController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: YoutubePlayerFlags(
            autoPlay: true,
            mute: false,
            controlsVisibleAtStart: true,
          ),
        );
      }
      // Direct video URL
      else {
        _isYouTubeVideo = false;
        _playerController = VideoPlayerController.networkUrl(
            Uri.parse(widget.videoUrl)
        );
        await _playerController.initialize();

        _playerController.addListener(() {
          setState(() {
            _isPlaying = _playerController.value.isPlaying;
          });
        });

        _playerController = ChewieController(
          videoPlayerController: _playerController,
          autoPlay: true,
          looping: false,
          showControls: true,
          fullScreenByDefault: widget.isFullScreen,
          materialProgressColors: ChewieProgressColors(
            playedColor: Colors.pink,
            handleColor: Colors.pinkAccent,
            backgroundColor: Colors.white,
            bufferedColor: Colors.grey,
          ),
          placeholder: Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            ),
          ),
          autoInitialize: true,
          errorBuilder: (context, errorMessage) {
            return Center(
              child: Text(
                errorMessage,
                style: const TextStyle(color: Colors.white),
              ),
            );
          },
        );
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading video: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // Black background extending almost full screen with a small top gap
          Positioned(
            top: MediaQuery.of(context).padding.top + 20, // Add a small gap from the top
            left: 0,
            right: 0,
            bottom: 0, // Extend to bottom of screen
            child: Container(
              color: Colors.black,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Custom App Bar
                _buildCustomAppBar(context),
                // Video Player Content
                Expanded(
                  child: _buildVideoPlayerContent(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      // color: Colors.red,
      child: Column(
        children: [
          SizedBox(height: 30,),
          Row(
            children: [
              // Back Button
              SizedBox(width: 2,),
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              // Close/Exit Button
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 24),
                onPressed: () {
                  // Optionally add any cleanup or additional logic before closing
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVideoPlayerContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _isLoading = true;
                });
                _initializePlayer();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Center(
      child: _buildPlayer(),
    );
  }

  Widget _buildPlayer() {
    if (_isYouTubeVideo) {
      return YoutubePlayerBuilder(
        player: YoutubePlayer(
          controller: _playerController,
          showVideoProgressIndicator: true,
          progressIndicatorColor: Colors.pink,
        ),
        builder: (context, player) {
          return player;
        },
      );
    } else {
      return AspectRatio(
        aspectRatio: _playerController.videoPlayerController.value.aspectRatio,
        child: Chewie(
          controller: _playerController,
        ),
      );
    }
  }

  @override
  void dispose() {
    if (_isYouTubeVideo) {
      _playerController.close();
    } else {
      _playerController.videoPlayerController.dispose();
      _playerController.dispose();
    }
    super.dispose();
  }
}

// Video Popup Player (Optional, can be modified similarly)
class VideoPopupPlayer extends StatelessWidget {
  final String videoUrl;
  final Widget? thumbnailWidget;

  const VideoPopupPlayer({
    Key? key,
    required this.videoUrl,
    this.thumbnailWidget
  }) : super(key: key);

  void _showVideoPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: InternetVideoPlayerScreen(
          videoUrl: videoUrl,
          isFullScreen: false,
          isPartialScreen: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showVideoPopup(context),
      child: thumbnailWidget ?? Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.pink,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          'Play Video',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

// Full Screen Video Page
class FullScreenVideoPage extends StatelessWidget {
  final String videoUrl;

  const FullScreenVideoPage({Key? key, required this.videoUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: InternetVideoPlayerScreen(
        videoUrl: videoUrl,
        isFullScreen: true,
      ),
    );
  }
}


class SocialInteractionsScreen extends StatefulWidget {
  const SocialInteractionsScreen({super.key});

  @override
  State<SocialInteractionsScreen> createState() => _SocialInteractionsScreenState();
}

class _SocialInteractionsScreenState extends State<SocialInteractionsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _rotateAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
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
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/social_interaction/Background.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.black,
                  size: 24,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
              title: const Text(
                'Social Interactions',
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              centerTitle: true,
              systemOverlayStyle: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
              ),
            ),
            Expanded(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.rotate(
                      angle: _rotateAnimation.value,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildEnhancedCard(
                              context,
                              'Story Telling',
                              'assets/social_interaction/story.png',
                              const StoryScreen(),
                              Colors.blueAccent.shade100,
                              const Color(0xFFFFC0CB),
                            ),
                            const SizedBox(height: 30),
                            _buildEnhancedCard(
                              context,
                              'Social Guidance',
                              'assets/social_interaction/socio.png',
                              const PhotoGridScreen(),
                              Colors.purple.shade100,
                              Colors.purple.shade200,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnhancedCard(BuildContext context, String title, String imagePath,
      Widget nextPage, Color startColor, Color endColor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => nextPage,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              var begin = const Offset(1.0, 0.0);
              var end = Offset.zero;
              var curve = Curves.easeInOutCubic;
              var tween = Tween(begin: begin, end: end).chain(
                CurveTween(curve: curve),
              );
              return SlideTransition(
                position: animation.drive(tween),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      },
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [startColor, endColor],
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: endColor.withAlpha(128),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(25),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(76),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Explore',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black54,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: Colors.black54,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Hero(
                      tag: title,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withAlpha(51),
                        ),
                        child: Image.asset(
                          imagePath,
                          width: 80,
                          height: 80,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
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

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> with TickerProviderStateMixin {
  // Define Internet Video URLs
  final List<String> videoUrls = [
    'https://www.youtube.com/watch?v=domCDwp5u3I',
    'https://www.youtube.com/watch?v=Fm9VUjihKJ4',
    'https://www.youtube.com/watch?v=iGPOUHFYKik',
    'https://www.youtube.com/watch?v=KZMLW-_qx18',
    'https://www.youtube.com/watch?v=ax4nDzGbaM0&t=5s',
    'https://www.youtube.com/watch?v=-DRS8DR0Rck',
    'https://www.youtube.com/watch?v=dId7fITQ6kg',
    'https://www.youtube.com/watch?v=powDJyDnK9o',
  ];

  final List<String> photoPaths = const [
    'assets/social_interaction/never.png',
    'assets/social_interaction/rabbit.png',
    'assets/social_interaction/lionandmouse.jpg',
    'assets/social_interaction/goldenegg.png',
    'assets/social_interaction/bean.png',
    'assets/social_interaction/wolf.png',
    'assets/social_interaction/fox.png',
    'assets/social_interaction/monkey.png',
  ];

  late AnimationController _staggeredController;
  late List<Animation<double>> _itemAnimations;

  @override
  void initState() {
    super.initState();
    _staggeredController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _itemAnimations = List.generate(
      photoPaths.length,
          (index) {
        final startValue = (index * 0.2).clamp(0.0, 0.8);
        final endValue = (startValue + 0.4).clamp(0.0, 1.0);
        return Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggeredController,
            curve: Interval(
              startValue,
              endValue,
              curve: Curves.easeOutBack,
            ),
          ),
        );
      },
    );

    _staggeredController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/social_interaction/Background.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            _buildAnimatedAppBar(),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: photoPaths.length,
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: _itemAnimations[index],
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _itemAnimations[index].value,
                        child: FadeTransition(
                          opacity: _itemAnimations[index],
                          child: child,
                        ),
                      );
                    },
                    child: _buildGridItem(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(int index) {
    return VideoPopupPlayer(
      videoUrl: videoUrls[index],
      thumbnailWidget: Hero(
        tag: 'video_$index',
        child: Container(
          decoration: BoxDecoration(
            color: Colors.pink[100]?.withAlpha((0.8 * 255).toInt()),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              photoPaths[index],
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedAppBar() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: -1.0, end: 0.0),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, value * 100),
          child: child,
        );
      },
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Story Telling',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _staggeredController.dispose();
    super.dispose();
  }
}

class PhotoGridScreen extends StatefulWidget {
  const PhotoGridScreen({super.key});

  @override
  State<PhotoGridScreen> createState() => _PhotoGridScreenState();
}

class _PhotoGridScreenState extends State<PhotoGridScreen>
    with TickerProviderStateMixin {

  final List<String> videoUrls = [
    'https://youtu.be/lhX0I7KRCXI',
    'https://youtu.be/NhicEW9kVt8',
    'https://www.youtube.com/watch?v=-mCrLjVbe6g',
    'https://youtu.be/doriynpOw7o'
  ];

  final List<String> photoPaths = [
    'assets/social_interaction/brushing.png',
    'assets/social_interaction/bedsheet.png',
    'assets/social_interaction/handwash.png',
    'assets/social_interaction/dishwash.png'
  ];

  late AnimationController _staggeredController;
  late List<Animation<double>> _itemAnimations;

  @override
  void initState() {
    super.initState();
    _staggeredController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _itemAnimations = List.generate(
      photoPaths.length,
          (index) {
        final startValue = (index * 0.2).clamp(0.0, 0.8);
        final endValue = (startValue + 0.4).clamp(0.0, 1.0);
        return Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggeredController,
            curve: Interval(
              startValue,
              endValue,
              curve: Curves.easeOutBack,
            ),
          ),
        );
      },
    );

    _staggeredController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/social_interaction/Background.png"),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            _buildAnimatedAppBar(),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: photoPaths.length,
                itemBuilder: (context, index) {
                  return AnimatedBuilder(
                    animation: _itemAnimations[index],
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _itemAnimations[index].value,
                        child: FadeTransition(
                          opacity: _itemAnimations[index],
                          child: child,
                        ),
                      );
                    },
                    child: _buildGridItem(index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(int index) {
    return VideoPopupPlayer(
      videoUrl: videoUrls[index],
      thumbnailWidget: Hero(
        tag: 'social_video_$index',
        child: Container(
          decoration: BoxDecoration(
            color: Colors.pink[100]?.withAlpha((0.8 * 255).toInt()),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(25),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              photoPaths[index],
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedAppBar() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 800),
      tween: Tween(begin: -1.0, end: 0.0),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(value * 100, 0),
          child: child,
        );
      },
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Social Guidance',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _staggeredController.dispose();
    super.dispose();
  }
}