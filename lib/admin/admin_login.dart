import 'package:event_management_app_using_flutter/admin/admin_home.dart';
import 'package:flutter/material.dart';

class AdminLogin extends StatefulWidget {
  const AdminLogin({super.key});

  @override
  State<AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<AdminLogin> {
  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();

  void loginAdmin() {
    if (username.text == "admin" && password.text == "1234") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AdminHome()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid Credentials")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Admin Panel",
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),

            SizedBox(height: 30),

            TextField(
              controller: username,
              decoration: InputDecoration(hintText: "Enter Username"),
            ),

            SizedBox(height: 20),

            TextField(
              controller: password,
              obscureText: true,
              decoration: InputDecoration(hintText: "Enter Password"),
            ),

            SizedBox(height: 30),

            ElevatedButton(
              onPressed: loginAdmin,
              child: Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}