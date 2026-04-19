import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_management_app_using_flutter/pages/category_event.dart';
import 'package:event_management_app_using_flutter/pages/detail_page.dart';
import 'package:event_management_app_using_flutter/services/database.dart';
import 'package:event_management_app_using_flutter/services/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:intl/intl.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Stream? eventStream;
  int eventnumber = 0;
  String?_currentCity,name;

  getthesharedpref()async{
    name = await SharedpreferenceHelper().getUserName();
    setState(() {

    });
  }

  Future<void> _getCurrentCity() async {
    try {
      // ✅ 1. Check if location services (GPS) are ON
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _currentCity = "Turn ON Location";
        });
        return;
      }

      // ✅ 2. Check permission properly
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        setState(() {
          _currentCity = "Permission Denied";
        });
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _currentCity = "Enable permission in settings";
        });
        return;
      }

      // ✅ 3. Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // ✅ 4. Convert coordinates → city
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        String? city = placemarks.first.locality;

        // ✅ FIX Bengaluru vs Bangalore here itself
        if (city != null && city.toLowerCase() == "bengaluru") {
          city = "Bangalore";
        }

        setState(() {
          _currentCity = city ?? "Unknown City";
        });
      } else {
        setState(() {
          _currentCity = "City not found";
        });
      }
    } catch (e) {
      setState(() {
        _currentCity = "Error getting location";
      });
    }
  }
  ontheload() async {
    await getthesharedpref();
    eventStream = await DatabaseMethods().getallEvents();
    _getCurrentCity();
    setState(() {

    });
  }
  bool search = false;
  var queryResultSet = [];
  var tempSearchStore = [];
  TextEditingController searchcontroller = new TextEditingController();

  initiateSearch(value) {
    if (value.length == 0) {
      setState(() {
        queryResultSet = [];
        tempSearchStore = [];
      });
    }
    setState(() {
      search = true;
    });

    var CapitalizedValue =
        value.substring(0, 1).toUpperCase() + value.substring(1);
    if (queryResultSet.isEmpty && value.length == 1) {
      DatabaseMethods().search(value).then((QuerySnapshot docs) {
        for (int i = 0; i < docs.docs.length; ++i) {
          queryResultSet.add(docs.docs[i].data());
        }
      });
    }
    else {
      tempSearchStore = [];
      queryResultSet.forEach((element) {
        if (element['UpdatedName'].startsWith(CapitalizedValue)) {
          setState(() {
            tempSearchStore.add(element);
          });
        }
      });
    }
  }

  @override
  void initState() {
    ontheload();
    super.initState();
  }


