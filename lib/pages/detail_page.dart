import 'dart:convert';
import 'package:event_management_app_using_flutter/services/data.dart';
import 'package:event_management_app_using_flutter/services/database.dart';
import 'package:event_management_app_using_flutter/services/shared_pref.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class DetailPage extends StatefulWidget {
  final String image, name, location, date, detail, price;

  const DetailPage({
    super.key,
    required this.date,
    required this.detail,
    required this.image,
    required this.location,
    required this.name,
    required this.price,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int total = 0;
  int ticket = 1;
  String? name, image, id;

  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    total = int.tryParse(widget.price) ?? 0;
    ontheload();

    /// RAZORPAY INIT
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);
  }

  ontheload() async {
    name = await SharedpreferenceHelper().getUserName();
    image = await SharedpreferenceHelper().getUserImage();
    id = await SharedpreferenceHelper().getUserId();
    setState(() {});
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// IMAGE SECTION
              Stack(
                children: [
                  Image.network(
                    widget.image,
                    height: MediaQuery.of(context).size.height / 2,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: MediaQuery.of(context).size.height / 2,
                        width: double.infinity,
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image, size: 50),
                      );
                    },
                  ),

                  SizedBox(
                    height: MediaQuery.of(context).size.height / 2,
                    width: double.infinity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// BACK BUTTON
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            margin: const EdgeInsets.only(top: 20, left: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_outlined,
                              color: Colors.black,
                            ),
                          ),
                        ),

                        /// TITLE SECTION
                        Container(
                          padding: const EdgeInsets.all(20),
                          width: double.infinity,
                          decoration: const BoxDecoration(color: Colors.black45),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.name,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 25,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  const Icon(Icons.calendar_month, color: Colors.white),
                                  const SizedBox(width: 10),
                                  Text(widget.date,
                                      style: const TextStyle(color: Colors.white70, fontSize: 18)),
                                  const SizedBox(width: 20),
                                  const Icon(Icons.location_on_outlined, color: Colors.white),
                                  const SizedBox(width: 10),
                                  Text(widget.location,
                                      style: const TextStyle(color: Colors.white70, fontSize: 18)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),

              const SizedBox(height: 20),

              /// ABOUT
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "About Event",
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 10),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(widget.detail, style: const TextStyle(fontSize: 18)),
              ),

              const SizedBox(height: 20),

              /// TICKET COUNTER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    const Text("Number of Tickets",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 40),

                    Container(
                      width: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black54, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              total += int.tryParse(widget.price) ?? 0;
                              ticket++;
                              setState(() {});
                            },
                            child: const Text("+", style: TextStyle(fontSize: 25)),
                          ),
                          Text(ticket.toString(),
                              style: const TextStyle(
                                  fontSize: 25,
                                  color: Color(0xff6351ec),
                                  fontWeight: FontWeight.bold)),
                          GestureDetector(
                            onTap: () {
                              if (ticket > 1) {
                                total -= int.tryParse(widget.price) ?? 0;
                                ticket--;
                                setState(() {});
                              }
                            },
                            child: const Text("-", style: TextStyle(fontSize: 25)),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// PAYMENT SECTION (ONLY THIS CHANGED)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Amount : ₹${total}",
                        style: const TextStyle(
                            fontSize: 23,
                            color: Color(0xff6351ec),
                            fontWeight: FontWeight.bold)),

                    GestureDetector(
                      onTap: () {
                        if (kIsWeb) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text("Payment works only on mobile")),
                          );
                        } else {
                          openCheckout();
                        }
                      },
                      child: Container(
                        width: 180,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xff6351ec),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text("Book Now",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  /// RAZORPAY FUNCTIONS

  void openCheckout() {
    var options = {
      'key': razorpayKey,
      'amount': total * 100,
      'name': 'Event Booking',
      'description': widget.name,
      'prefill': {
        'contact': '9999999999',
        'email': 'test@email.com'
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      print(e);
    }
  }

  void handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (id == null) return;

    Map<String, dynamic> bookingdetail = {
      "Number": ticket.toString(),
      "Total": total.toString(),
      "Event": widget.name,
      "Location": widget.location,
      "Date": widget.date,
      "Name": name,
      "Image": image,
      "EventImage":widget.image
    };

    await DatabaseMethods().addUserBooking(bookingdetail, id!);
    await DatabaseMethods().addAdminTickets(bookingdetail);

    showDialog(
      context: context,
      builder: (_) => const AlertDialog(
        content: Text("Payment Successful"),
      ),
    );
  }

  void handlePaymentError(PaymentFailureResponse response) {
    showDialog(
      context: context,
      builder: (_) => const AlertDialog(
        content: Text("Payment Failed"),
      ),
    );
  }

  void handleExternalWallet(ExternalWalletResponse response) {}
}