import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../Models/User.dart';
import 'SignUp.dart';
import 'HomePage.dart';
import 'package:provider/provider.dart';

class Login extends StatefulWidget {
  @override
  State<Login> createState() {
    return _LoginState();
  }
}

class _LoginState extends State<Login> {

  TextEditingController txtUsername = TextEditingController();
  TextEditingController txtPassword = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text("Login"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: ListView(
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

            SizedBox(height: 20),

            Text(
              "Welcome Back",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),

            SizedBox(height: 5),

            Text(
              "Login to your account",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            SizedBox(height: 30),

            TextField(
              controller: txtUsername,
              decoration: InputDecoration(
                labelText: "Username",
                prefixIcon: Icon(
                  Icons.person,
                  color: Colors.indigo,
                ),
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 15),

            TextField(
              controller: txtPassword,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Password",
                prefixIcon: Icon(
                  Icons.lock,
                  color: Colors.indigo,
                ),
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: login,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: EdgeInsets.all(15),
              ),
              child: Text(
                "Login",
                style: TextStyle(fontSize: 16),
              ),
            ),

            SizedBox(height: 10),

            TextButton(
              child: Text(
                "Create Account",
                style: TextStyle(
                  color: Colors.indigo,
                  fontSize: 16,
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SignUp(),
                  ),
                );
              },
            ),

          ],
        ),
      ),
    );
  }

  Future<void> login() async {

    if (txtUsername.text.trim().isEmpty ||
        txtPassword.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Enter username and password")),
      );
      return;
    }

    try {
      var url = Uri.parse('http://10.0.2.2/todo/login.php');

      var response = await http.post(url, body: {
        'username': txtUsername.text.trim(),
        'password': txtPassword.text,
      });

      var data = jsonDecode(utf8.decode(response.bodyBytes));

      if (!mounted) return;

      if (response.statusCode == 200 && data['success'] == true) {

        User user = User(
          data['user']['id'],
          data['user']['username'],
          data['user']['email'],
          data['user']['token'],
        );

        var cpro = Provider.of<TaskController>(
          context, listen: false,
        );

        cpro.tasks.clear();
        cpro.token = user.token;

        await cpro.getTasks();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomePage(user),
          ),
        );

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login failed")),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Connection Error")),
        );
      }
    }
  }

  @override
  void dispose() {
    txtUsername.dispose();
    txtPassword.dispose();
    super.dispose();
  }

}