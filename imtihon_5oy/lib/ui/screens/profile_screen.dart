import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:imtihon_5oy/auth/auth_service.dart';
import 'package:imtihon_5oy/ui/screens/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? name;
  String? biography;
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    _checkProfileInfo();
  }

  Future<void> _checkProfileInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userData = prefs.getString('userProfile');
    if (userData == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
              builder: (context) =>
                  EditProfileScreen(onSave: _saveProfileInfo)),
        );
      });
    } else {
      _loadProfileInfo(userData);
    }
  }

  void _loadProfileInfo(String userData) {
    final data = jsonDecode(userData);
    setState(() {
      name = data['name'];
      biography = data['biography'];
      imageUrl = data['imageUrl'];
    });
  }

  Future<void> _saveProfileInfo(
      String name, String biography, String imageUrl) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final userProfile = jsonEncode({
      'name': name,
      'biography': biography,
      'imageUrl': imageUrl,
    });
    await prefs.setString('userProfile', userProfile);

    setState(() {
      this.name = name;
      this.biography = biography;
      this.imageUrl = imageUrl;
    });

    await AuthService()
        .saveUserProfileToDatabase(name, biography, imageUrl, userProfile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        centerTitle: true,
        title: Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.more_horiz),
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) =>
                    EditProfileScreen(onSave: _saveProfileInfo),
              ));
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (name != null) ...[
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: imageUrl != null
                          ? NetworkImage(imageUrl!)
                          : AssetImage('assets/images/default_avatar.png'),
                    ),
                    SizedBox(height: 10),
                    Text(
                      name ?? '',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Chef',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    SizedBox(height: 5),
                    Text(
                      biography ?? '',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem('Recipe', '4'),
                  _buildStatItem('Followers', '2.5M'),
                  _buildStatItem('Following', '259'),
                ],
              ),
            ],
            SizedBox(height: 20),
            _buildTabBar(),
            SizedBox(height: 20),
            _buildRecipeCard(
              imageUrl: 'https://via.placeholder.com/150',
              title: 'Traditional spare ribs baked',
              chef: 'By Chef John',
              time: '20 min',
              rating: 4.0,
            ),
            _buildRecipeCard(
              imageUrl: 'https://via.placeholder.com/150',
              title: 'Spice roasted chicken with flavored rice',
              chef: 'By Mark Kelvin',
              time: '20 min',
              rating: 4.0,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xff129575),
        child: Icon(
          CupertinoIcons.add,
          color: Colors.white,
        ),
        shape: CircleBorder(),
        onPressed: () {},
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        notchMargin: 10,
        shape: CircularNotchedRectangle(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SvgPicture.asset('assets/icons/home.svg'),
            Icon(Icons.abc),
            Icon(Icons.abc),
            Icon(Icons.abc),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildTabButton('Recipe', true),
        _buildTabButton('Videos', false),
        _buildTabButton('Tag', false),
      ],
    );
  }

  Widget _buildTabButton(String label, bool isSelected) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isSelected ? Color(0xFF129575) : Colors.grey[200],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecipeCard({
    required String imageUrl,
    required String title,
    required String chef,
    required String time,
    required double rating,
  }) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(imageUrl, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(chef),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.orange, size: 16),
                        SizedBox(width: 4),
                        Text('$rating'),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(time),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
