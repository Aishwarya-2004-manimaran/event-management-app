import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageProfiles extends StatefulWidget {
  const ManageProfiles({super.key});

  @override
  State<ManageProfiles> createState() => _ManageProfilesState();
}

class _ManageProfilesState extends State<ManageProfiles> {
  Stream? userStream;

  @override
  void initState() {
    super.initState();
    userStream =
        FirebaseFirestore.instance.collection("users").snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Manage Profiles")),
      body: StreamBuilder(
        stream: userStream,
        builder: (context, AsyncSnapshot snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            itemCount: snapshot.data.docs.length,
            itemBuilder: (context, index) {
              var user = snapshot.data.docs[index];

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(user["Image"]),
                ),
                title: Text(user["Name"]),
                subtitle: Text(user["Email"]),
              );
            },
          );
        },
      ),
    );
  }
}