// ignore: file_names
import 'dart:collection';
import 'dart:convert';

import 'package:commerce_sample/SignupOrLoginPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Shipped extends StatefulWidget {
  Shipped({super.key, required this.products});
  List products;
  @override
  State<Shipped> createState() => _ShippedState();
}

class _ShippedState extends State<Shipped> {
  List<dynamic> purchases = [];
  List products = [];
  SplayTreeMap<DateTime, List> map = SplayTreeMap();

  int totalLenght = 0;
  List<Widget> children = [];
  @override
  void initState() {
    super.initState();
    products = widget.products;

    getPurchases();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("My Purchases"),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          //getPurchases();
        },
        child: totalLenght == 0
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Text("No purchases made yet")],
                ),
              )
            : ListView(children: children),
      ),
    );
  }

  Future<void> getPurchases() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool connected = await InternetConnection().hasInternetAccess;
    Map<int, List> productsMap = {};
    // SplayTreeMap<DateTime, List> map = SplayTreeMap();
    if (connected) {
      if (preferences.getString("cookie") != null) {
        Uri url = Uri.parse(
          "https://devski-064d6c653c43.herokuapp.com/purchases",
        );
        Response response = await get(
          url,
          headers: {"Cookie": preferences.getString("cookie")!},
        );
        if (response.statusCode == 200) {
          Map body = jsonDecode(response.body);
          print(body['purchases'].runtimeType);
          purchases = body['purchases'];
          print(body);
        } else {
          Navigator.pop(context);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => SignUpLoginPage()),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Not Logged in.",
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.black87,
              duration: Duration(seconds: 8),
              action: SnackBarAction(
                textColor: Colors.lightBlue[50],
                label: "Okay",
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
              ),
            ),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "No Internet Connection.",
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.black87,
            duration: Duration(seconds: 8),
            action: SnackBarAction(
              textColor: Colors.lightBlue[50],
              label: "Okay",
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    }
    for (int i = 0; i < purchases.length; i++) {
      DateTime time = DateTime.parse(purchases[i][4]);
      time = DateTime(time.year, time.month, time.day);
      map[time] = [];
    }
    for (int i = 0; i < purchases.length; i++) {
      DateTime time = DateTime.parse(purchases[i][4]);
      time = DateTime(time.year, time.month, time.day);
      map[time]!.add(purchases[i]);
    }

    for (int i = 0; i < products.length; i++) {
      productsMap[products[i][1]] = products[i];
    }
    //Map<DateTime, List> generalMap = {};
    for (int i = map.keys.length - 1; i >= 0; i--) {
      //generalMap[map.keys.toList()[i]] = map[map.keys.toList()[i]]!;
      MapEntry<DateTime, List> entry = map.entries.toList()[i];
      children.add(
        Padding(
          padding: EdgeInsets.fromLTRB(35, 20, 20, 0),
          child: Text(
            "${entry.key.day} - ${entry.key.month} -${entry.key.year}",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ),
      );
      List myPurchases = entry.value;
      if (mounted) {
        for (int i = 0; i < myPurchases.length; i++) {
          DateTime dateTime = DateTime.parse(myPurchases[i][4]);

          children.add(
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16, 16, 16),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(5),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Color.fromRGBO(52, 178, 51, 1),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Text(
                                  "Order Purchased",
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Text(
                                "at ",
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "${dateTime.hour}:${dateTime.minute}",
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "${productsMap[myPurchases[i][3]]![0]} : ",
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                Text(
                                  "${myPurchases[i][1]}",
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            Text(
                              "\$ ${productsMap[myPurchases[i][3]]![3] * myPurchases[i][1]}",
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                          ],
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
      // for (var entry in map.entries) {
      //   children.add(
      //     Padding(
      //       padding: EdgeInsets.fromLTRB(35, 20, 20, 0),
      //       child: Text(
      //         "${entry.key.day} - ${entry.key.month} -${entry.key.year}",
      //         style: TextStyle(
      //           fontSize: 24,
      //           fontWeight: FontWeight.bold,
      //           color: Colors.black54,
      //         ),
      //       ),
      //     ),
      //   );
      //   List myPurchases = entry.value;
      //   if (mounted) {
      //     for (int i = 0; i < myPurchases.length; i++) {
      //       DateTime dateTime = DateTime.parse(myPurchases[i][4]);

      //       children.add(
      //         Padding(
      //           padding: const EdgeInsets.fromLTRB(16.0, 16, 16, 16),
      //           child: Card(
      //             shape: RoundedRectangleBorder(
      //               borderRadius: BorderRadius.circular(10),
      //             ),
      //             elevation: 2,
      //             child: Padding(
      //               padding: EdgeInsets.all(5),
      //               child: Column(
      //                 children: [
      //                   Row(
      //                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                     children: [
      //                       Row(
      //                         children: [
      //                           Icon(
      //                             Icons.check_circle,
      //                             color: Color.fromRGBO(52, 178, 51, 1),
      //                           ),
      //                           Padding(
      //                             padding: const EdgeInsets.symmetric(
      //                               horizontal: 8.0,
      //                             ),
      //                             child: Text(
      //                               "Order Purchased",
      //                               style: TextStyle(fontWeight: FontWeight.w500),
      //                             ),
      //                           ),
      //                         ],
      //                       ),
      //                       Row(
      //                         children: [
      //                           Text(
      //                             "at ",
      //                             style: TextStyle(fontWeight: FontWeight.w500),
      //                           ),
      //                           Text(
      //                             "${dateTime.hour}:${dateTime.minute}",
      //                             style: TextStyle(fontWeight: FontWeight.w500),
      //                           ),
      //                         ],
      //                       ),
      //                     ],
      //                   ),
      //                   Padding(
      //                     padding: const EdgeInsets.symmetric(vertical: 8.0),
      //                     child: Row(
      //                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //                       children: [
      //                         Row(
      //                           children: [
      //                             Text(
      //                               "${productsMap[myPurchases[i][3]]![0]} : ",
      //                               style: TextStyle(fontWeight: FontWeight.w500),
      //                             ),
      //                             Text(
      //                               "${myPurchases[i][1]}",
      //                               style: TextStyle(fontWeight: FontWeight.w500),
      //                             ),
      //                           ],
      //                         ),
      //                         Text(
      //                           "\$ ${productsMap[myPurchases[i][3]]![3] * myPurchases[i][1]}",
      //                           style: TextStyle(fontWeight: FontWeight.w500),
      //                         ),
      //                       ],
      //                     ),
      //                   ),
      //                 ],
      //               ),
      //             ),
      //           ),
      //         ),
      //       );
      //     }
      //   }
      // }
      setState(() {
        children = children;
        totalLenght = purchases.length + map.length;
      });
    }
  }
}
