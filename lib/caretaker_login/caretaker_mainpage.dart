import 'package:flutter/material.dart';
import '../Services/auth_service.dart'; // Import AuthService to fetch student details
import 'caretaker_edit.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: UserListScreen(),
    );
  }
}

class UserListScreen extends StatefulWidget {
  const UserListScreen({Key? key}) : super(key: key);

  @override
  _UserListScreenState createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<String> selectedStudents = []; // To hold the selected student usernames
  String caretakerName = "Caretaker"; // Default caretaker name

  @override
  void initState() {
    super.initState();
    _loadCaretakerDetails(); // Load caretaker details when the app starts
  }

  // Load caretaker details from the backend
  Future<void> _loadCaretakerDetails() async {
    final caretakerDetails = await AuthService().getCaretakerDetails();
    if (caretakerDetails != null) {
      setState(() {
        caretakerName = caretakerDetails["name"] ?? "Caretaker"; // Update the caretaker's name
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/main/Background.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'WELCOME $caretakerName',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'Edit Profile') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => CaretakerEditProfilePage()),
                            );
                          } else if (value == 'Log Out') {
                            Navigator.pop(context);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'Edit Profile',
                            child: Text('Edit Profile'),
                          ),
                          PopupMenuItem(
                            value: 'Log Out',
                            child: Text('Log Out'),
                          ),
                        ],
                        child: CircleAvatar(
                          backgroundColor: Colors.grey[400],
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: selectedStudents.length, // Show the selected students
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: GestureDetector(
                          onTap: () {
                            // Navigate to the student details page when clicked
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StudentDetailsScreen(username: selectedStudents[index]),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 6,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.grey[400],
                                  child: Text(
                                    selectedStudents[index][0], // First letter of the selected username
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 16.0),
                                Text(
                                  selectedStudents[index], // Display the selected username
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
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
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Add Student Lists',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddStudentListScreen(
                  onStudentSelected: (username) {
                    setState(() {
                      selectedStudents.add(username); // Add the selected username to the list
                    });
                    Navigator.pop(context); // Close the Add Student List screen
                  },
                ),
              ),
            );
          }
        },
      ),
    );
  }
}

class AddStudentListScreen extends StatelessWidget {
  final Function(String) onStudentSelected; // Callback to return selected student username

  const AddStudentListScreen({Key? key, required this.onStudentSelected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select a Student'),
        backgroundColor: Colors.teal,
      ),
      body: FutureBuilder<List<String>>(
        future: AuthService().getAllStudents().then((students) => students ?? []), // Convert to non-nullable
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No students found.'));
          } else {
            final usernames = snapshot.data!;
            return ListView.builder(
              itemCount: usernames.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(usernames[index]),
                  onTap: () {
                    onStudentSelected(usernames[index]); // Send selected username back
                  },
                );
              },
            );
          }
        },
      )
    );
  }
}
class StudentDetailsScreen extends StatelessWidget {
  final String username;

  const StudentDetailsScreen({Key? key, required this.username}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(username),
        backgroundColor: Colors.teal,
      ),
      body: Center(
        child: Text(
          'Details of $username',
          style: const TextStyle(
            fontSize: 20.0,
          ),
        ),
      ),
    );
  }
}
