import 'package:event_management_app_using_flutter/pages/bottomnav.dart';
import 'package:event_management_app_using_flutter/services/database.dart';
import 'package:event_management_app_using_flutter/services/shared_pref.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class AuthMethod {
  final FirebaseAuth auth = FirebaseAuth.instance;

  getCurrentUser() async {
    return await auth.currentUser;
  }

  signInWithGoogle(BuildContext context) async {
    final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
    final GoogleSignIn googleSignIn = GoogleSignIn(
      clientId: kIsWeb
          ? "969244510283-v1tusbel43gb909cg86l3e2r5osaq8vk.apps.googleusercontent.com"
          : null,
    );

    final GoogleSignInAccount? googleSignInAccount =
    await googleSignIn.signIn();

    if (googleSignInAccount == null) return;

    final GoogleSignInAuthentication? googleSignInAuthentication =
    await googleSignInAccount.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleSignInAuthentication?.idToken,
      accessToken: googleSignInAuthentication?.accessToken,
    );

    UserCredential result =
    await firebaseAuth.signInWithCredential(credential);

    User? userDetails = result.user;
    await SharedpreferenceHelper().saveUserEmail(userDetails!.email!);
    await SharedpreferenceHelper().saveUserName(userDetails.displayName!);
    await SharedpreferenceHelper().saveUserImage(userDetails.photoURL!);
    await SharedpreferenceHelper().saveUserId(userDetails.uid);

    if (userDetails != null) {
      Map<String, dynamic> userInfoMap = {
        "Name": userDetails.displayName,
        "Image": userDetails.photoURL,
        "Email": userDetails.email,
        "Id": userDetails.uid
      };

      await DatabaseMethods()
          .addUserDetail(userInfoMap, userDetails.uid);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Registered Successfully!!!",
            style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
          ),
        ),
      );

      await Future.delayed(Duration(milliseconds: 300));

      if (!context.mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Bottomnav()),
      );
    }
  }
  Future SignOut()async{
    await FirebaseAuth.instance.signOut();
  }

  Future deleteuser()async{
    User? user = await FirebaseAuth.instance.currentUser;
    user?.delete();
  }
}