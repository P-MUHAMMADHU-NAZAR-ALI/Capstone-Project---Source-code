import 'package:flutter/material.dart';
import '../services/auth_service.dart'; // Import AuthService to update caretaker details

class CaretakerEditProfilePage extends StatefulWidget {
  @override
  _CaretakerEditProfilePageState createState() => _CaretakerEditProfilePageState();
}

class _CaretakerEditProfilePageState extends State<CaretakerEditProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCaretakerDetails(); // Fetch caretaker details when the page loads
  }

  // Fetch caretaker details from the backend
  Future<void> _fetchCaretakerDetails() async {
    try {
      final caretakerDetails = await AuthService().getCaretakerDetails();
      if (caretakerDetails != null) {
        setState(() {
          _nameController.text = caretakerDetails["name"];
          _usernameController.text = caretakerDetails["username"]; // Populate username
          _emailController.text = caretakerDetails["email"];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to fetch caretaker details.')),
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Save updated caretaker details
  Future<void> _saveProfile() async {
    // Basic validation
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields.')),
      );
      return;
    }

    final profileData = {
      "name": _nameController.text,
      "username": _usernameController.text, // Include username in the update
      "email": _emailController.text,
    };

    try {
      final isUpdated = await AuthService().updateCaretakerProfile(profileData);
      if (isUpdated) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
        Navigator.pop(context, _nameController.text); // Return the updated name
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update profile.')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/main/Background.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.share, color: Colors.black),
                        onPressed: () {
                          // Add share functionality here
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage('assets/breathing_exercise/logo.png')
                        as ImageProvider,
                      ),
                      IconButton(
                        icon: Icon(Icons.camera_alt, color: Colors.black),
                        onPressed: () {
                          // Add image picker functionality here
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Edit Profile',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildTextField('Name', _nameController),
                  _buildTextField('Username', _usernameController, enabled: false), // Disable username field
                  _buildTextField('Email', _emailController),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFE91E63),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    ),
                    child: Text(
                      'Update',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        enabled: enabled, // Add this line
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}