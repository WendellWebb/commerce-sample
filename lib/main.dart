// ignore_for_file: must_be_immutable

import 'dart:convert';

import 'package:commerce_sample/CartPage.dart';
import 'package:commerce_sample/MyItemsPage.dart';
import 'package:commerce_sample/ProductsPage.dart';
import 'package:commerce_sample/SignupOrLoginPage.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences preferences = await SharedPreferences.getInstance();
  runApp(MyApp(preferences: preferences));
}

class MyApp extends StatefulWidget {
  MyApp({super.key, required this.preferences});
  SharedPreferences preferences;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<dynamic> products = [];
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sample',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: widget.preferences.get("cookie") != null
          ? MyHomePage(
              title: 'Commerce Sample',
              preferences: widget.preferences,
            )
          : SignUpLoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({super.key, required this.title, required this.preferences});
  final String title;
  SharedPreferences preferences;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late SharedPreferences preferences;
  Widget gridview = Center();
  int currentIndex = 0;
  List<dynamic> products = [];
  bool loggedIn = false;

  @override
  void initState() {
    super.initState();
    preferences = widget.preferences;
    getProducts().then((v) {
      if (loggedIn == false) {
        if (loggedIn == false) {
          //Go to log in Page
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) {
                return SignUpLoginPage();
              },
            ),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: () {
              if (mounted) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return Shipped(products: products);
                    },
                  ),
                );
              }
            },
            icon: Icon(Icons.shopping_bag),
            tooltip: "Purchased",
          ),
        ],
      ),
      body: currentIndex == 0
          ? ProductPage(gridView: gridview)
          : CartPage(
              products: products,
              setParentIndex: () {
                setState(() {
                  currentIndex = 0;
                });
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.shopify), label: "Products"),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_checkout_sharp),
            label: "Shopping Cart",
          ),
        ],
      ),
    );
  }

  //Store Products In Cart Page
  Future<void> storeInCart(int productId) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    String? items = preferences.getString("cart items");

    Map<String, dynamic> mappedItems = {};
    if (items != null) {
      items = items.replaceAll(" ", "");
      mappedItems = json.decode(items);
    }
    if (mappedItems.keys.contains(productId.toString())) {
      mappedItems[productId.toString()] = mappedItems[productId.toString()] + 1;
    } else {
      mappedItems[productId.toString()] = 1;
    }

    items = json.encode(mappedItems);
    preferences.setString("cart items", items);
    print(items);

    bool? toastShown = await Fluttertoast.showToast(
      msg: "Product added to Cart",
      toastLength: Toast.LENGTH_LONG,
    );

    print(toastShown);
  }

  Future<void> getProducts() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool connected = await InternetConnection().hasInternetAccess;
    if (connected) {
      if (preferences.getString("cookie") != null) {
        Uri url = Uri.parse(
          "https://devski-064d6c653c43.herokuapp.com/all-products",
        );
        Response response = await get(
          url,
          headers: {"Cookie": ?preferences.getString("cookie")},
        );
        if (response.statusCode == 200) {
          loggedIn = true;
          Map body = jsonDecode(response.body);
          gridview = GridView.builder(
            itemCount: body['products'].length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            padding: EdgeInsets.all(12.0),
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).canvasColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 1,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Image.network(
                      "https://devski-064d6c653c43.herokuapp.com/static/${body['products'][index][2]}",
                      height: 100,
                    ),
                    ElevatedButton(
                      onPressed: () {
                        storeInCart(body['products'][index][1]);
                      },
                      child: Text("Add to cart"),
                    ),
                    Text("${body['products'][index][3]}"),
                  ],
                ),
              );
            },
          );
          setState(() {
            products = body['products'];
          });
          print(body);
        } else {
          loggedIn = false;
          preferences.remove("cookie");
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
                if (mounted) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                }
              },
            ),
          ),
        );
      }
    }
  }
}
