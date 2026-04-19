import 'package:event_management_app_using_flutter/admin/admin_login.dart';
import 'package:event_management_app_using_flutter/services/auth.dart';
import 'package:flutter/material.dart';


class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Container(
              width: 420,
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    "images/onboarding.png",
                    height: 380,
                    fit: BoxFit.contain,
                  ),

                  SizedBox(height: 30),

                  Text(
                    "Unlock the Future of",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 30.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Event Booking App",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xff6351ec),
                      fontSize: 30.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                SizedBox(height:30.0),
                  Text(
                    "Discover,book and experience unforgettable moment effortlessly!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 20.0,
                    ),
                  ),
                  SizedBox(height:50.0,),
                 GestureDetector(
                   onTap: (){
                     AuthMethod().signInWithGoogle(context);
                   },
                    child: Container(
                      height:70,
                      margin:EdgeInsets.only(left:30.0,right:30.0),
                      decoration: BoxDecoration(color: Color(0xff6351ec),borderRadius:BorderRadius.circular(40),),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                        Image.asset("images/google.png",height: 30,width: 30,fit:BoxFit.cover,),
                        SizedBox(width:20.0,),
                          Text(
                          "Sign in with Google",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 23.0,
                          ),
                        ),
                      ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AdminLogin()),
                      );
                    },
                    child: Container(
                      height: 60,
                      margin: EdgeInsets.symmetric(horizontal: 30),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Center(
                        child: Text(
                          "Admin Panel",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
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