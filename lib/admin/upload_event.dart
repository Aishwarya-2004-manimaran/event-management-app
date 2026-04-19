import 'dart:io';
import 'package:event_management_app_using_flutter/services/database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // ✅ for kIsWeb
import 'package:image_picker/image_picker.dart';
import 'package:random_string/random_string.dart';
import 'package:intl/intl.dart';

class UploadEvent extends StatefulWidget {
  const UploadEvent({super.key});

  @override
  State<UploadEvent> createState() => _UploadEventState();
}

class _UploadEventState extends State<UploadEvent> {
  TextEditingController namecontroller = TextEditingController();
  TextEditingController pricecontroller = TextEditingController();
  TextEditingController locationcontroller = TextEditingController();
  TextEditingController detailcontroller = TextEditingController();

  final List<String> eventcategory = ["Music", "Food", "Clothing", "Festival"];
  String? value;

  final ImagePicker _picker = ImagePicker();
  XFile? selectedImage; // ✅ FIXED

  // ✅ Pick Image
  Future getImage() async {
    var image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage = image;
      setState(() {});
    }
  }
  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay(hour: 10, minute: 00);
  Future<void> _pickDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if(pickedDate != null && pickedDate != selectedDate){
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  String formatTimeOfDay(TimeOfDay time){
    final now = DateTime.now();
    //convert TimeOfDay to DateTime
    final dateTime = DateTime(now.year,now.month,now.day,time.hour,time.minute,0);
    //format to desired format with leading zero
    return DateFormat('hh:mm a').format(dateTime);
  }

  Future<void> _pickTime() async{
    final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
    );

    if(pickedTime != null && pickedTime != selectedTime){
      setState(() {
        selectedTime = pickedTime;
      });
    }
  }


  // ✅ Upload Image (Web + Mobile)
  Future<String> uploadImage() async {
    String addId = randomAlphaNumeric(10);
    Reference firebaseStorageRef =
    FirebaseStorage.instance.ref().child(addId);

    UploadTask task;

    if (kIsWeb) {
      final bytes = await selectedImage!.readAsBytes();
      task = firebaseStorageRef.putData(bytes);
    } else {
      task = firebaseStorageRef.putFile(File(selectedImage!.path));
    }

    var snapshot = await task;
    String downloadUrl = await snapshot.ref.getDownloadURL();
    return downloadUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            margin: EdgeInsets.only(top: 40, left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.arrow_back_ios_new_outlined),
                    ),
                    SizedBox(width: MediaQuery.of(context).size.width / 5.5),
                    Text(
                      "Upload Event",
                      style: TextStyle(
                        color: Color(0xff6351ec),
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // ✅ IMAGE SECTION (FIXED)
                selectedImage != null
                    ? Center(
                  child: kIsWeb
                      ? Image.network(
                    selectedImage!.path,
                    height: 150,
                    width: 150,
                    fit: BoxFit.cover,
                  )
                      : Image.file(
                    File(selectedImage!.path),
                    height: 150,
                    width: 150,
                    fit: BoxFit.cover,
                  ),
                )
                    : Center(
                  child: GestureDetector(
                    onTap: getImage,
                    child: Container(
                      height: 150,
                      width: 150,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors.black45, width: 2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(Icons.camera_alt_outlined),
                    ),
                  ),
                ),

                SizedBox(height: 30),

                // Event Name
                Text("Event Name",
                    style:
                    TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Color(0xffececf8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: namecontroller,
                    decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: "Enter Event Name"),
                  ),
                ),

                SizedBox(height: 30),

                // Price
                Text("Ticket Price",
                    style:
                    TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Color(0xffececf8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: pricecontroller,
                    decoration: InputDecoration(
                        border: InputBorder.none, hintText: "Enter Price"),
                  ),
                ),
                SizedBox(height: 20),

                // Price
                Text("Event Location",
                    style:
                    TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Color(0xffececf8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: locationcontroller,
                    decoration: InputDecoration(
                        border: InputBorder.none, hintText: "Enter location"),
                  ),
                ),

                SizedBox(height: 20),

                // Category
                Text("Select Category",
                    style:
                    TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Color(0xffececf8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      items: eventcategory
                          .map((item) => DropdownMenuItem(
                        value: item,
                        child: Text(item),
                      ))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          value = val;
                        });
                      },
                      hint: Text("Select Category"),
                      value: value,
                    ),
                  ),
                ),

                SizedBox(height: 20),
                Row(
                  children: [
                    GestureDetector(
                        onTap: (){
                          _pickDate();
                        },
                        child: Icon(Icons.calendar_month,color:Colors.blue,size:30.0)),
                    SizedBox(width:10.0),
                    Text(
                      DateFormat('yyyy-MM-dd').format(selectedDate!),
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22.0,
                        fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width:20.0,),
                      GestureDetector(
                        onTap: (){
                          _pickTime();
                        },
                          child: Icon(Icons.alarm,color: Colors.blue,size: 30.0,)),
                      SizedBox(width: 10.0,),
                    Text(
                      formatTimeOfDay(selectedTime!),
                      style: TextStyle(
                        color:Colors.black,
                        fontSize: 22.0,
                        fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
                SizedBox(height: 20.0),

                // Detail
                Text("Event Detail",
                    style:
                    TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Color(0xffececf8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: TextField(
                    controller: detailcontroller,
                    maxLines: 7,
                    decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: "What will be on that event...."),
                  ),
                ),

                SizedBox(height: 20),

                // ✅ UPLOAD BUTTON (FIXED)
                GestureDetector(
                  onTap: () async {
                    if (selectedImage == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Please select an image")),
                      );
                      return;
                    }

                    String imageUrl = await uploadImage();
                    String id = randomAlphaNumeric(10);
                    String firstletter = namecontroller.text.substring(0,1).toUpperCase();

                    Map<String, dynamic> uploadevent = {
                      "Image": imageUrl, // ✅ FIXED
                      "Name": namecontroller.text,
                      "Price": pricecontroller.text,
                      "Category": value,
                      "SearchKey":firstletter,
                      "Location":locationcontroller.text,
                      "Detail": detailcontroller.text,
                      "UpdatedName":namecontroller.text.toUpperCase(),
                      "Date" : DateFormat('yyyy-MM-dd').format(selectedDate!),
                      "Time":formatTimeOfDay(selectedTime!),
                    };

                    await DatabaseMethods()
                        .addEvent(uploadevent, id)
                        .then((value) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.green,
                          content: Text(
                            "Event Uploaded Successfully!!!",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      );

                      // Clear fields

                      setState(() {
                        namecontroller.text  = "";
                        pricecontroller.text = "";
                        detailcontroller.text = " ";
                        selectedImage = null;

                      });
                    });
                  },
                  child: Center(
                    child: Container(
                      height: 50,
                      width: 200,
                      decoration: BoxDecoration(
                        color: Color(0xff6351ec),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          "Upload",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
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
    );
  }
}