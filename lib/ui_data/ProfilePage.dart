import 'package:flutter/material.dart';
import '../Models/User.dart';

class ProfilePage extends StatelessWidget {

  final User user;
  final VoidCallback? onLogout;

  ProfilePage(this.user, this.onLogout);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Profile"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [

            SizedBox(height: 30),

            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.indigo,
              child: Icon(
                Icons.person,
                size: 60,
                color: Colors.white,
              ),
            ),

            SizedBox(height: 15),

            Text(
              user.username,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 30),

            ListTile(
              leading: Icon(Icons.person),
              title: Text("Username"),
              subtitle: Text(user.username),
            ),

            Divider(),

            ListTile(
              leading: Icon(Icons.email),
              title: Text("Email"),
              subtitle: Text(user.email),
            ),

            Divider(),

            ListTile(
              leading: Icon(Icons.badge),
              title: Text("User ID"),
              subtitle: Text(user.id.toString()),
            ),

            SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: onLogout,
              icon: Icon(Icons.logout),
              label: Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),

          ],
        ),
      ),
    );
  }
}