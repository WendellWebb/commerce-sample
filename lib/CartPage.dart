// ignore_for_file: file_names

import 'dart:async';
import 'dart:convert';

import 'package:commerce_sample/MyItemsPage.dart';
import 'package:commerce_sample/SignupOrLoginPage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

class CartPage extends StatefulWidget {
  CartPage({super.key, required this.products, required this.setParentIndex});
  List<dynamic> products;
  void Function() setParentIndex;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  SharedPreferences? preferences;
  Map<String, dynamic> items = {};
  List<int> counts = [];
  bool purchased = false;

  @override
  void initState() {
    // TODO: NB:// Does not deal with server
    super.initState();

    getCartData();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      child: items.isEmpty
          ? Center(child: Text("Nothing to show here."))
          : ToastificationWrapper(
              child: Stack(
                children: [
                  ListView(
                    shrinkWrap: true,
                    children: items.entries.map((entry) {
                      TextEditingController controller =
                          TextEditingController();
                      controller.value = TextEditingValue(
                        text: entry.value.toString(),
                      );
                      StreamController<int> valueStream = StreamController();
                      valueStream.add(entry.value);

                      return StreamBuilder(
                        stream: valueStream.stream,
                        builder: (context, asyncSnapshot) {
                          if (asyncSnapshot.hasData) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: ListTile(
                                title: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      widget.products[int.parse(entry.key) -
                                          1][0],
                                    ),
                                    Text(
                                      "\$${widget.products[int.parse(entry.key) - 1][3] * asyncSnapshot.data}",
                                    ),
                                  ],
                                ),
                                trailing: SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.22,
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.1,
                                        //height: MediaQuery.of(context).size.height * 0.06,
                                        child: TextField(
                                          controller: controller,
                                          onChanged: (text) {
                                            text.replaceAll(",", "");
                                            if (text.contains(".") &&
                                                !text.endsWith(".")) {
                                              double v = double.parse(text);
                                              v.round();
                                              valueStream.add(v.toInt());
                                            } else if (!text.contains(".") &&
                                                text.isNotEmpty) {
                                              valueStream.add(int.parse(text));
                                            } else {
                                              valueStream.add(0);
                                            }
                                          },
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            contentPadding: EdgeInsets.all(0),

                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                              borderSide: BorderSide(
                                                color: Colors.black26,
                                                width: 1,
                                                style: BorderStyle.solid,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          removeCartData(entry.key);
                                        },
                                        icon: Icon(Icons.close),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          } else {
                            return SizedBox(height: 0, width: 0);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  items.isNotEmpty
                      ? Positioned(
                          bottom: 10,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  onPressed: purchaseOrder,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: purchased == false
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.inversePrimary
                                        : null,
                                    foregroundColor: Colors.black,
                                  ),
                                  child: Text("Purchase Order"),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SizedBox(height: 0, width: 0),
                  purchased
                      ? Container(
                          height: MediaQuery.of(context).size.height,
                          width: MediaQuery.of(context).size.width,

                          child: Center(child: CircularProgressIndicator()),
                        )
                      : SizedBox(height: 0, width: 0),
                ],
              ),
            ),
    );
  }

  Future<void> purchaseOrder() async {
    bool connected = await InternetConnection().hasInternetAccess;
    if (connected) {
      if (preferences!.getString("cookie") != null) {
        if (purchased == false) {
          for (MapEntry<String, dynamic> entry in items.entries) {
            Uri url = Uri.parse(
              "https://devski-064d6c653c43.herokuapp.com/purchase",
            );
            int keyValue = int.parse(entry.key);
            setState(() {
              purchased = true;
            });
            Response response = await post(
              url,
              body: {
                "product_id": keyValue.toString(),
                "quantity": entry.value.toString(),
                "date": DateTime.now().toString(),
              },
              headers: {"Cookie": preferences!.getString("cookie")!},
            );
            if (response.statusCode == 200) {
              print(response.body);
            } else {
              //Go to log in Page
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) {
                      return SignUpLoginPage();
                    },
                  ),
                );
              }
            }
          }
          /*items.forEach((key, value) async {
            Uri url = Uri.parse("http://10.0.2.2:5000/purchase");
            int keyValue = int.parse(key);
            setState(() {
              purchased = true;
            });
            Response response = await post(
              url,
              body: {
                "product_id": keyValue.toString(),
                "quantity": value.toString(),
                "date": DateTime.now().toString(),
              },
              headers: {"Cookie": preferences!.getString("cookie")!},
            );
            if (response.statusCode == 200) {
              print(response.body);
            }
          });*/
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
                if (mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                }
              },
            ),
          ),
        );
      }
    }

    await preferences!.setString("cart items", "{}");
    if (mounted) {
      toastification.show(
        context: context,
        animationDuration: Duration(seconds: 1),
        type: ToastificationType.success,
        autoCloseDuration: Duration(seconds: 4),
        title: Text("Order Purchased"),
        description: RichText(
          text: const TextSpan(text: 'Order has been purchased. '),
        ),
        alignment: Alignment.bottomCenter,
        direction: TextDirection.ltr,
      );
    }

    Future.delayed(Duration(seconds: 1), () {
      if (mounted) {
        widget.setParentIndex();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) {
              return Shipped(products: widget.products);
            },
          ),
        );
      }
    });
  }

  Future<void> removeCartData(String key) async {
    items.remove(key);
    preferences!.setString("cart items", jsonEncode(items));
    setState(() {});
  }

  Future<void> getCartData() async {
    preferences = await SharedPreferences.getInstance();

    if (preferences != null) {
      String? cartItems = preferences!.getString("cart items");

      if (cartItems != null) {
        items.keys.forEach((value) {
          counts.add(items[value]);
        });
        setState(() {
          items = jsonDecode(cartItems);
        });
      }
    }
  }
}
