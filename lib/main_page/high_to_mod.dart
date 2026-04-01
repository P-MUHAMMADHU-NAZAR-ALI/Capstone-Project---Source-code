import 'package:flutter/material.dart';
import 'package:braines/activities/breathing_exercise/breathing_exercise.dart';
import 'package:braines/activities/scribbling_thoughts/scribbling_thoughts.dart';
import 'package:braines/activities/yoga/yoga.dart';

void main() {
  runApp(MaterialApp(home: HighToModPage()));
}

class HighToModPage extends StatelessWidget {
  final List<Activity> activities = [
    Activity('Scribbling thoughts', 'Express feelings through creative writing.', 'assets/main_page_app/high_to_mod/scribbling thoughts.jpg'),
    Activity('Yoga', 'Relax body with mindful stretches.', 'assets/main_page_app/high_to_mod/yoga.jpg'),
    Activity('Breathing exercise', 'Calm mind through deep breathing.', 'assets/main_page_app/high_to_mod/breathing exercise.jpg'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(image: DecorationImage(image: AssetImage('assets/main/Background.png'), fit: BoxFit.cover)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 50),
              Row(
                children: [
                  IconButton(icon: Icon(Icons.arrow_back, color: Colors.black), onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  }),
                  SizedBox(width: 8),
                  Text('HIGH STRESS TO MODERATE STRESS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                ],
              ),
              SizedBox(height: 24),
              Expanded(
                child: GridView.builder(
                  itemCount: activities.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 16.0, mainAxisSpacing: 16.0),
                  itemBuilder: (context, index) => ActivityCard(activity: activities[index]),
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
            TextButton.icon(onPressed: () {}, icon: Icon(Icons.home, color: Colors.black), label: Text('Home', style: TextStyle(fontSize: 18, color: Colors.black))),
            TextButton.icon(onPressed: () {}, icon: Icon(Icons.search, color: Colors.black), label: Text('Search', style: TextStyle(fontSize: 18, color: Colors.black))),
          ],
        ),
      ),
    );
  }
}

class Activity {
  final String title, description, iconPath;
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

  void _onEnter(PointerEvent details) => setState(() => _scale = 1.1);
  void _onExit(PointerEvent details) => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      child: GestureDetector(
        onTap: () {
          if (widget.activity.title == "Breathing exercise") {
            Navigator.push(context, MaterialPageRoute(builder: (context) => BreathingExerciseHomePage()));
          } else if (widget.activity.title == "Scribbling thoughts") {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ScribblingThoughtsPage()));
          } else if (widget.activity.title == "Yoga") {
            Navigator.push(context, MaterialPageRoute(builder: (context) => YogaHome()));
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (context) => ActivityDetailPage(activity: widget.activity)));
          }
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..scale(_scale),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset(widget.activity.iconPath, width: 48, height: 48),
                  SizedBox(height: 8),
                  Text(widget.activity.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  SizedBox(height: 4),
                  Text(widget.activity.description, style: TextStyle(fontSize: 14, color: Colors.grey), textAlign: TextAlign.center),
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Center(child: Text(activity.description)),
    );
  }
}