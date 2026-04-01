import 'package:flutter/material.dart';
import 'playlist.dart'; // Importing PlaylistsScreen

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Music Therapy',
      debugShowCheckedModeBanner: false,
      home: MusicTherapyPage(),
    );
  }
}

class MusicTherapyPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Music Therapy',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              'assets/main/Background.png',
              fit: BoxFit.cover,
            ),
          ),
          // Semi-transparent overlay for better contrast
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.3),
            ),
          ),
          // Centered rectangular logo
          Align(
            alignment: Alignment(0, -0.3),
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/main_page_app/mod_to_peace/Music therapy.jpg'),
                  fit: BoxFit.contain,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          // Enlarged Circular Playlists Button
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 80.0),
              child: GestureDetector(
                onTap: () {
                  // Navigate to Playlists screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PlaylistScreen(),
                    ),
                  );
                },
                child: Container(
                  width: 120, // Increased size
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFff8a00), Color(0xFFda1b60)], // Orange to Pink gradient
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFF8C00).withOpacity(0.6), // Soft glowing effect
                        blurRadius: 15,
                        spreadRadius: 3,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '🎵\nPlaylists\n🎶', // Adding line breaks for better fit
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18, // Increased font size
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Times New Roman',
                        letterSpacing: 1.1,
                      ),
                    ),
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
