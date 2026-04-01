import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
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
      theme: ThemeData(
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7E57C2),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const YogaHome(),
    );
  }
}

class YogaHome extends StatelessWidget {
  const YogaHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Remove default background color
      backgroundColor: Colors.transparent,
      // Wrap entire Scaffold with Container for background
      extendBodyBehindAppBar: true, // This makes content go behind app bar
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Make app bar transparent
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/yoga/Background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 70),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Image.asset(
                        'assets/yoga/yoga.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Yoga',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 80),
                    SizedBox(
                      width: 250,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const YogaPosesGrid(isAdvanced: false)),
                          );
                        },
                        child: const Text(
                          'Start Basics',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 250,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const YogaPosesGrid(isAdvanced: true)),
                          );
                        },
                        child: const Text(
                          'Advanced',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class YogaPose {
  final String name;
  final String iconPath;
  final String videoPath;
  final bool isYoutubeVideo;

  YogaPose({
    required this.name,
    required this.iconPath,
    required this.videoPath,
    this.isYoutubeVideo = false,
  });
}

class YogaPosesGrid extends StatelessWidget {
  final bool isAdvanced;

  const YogaPosesGrid({super.key, required this.isAdvanced});

  List<YogaPose> get poses => isAdvanced
      ? [  //this is advance video
    YogaPose(
      name: 'Advanced yoga 1',
      iconPath: 'assets/yoga/yoga15.png',
      videoPath: 'https://youtu.be/ZCy8KZjiCvA',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Advanced yoga 2',
      iconPath: 'assets/yoga/yoga13.png',
      videoPath: 'https://youtu.be/l-cbWXxkGlE',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Advanced yoga 3',
      iconPath: 'assets/yoga/yoga15.png',
      videoPath: 'https://youtu.be/ACV8DBpmbgA',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Advanced yoga 4',
      iconPath: 'assets/yoga/yoga14.png',
      videoPath: 'https://www.youtube.com/watch?v=zzY4TJwunis',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Advanced yoga 5',
      iconPath: 'assets/yoga/yoga16.png',
      videoPath: 'https://www.youtube.com/watch?v=EiuyNqD5pGw',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Advanced yoga 6',
      iconPath: 'assets/yoga/yoga2.jpg',
      videoPath: 'https://youtu.be/MqX5RSEFDko',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Advanced yoga 7',
      iconPath: 'assets/yoga/yoga3.jpg',
      videoPath: 'https://youtu.be/_MOvmX8SsN4',
      isYoutubeVideo: true,
    ),
  ]
      : [ //this is basic videos
    YogaPose(
      name: 'Beginner yoga 1',
      iconPath: 'assets/yoga/yoga4.jpg',
      videoPath: 'https://youtu.be/d2Fh-8RGTEM',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Beginner yoga 2',
      iconPath: 'assets/yoga/yoga10.png',
      videoPath: 'https://youtu.be/doJr1ndrXRU',//https://youtu.be/doJr1ndrXRU
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Beginner yoga 3',
      iconPath: 'assets/yoga/yoga1.jpg',
      videoPath: 'https://youtu.be/GjQP7uA5IZo',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Beginner yoga 4',
      iconPath: 'assets/yoga/yoga7.png',
      videoPath: 'https://youtu.be/Pm9t3phFIWE',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Beginner yoga 5',
      iconPath: 'assets/yoga/yoga8.png',
      videoPath: 'https://youtu.be/lLAv40yZqTM',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Beginner yoga 6',
      iconPath: 'assets/yoga/yoga9.png',
      videoPath: 'https://youtu.be/9JDXawZI8Gw',
      isYoutubeVideo: true,
    ),
    YogaPose(
      name: 'Beginner yoga 8',
      iconPath: 'assets/yoga/yoga11.png',
      videoPath: 'https://youtu.be/yPXMS_DLDGs',
      isYoutubeVideo: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isAdvanced ? 'Advanced Yoga' : 'Basic Yoga',
          style: const TextStyle(color: Colors.black),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/yoga/Background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: poses.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  if (poses[index].isYoutubeVideo) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => InternetVideoPlayerScreen(
                          videoUrl: poses[index].videoPath,
                          isFullScreen: false,
                        ),
                      ),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VideoPlayerScreen(pose: poses[index]),
                      ),
                    );
                  }
                },
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset(
                              poses[index].iconPath,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                            if (poses[index].isYoutubeVideo)
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow,
                                  color: Colors.white,
                                  size: 30,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          poses[index].name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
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
          flags: const YoutubePlayerFlags(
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
            playedColor: const Color(0xFF7E57C2), // Match app theme
            handleColor: const Color(0xFF7E57C2).withOpacity(0.8), // Match app theme
            backgroundColor: Colors.white,
            bufferedColor: Colors.grey,
          ),
          placeholder: Container(
            color: Colors.black,
            child: const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7E57C2)),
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
      child: Column(
        children: [
          const SizedBox(height: 30,),
          Row(
            children: [
              // Back Button
              const SizedBox(width: 2,),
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
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7E57C2)),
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
          progressIndicatorColor: const Color(0xFF7E57C2),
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
      _playerController.dispose();
    } else {
      _playerController.videoPlayerController.dispose();
      _playerController.dispose();
    }
    super.dispose();
  }
}

