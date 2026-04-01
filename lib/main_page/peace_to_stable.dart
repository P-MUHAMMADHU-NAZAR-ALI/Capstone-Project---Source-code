import 'package:flutter/material.dart';
import 'package:braines/activities/spot_the_difference/spot_the_difference.dart'; // Import Spot the Difference page
import 'package:braines/activities/puzzle_solving/puzzle_solving.dart'; // Import Puzzle Solving page
import 'package:braines/activities/social_interaction/social_interaction.dart'; // Import social interaction page

void main() {
  runApp(MaterialApp(
    home: PeaceToStablePage(),
  ));
}

class PeaceToStablePage extends StatelessWidget {
  final List<Activity> activities = [
    Activity('Puzzle solving', 'Boost problem-solving and thinking skills.', 'assets/main_page_app/peace_to_stable/puzzle solving.jpg'),
    Activity('Social interaction', 'Strengthen communication and empathy.', 'assets/main_page_app/peace_to_stable/Social interaction.jpg'),
    Activity('Spot the difference', 'Sharpen observation and attention skills.', 'assets/main_page_app/peace_to_stable/spot the difference.jpg'),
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
                    'PEACEFUL STATE TO STABLE STATE',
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
                    return ActivityCard(activity: activities[index]);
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
              onPressed: () {},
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
              onPressed: () {},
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

class Activity {
  final String title;
  final String description;
  final String iconPath;

  Activity(this.title, this.description, this.iconPath);
}

class ActivityCard extends StatefulWidget {
  final Activity activity;
  ActivityCard({required this.activity});

  @override
  _ActivityCardState createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> {
  double _scale = 1.0;

  void _onEnter(PointerEvent details) {
    setState(() {
      _scale = 1.1;
    });
  }

  void _onExit(PointerEvent details) {
    setState(() {
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      child: GestureDetector(
        onTap: () {
          if (widget.activity.title == "Spot the difference") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SpotTheDifferencePage(),
              ),
            );
          } else if (widget.activity.title == "Puzzle solving") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BlockPuzzleApp(),
              ),
            );
          } else if (widget.activity.title == "Social interaction") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SocialInteractionsScreen(),
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ActivityDetailPage(activity: widget.activity),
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
                    widget.activity.iconPath,
                    width: 48,
                    height: 48,
                  ),
                  SizedBox(height: 8),
                  Text(
                    widget.activity.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 4),
                  Text(
                    widget.activity.description,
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
  final Activity activity;
  ActivityDetailPage({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(activity.title),
      ),
      body: Center(
        child: Text(activity.description),
      ),
    );
  }
}
