import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../main.dart';
import 'high_to_mod.dart';
import 'mod_to_peace.dart';
import 'peace_to_stable.dart';
import 'package:braines/main_page/editpage.dart';
import '../services/auth_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StudentHomePage(),
    );
  }
}

class StudentHomePage extends StatefulWidget {
  @override
  _StudentHomePageState createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  String studentName = "Student";
  String? _stressLevel;
  bool _isLoading = true;
  bool _hasError = false;

  OverlayEntry? _overlayEntry;
  bool _isOverlayVisible = false;

  @override
  void initState() {
    super.initState();
    _loadStudentDetails();
    _loadStoredStudentName();
    _getStressLevel();
  }

  Future<void> _getStressLevel() async {
    try {
      final response = await http.get(
        Uri.parse('https://path-node.onrender.com/getStressLevel'),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final level = jsonData['stressLevel'];
        setState(() {
          _stressLevel = level?.toString().toLowerCase().trim();
          _isLoading = false;
        });
      } else {
        // Fallback to 'medium' so categories always show
        setState(() {
          _stressLevel = 'medium';
          _isLoading = false;
        });
      }
    } catch (e) {
      // Fallback to 'medium' so categories always show
      setState(() {
        _stressLevel = 'medium';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadStoredStudentName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? storedName = prefs.getString("studentName");
    if (storedName != null) {
      setState(() {
        studentName = storedName;
      });
    }
  }

  Future<void> _loadStudentDetails() async {
    final studentDetails = await AuthService().getStudentDetails();
    if (studentDetails != null) {
      setState(() {
        studentName = studentDetails["name"] ?? "Student";
      });
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("studentName", studentName);
    }
  }

  void _toggleOverlay(BuildContext context) {
    if (_isOverlayVisible) {
      _removeOverlay();
    } else {
      _showOverlay(context);
    }
  }

  void _showOverlay(BuildContext context) {
    _overlayEntry = OverlayEntry(
      builder: (_) => Positioned(
        top: 80,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            width: 150,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0,4))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Edit Profile'),
                  onTap: () async {
                    _removeOverlay();
                    final updatedName = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EditProfilePage()),
                    );
                    if (updatedName is String) {
                      setState(() => studentName = updatedName);
                    }
                  },
                ),
                ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  onTap: () async {
                    _removeOverlay();
                    SharedPreferences prefs = await SharedPreferences.getInstance();
                    await prefs.clear();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => IPhone13And14Page()),
                          (_) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Overlay.of(context)!.insert(_overlayEntry!);
    _isOverlayVisible = true;
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _isOverlayVisible = false;
  }

  @override
  Widget build(BuildContext context) {
    bool isHigh = _stressLevel == 'high';
    bool isMed  = _stressLevel == 'medium';
    bool isLow  = _stressLevel == 'low';

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/main/Background.png', fit: BoxFit.cover)),
          Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal:16, vertical:24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome $studentName',
                            style: TextStyle(fontSize:24,fontWeight:FontWeight.bold)
                        ),
                        if (_stressLevel != null)
                          Text('Stress Level: $_stressLevel',
                              style: TextStyle(fontSize:16,color:Colors.redAccent)
                          ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.account_circle, size:40),
                      onPressed: () => _toggleOverlay(context),
                    ),
                  ],
                ),
              ),
              SizedBox(height:20),
              Expanded(
                child: _isLoading
                    ? Center(child:CircularProgressIndicator())
                    : _hasError
                    ? Center(child: Text('Error loading stress level'))
                    : ListView(
                  padding: EdgeInsets.all(16),
                  children: [
                    // High banner: enabled only if stress == high
                    IgnorePointer(
                      ignoring: !isHigh,
                      child: Opacity(
                        opacity: isHigh ? 1.0 : 0.5,
                        child: BannerCard(
                          imagePath: 'assets/main_page_app/high_banner.jpg',
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (_) => HighToModPage()));
                          },
                        ),
                      ),
                    ),
                    SizedBox(height:16),

                    // Medium banner: enabled only if stress == medium
                    IgnorePointer(
                      ignoring: !isMed,
                      child: Opacity(
                        opacity: isMed ? 1.0 : 0.5,
                        child: BannerCard(
                          imagePath: 'assets/main_page_app/medium_banner.jpg',
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (_) => MediumToPeacePage()));
                          },
                        ),
                      ),
                    ),
                    SizedBox(height:16),

                    // Low banner: enabled only if stress == low
                    IgnorePointer(
                      ignoring: !isLow,
                      child: Opacity(
                        opacity: isLow ? 1.0 : 0.5,
                        child: BannerCard(
                          imagePath: 'assets/main_page_app/low_banner.jpg',
                          onTap: () {
                            Navigator.push(context,
                                MaterialPageRoute(builder: (_) => PeaceToStablePage()));
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () {},
              icon: Icon(Icons.home),
              label: Text('Home', style: TextStyle(fontSize:18)),
            ),
            TextButton.icon(
              onPressed: () {},
              icon: Icon(Icons.search),
              label: Text('Search', style: TextStyle(fontSize:18)),
            ),
          ],
        ),
      ),
    );
  }
}

class BannerCard extends StatelessWidget {
  final String imagePath;
  final VoidCallback onTap;
  const BannerCard({ required this.imagePath, required this.onTap, Key? key }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
              image: AssetImage(imagePath), fit: BoxFit.cover
          ),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius:8, offset:Offset(0,4))],
        ),
      ),
    );
  }
}