// Keep the original VideoPlayerScreen for playing asset videos
class VideoPlayerScreen extends StatefulWidget {
  final YogaPose pose;

  const VideoPlayerScreen({super.key, required this.pose});

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> with SingleTickerProviderStateMixin {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;
  late AnimationController _animationController;
  late Animation<double> _animation;
  String? _errorMessage;
  bool _isControlsVisible = true;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    _initializeVideo();
    _animationController.forward();
  }

  void _initializeVideo() {
    try {
      _controller = VideoPlayerController.asset(widget.pose.videoPath);
      _initializeVideoPlayerFuture = _controller.initialize().then((_) {
        if (_controller.value.isInitialized) {
          setState(() {
            _errorMessage = null;
          });
          _controller.play();
          _startHideTimer();
        }
      }).catchError((error) {
        setState(() {
          _errorMessage = 'Error initializing video: $error';
        });
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error creating controller: $e';
      });
    }
  }

  void _startHideTimer() {
    if (_isControlsVisible && !_isDragging) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && !_isDragging) {
          setState(() {
            _isControlsVisible = false;
          });
        }
      });
    }
  }

  void _toggleControls() {
    setState(() {
      _isControlsVisible = !_isControlsVisible;
      if (_isControlsVisible) {
        _startHideTimer();
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: FadeTransition(
        opacity: _animation,
        child: SafeArea(
          child: _errorMessage != null
              ? _buildErrorWidget()
              : _buildVideoPlayer(),
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return FutureBuilder(
      future: _initializeVideoPlayerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return GestureDetector(
            onTap: _toggleControls,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Video
                Center(
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                ),
                // Controls overlay with gradient
                if (_isControlsVisible)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withAlpha(178), // 178/255 ≈ 0.7 opacity
                          Colors.transparent,
                          Colors.transparent,
                          Colors.black.withAlpha(178),
                        ],
                      ),
                    ),
                  ),
                // Controls
                if (_isControlsVisible)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top bar
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back, color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                            ),
                            Expanded(
                              child: Text(
                                widget.pose.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Bottom controls
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Progress bar
                          VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            colors: VideoProgressColors(
                              playedColor: const Color(0xFF7E57C2), // Match app theme
                              bufferedColor: Colors.white.withAlpha(128), // 128/255 ≈ 0.5 opacity
                              backgroundColor: Colors.white.withAlpha(51), // 51/255 ≈ 0.2 opacity
                            ),
                          ),
                          // Control buttons and time
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16,
                              right: 16,
                              bottom: 16,
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    _controller.value.isPlaying
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _controller.value.isPlaying
                                          ? _controller.pause()
                                          : _controller.play();
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.replay,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                  onPressed: () => _controller.seekTo(Duration.zero),
                                ),
                                ValueListenableBuilder(
                                  valueListenable: _controller,
                                  builder: (context, VideoPlayerValue value, child) {
                                    return Text(
                                      '${_formatDuration(value.position)} / ${_formatDuration(value.duration)}',
                                      style: const TextStyle(color: Colors.white),
                                    );
                                  },
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(
                                    Icons.volume_up,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                  onPressed: () {
                                    // Implement volume control
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          );
        } else {
          return const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF7E57C2)),
            ),
          );
        }
      },
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Color(0xFF7E57C2)),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _initializeVideo();
                });
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationController.dispose();
    super.dispose();
  }
}