import 'package:flutter/material.dart';
import 'package:braines/activities/art_therapy/art_therapy.dart';
import 'package:braines/activities/music_therapy/music_therapy.dart';
import 'package:braines/activities/Struggle_to_strength/Struggle_to_strength.dart';
import 'package:braines/activities/laughter_theropy/laughter_theropy.dart';


void main() {
  runApp(MaterialApp(
    home: MediumToPeacePage(),
  ));
}

class MediumToPeacePage extends StatelessWidget {
  final List<Map<String, String>> activities = [
    {
      'title': 'Music Therapy',
      'description': 'Relive your cherished moments.',
      'logo': 'assets/main_page_app/mod_to_peace/Music therapy.jpg',
    },
    {
      'title': 'Art Therapy',
      'description': 'Express yourself through creativity.',
      'logo': 'assets/main_page_app/mod_to_peace/Art therapy.png',
    },
    {
      'title': 'Laughter Therapy',
      'description': 'Find joy in moments of laughter.',
      'logo': 'assets/main_page_app/mod_to_peace/Laugh therapy.png',
    },
    {
      'title': 'Struggle to Strength',
      'description': 'Transform struggles into strength.',
      'logo': 'assets/main_page_app/mod_to_peace/Struggle to strength.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/main/Background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 50),
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  SizedBox(width: 8),
                  Text(
                    'MODERATE STATE TO PEACEFUL STATE',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
              Expanded(
                child: GridView.builder(
                  itemCount: activities.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.0,
                    mainAxisSpacing: 16.0,
                  ),
                  itemBuilder: (context, index) {
                    final activity = activities[index];
                    return ActivityCard(
                      title: activity['title']!,
                      description: activity['description']!,
                      logo: activity['logo']!,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () {
                // Add functionality for Home button
              },
              icon: Icon(
                Icons.home,
                color: Colors.black,
              ),
              label: Text(
                'Home',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () {
                // Add functionality for Search button
              },
              icon: Icon(
                Icons.search,
                color: Colors.black,
              ),
              label: Text(
                'Search',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ActivityCard extends StatefulWidget {
  final String title;
  final String description;
  final String logo;

  ActivityCard({
    required this.title,
    required this.description,
    required this.logo,
  });

  @override
  _ActivityCardState createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> {
  double _scale = 1.0;

  void _onEnter(PointerEvent details) {
    setState(() {
      _scale = 1.1; // Scale up on hover
    });
  }

  void _onExit(PointerEvent details) {
    setState(() {
      _scale = 1.0; // Reset scale on exit
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      child: GestureDetector(
        onTap: () {
          if (widget.title == 'Art Therapy') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ArtTherapyPage()),
            );
          } else if (widget.title == 'Music Therapy') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MusicTherapyPage()),
            );
          } else if (widget.title == 'Struggle to Strength') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => GalleryScreen()),
            );
          } else if (widget.title == 'Laughter Therapy') {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => laughtertheropypage()),
            );
          }
          else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ActivityDetailPage(
                  title: widget.title,
                  description: widget.description,
                ),
              ),
            );
          }
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..scale(_scale),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(
                    widget.logo,
                    height: 48,
                    width: 48,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(height: 8),
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4),
                  Text(
                    widget.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ActivityDetailPage extends StatelessWidget {
  final String title;
  final String description;

  ActivityDetailPage({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text(description),
      ),
    );
  }
}