Widget allEvents(){
  return StreamBuilder(
      stream: eventStream,
      builder:(context,AsyncSnapshot snapshot){
     return snapshot.hasData
         ? ListView.builder(
       padding: EdgeInsets.zero,
         shrinkWrap: true,
         itemCount: snapshot.data.docs.length,
         itemBuilder : (context,index){
         DocumentSnapshot ds = snapshot.data.docs[index];
         if(_currentCity == ds["Location"]) {
           eventnumber = eventnumber+1;
         }


         String inputDate = ds["Date"];
         DateTime parsedDate = DateTime.parse(inputDate);
         String formattedDate = DateFormat('MMM, dd').format(parsedDate);
         DateTime currentDate = DateTime.now();
         bool hasPassed = currentDate.isAfter(parsedDate);
         return hasPassed?Container():GestureDetector(
      onTap: (){
        Navigator.push(context,MaterialPageRoute(builder:(context)=> DetailPage(
            date: ds["Date"],
            detail: ds["Detail"],
            image: ds["Image"],
            location: ds["Location"],
            name: ds["Name"],
            price: ds["Price"])));
      },
      child: Column(
        children: [
          Container(
            margin:EdgeInsets.only(right:20.0),
            width:MediaQuery.of(context).size.width,
            decoration: BoxDecoration(),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child:Image.asset(
                    "images/events.jpg",
                    height:200,
                    width:MediaQuery.of(context).size.width,
                    fit:BoxFit.cover,
                  ),
                ),
                Container(
                  margin:EdgeInsets.only(left:10.0,top:10.0),
                  width:50,
                  decoration:BoxDecoration(
                    color:Colors.white,
                    borderRadius:BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      formattedDate,
                      textAlign: TextAlign.center,
                      style:TextStyle(
                        color:Colors.black,
                        fontSize: 10.0,
                        fontWeight: FontWeight.bold,),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height:5.0,),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
              ds["Name"],
                textAlign: TextAlign.center,
                style: TextStyle(
                  color:Colors.black,
                  fontSize:24.0,
                  fontWeight: FontWeight.bold,),
              ),
              Padding(
                padding:const EdgeInsets.only(right:20.0),
                child: Text(
                  "\$"+ds["Price"],
                  textAlign: TextAlign.center,
                  style:TextStyle(
                    color:Color(0xff6351ec),
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Icon(Icons.location_on),
              Text(
                ds["Location"],
                textAlign: TextAlign.center,
                style:TextStyle(
                color: Colors.black,
                fontSize:  22.0,
                fontWeight:   FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    ); })
         : Container();
  });
}
  Widget buildResultCard(dynamic data) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 5.0),
      child: Material(
        elevation: 2.0,
        borderRadius: BorderRadius.circular(10),
        child: ListTile(
          title: Text(
            data["Name"] ?? "",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(data["Location"] ?? ""),
          trailing: Text("\$${data["Price"] ?? ""}"),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailPage(
                  date: data["Date"],
                  detail: data["Detail"],
                  image: data["Image"],
                  location: data["Location"],
                  name: data["Name"],
                  price: data["Price"],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _currentCity==null?Center(child: CircularProgressIndicator()):Container(
        padding: EdgeInsets.only(top: 50.0, left: 20.0),
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffE0C3FC), Color(0xff8EC5FC), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        /// FIX: Added SingleChildScrollView
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_outlined),
                  Text(
                    _currentCity!,
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 20.0,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),

              SizedBox(height: 20.0),

              Text(
                "Hello,"+name!,
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 25.0,
                    fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 10.0),

              Text(
                "There are 20 events \n around your location",
                style: TextStyle(
                    color: Color(0xff6351ec),
                    fontSize: 25.0,
                    fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 20.0),

              Container(
                margin: EdgeInsets.only(right: 20.0),
                padding: EdgeInsets.only(left: 20.0),
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10)),
                child: TextField(
                  onChanged: (value){
                    initiateSearch(value.toUpperCase());
                  },
                  controller: searchcontroller,
                  decoration: InputDecoration(
                      suffixIcon: Icon(Icons.search_outlined),
                      border: InputBorder.none,
                      hintText: "Search a Event"),
                ),
              ),

              SizedBox(height: 20.0),
              search
              ? ListView(
                padding:EdgeInsets.only(left:10.0,right:10.0),
                primary:false,
                shrinkWrap:true,
                children:tempSearchStore.map((element){
                  return buildResultCard(element);
                }).toList())

              /// CATEGORY LIST
              :Column(
                children: [
                  Container(
                    height: 120,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Material(
                          elevation: 3.0,
                          borderRadius: BorderRadius.circular(10),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                  builder: (context) =>
                                      CategoriesEvent(eventcategory: "Music")));
                            },
                            child: Container(
                              width: 130,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "images/Music.png",
                                    height: 70,
                                    width: 70,
                                    fit: BoxFit.contain,
                                  ),
                                  Text(
                                    "Music",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 40.0),

                        Material(
                          elevation: 3.0,
                          borderRadius: BorderRadius.circular(10),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                  builder: (context) =>
                                      CategoriesEvent(eventcategory: "Clothes")));
                            },
                            child: Container(
                              width: 130,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "images/clothes.png",
                                    height: 70,
                                    width: 70,
                                    fit: BoxFit.contain,
                                  ),
                                  Text(
                                    "Clothes",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 40.0),

                        Material(
                          elevation: 3.0,
                          borderRadius: BorderRadius.circular(10),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                  builder: (context) =>
                                      CategoriesEvent(eventcategory: "Festival")));
                            },
                            child: Container(
                              width: 130,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "images/Festival.png",
                                    height: 70,
                                    width: 70,
                                    fit: BoxFit.contain,
                                  ),
                                  Text(
                                    "Festival",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 40.0),

                        Material(
                          elevation: 3.0,
                          borderRadius: BorderRadius.circular(10),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(
                                  builder: (context) =>
                                      CategoriesEvent(eventcategory: "Food")));
                            },
                            child: Container(
                              width: 130,
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    "images/Food.png",
                                    height: 70,
                                    width: 70,
                                    fit: BoxFit.contain,
                                  ),
                                  Text(
                                    "Food",
                                    style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 20.0),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Upcoming Events",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: 22.0,
                        fontWeight: FontWeight.bold),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 20.0),
                    child: Text(
                      "See all",
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 18.0,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
             SizedBox(height: 20.0,),
             allEvents(),

            ],
          ),
        ),
      ),
    );
  }
}