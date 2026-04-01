import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class PlaylistScreen extends StatefulWidget {
  @override
  _PlaylistScreenState createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final AudioPlayer _player = AudioPlayer();
  late ConcatenatingAudioSource _playlist;
  int _currentIndex = 0;

  final List<String> _songNames = [
    "Song 1",
    "Song 2",
    "Song 3",
  ];

  final List<String> _songPaths = [
    "assets/music_therapy/songs/song1.mp3",
    "assets/music_therapy/songs/song2.mp3",
    "assets/music_therapy/songs/song3.mp3",
  ];

  @override
  void initState() {
    super.initState();
    _loadPlaylist();
  }

  Future<void> _loadPlaylist() async {
    _playlist = ConcatenatingAudioSource(
      children: _songPaths.map((path) => AudioSource.asset(path)).toList(),
    );

    await _player.setAudioSource(_playlist);

    _player.currentIndexStream.listen((index) {
      if (index != null) {
        setState(() {
          _currentIndex = index;
        });
      }
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _playPause() {
    if (_player.playing) {
      _player.pause();
    } else {
      _player.play();
    }
    setState(() {});
  }

  void _nextSong() {
    if (_currentIndex < _playlist.length - 1) {
      _player.seekToNext();
    }
  }

  void _prevSong() {
    if (_currentIndex > 0) {
      _player.seekToPrevious();
    }
  }

  void _playSelectedSong(int index) {
    _player.seek(Duration.zero, index: index);
    _player.play();
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Allows content to go behind AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Transparent AppBar
        elevation: 0, // Removes shadow
        centerTitle: true,
        automaticallyImplyLeading: false, // Prevents default leading spacing
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0), // Adjusted padding
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black), // Changed to black
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          "Music Playlist",
          style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/main/Background.png',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          Column(
            children: [
              SizedBox(height: kToolbarHeight + 10), // Prevents overlap with AppBar
              Expanded(
                child: ListView.builder(
                  itemCount: _songNames.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(
                        _songNames[index],
                        style: TextStyle(color: Colors.black), // Changed to black
                      ),
                      leading: Icon(
                        _currentIndex == index ? Icons.play_arrow : Icons.music_note,
                        color: _currentIndex == index ? Colors.blue : Colors.black, // Changed to black
                      ),
                      onTap: () => _playSelectedSong(index),
                    );
                  },
                ),
              ),
              Divider(color: Colors.black),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Text(
                      "Now Playing: ${_songNames[_currentIndex]}",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: Icon(Icons.skip_previous, size: 40, color: Colors.black), // Changed to black
                          onPressed: _prevSong,
                        ),
                        IconButton(
                          icon: Icon(
                            _player.playing ? Icons.pause : Icons.play_arrow,
                            size: 50,
                            color: Colors.black, // Changed to black
                          ),
                          onPressed: _playPause,
                        ),
                        IconButton(
                          icon: Icon(Icons.skip_next, size: 40, color: Colors.black), // Changed to black
                          onPressed: _nextSong,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
