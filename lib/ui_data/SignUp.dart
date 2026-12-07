import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class SignUp extends StatefulWidget {
  @override
  State<SignUp> createState() {
    return _SignUpState();
  }
}

class _SignUpState extends State<SignUp> {

  TextEditingController txtUsername = TextEditingController();
  TextEditingController txtEmail = TextEditingController();
  TextEditingController txtPassword = TextEditingController();
  TextEditingController txtConfirm = TextEditingController();

  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text("Sign Up"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [

            SizedBox(height: 20),

            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.indigo,
              child: Icon(
                Icons.person_add,
                size: 60,
                color: Colors.white,
              ),
            ),

            SizedBox(height: 20),

            Text(
              "Create Account",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),

            SizedBox(height: 5),

            Text(
              "Create your account to manage tasks",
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
              controller: txtEmail,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: Icon(
                  Icons.email,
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

            SizedBox(height: 15),

            TextField(
              controller: txtConfirm,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Confirm Password",
                prefixIcon: Icon(
                  Icons.lock,
                  color: Colors.indigo,
                ),
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: loading ? null : signup,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: EdgeInsets.all(15),
              ),
              child: Text(
                loading ? "Please wait..." : "Create Account",
                style: TextStyle(fontSize: 16),
              ),
            ),

            SizedBox(height: 10),

            TextButton(
              child: Text(
                "Already have an account? Login",
                style: TextStyle(
                  color: Colors.indigo,
                  fontSize: 16,
                ),
              ),
              onPressed: loading ? null : () {
                Navigator.pop(context);
              },
            ),

          ],
        ),
      ),
    );
  }


  Future<void> signup() async {

    if (txtUsername.text.trim().isEmpty ||
        !txtEmail.text.trim().contains('@') ||
        txtPassword.text.length < 8 ||
        txtPassword.text != txtConfirm.text) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Check fields and matching password (8+ characters)",
          ),
        ),
      );

      return;
    }

    setState(() {
      loading = true;
    });

    try {

      var url = Uri.parse('http://10.0.2.2/todo/signup.php');

      var response = await http.post(url, body: {
        'username': txtUsername.text.trim(),
        'email': txtEmail.text.trim(),
        'password': txtPassword.text,
      }).timeout(Duration(seconds: 12));

      var data = jsonDecode(utf8.decode(response.bodyBytes));

      if (!mounted) return;

      if (response.statusCode == 201 &&
          data['success'] == true) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Account created. Please login."),
          ),
        );

        Navigator.pop(context);

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['message']?.toString() ?? "Registration failed",
            ),
          ),
        );

      }

    } catch (e) {

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Connection Error")),
        );
      }

    } finally {

      if (mounted) {
        setState(() {
          loading = false;
        });
      }

    }
  }


  @override
  void dispose() {
    txtUsername.dispose();
    txtEmail.dispose();
    txtPassword.dispose();
    txtConfirm.dispose();
    super.dispose();
  }

}