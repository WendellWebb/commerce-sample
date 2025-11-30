import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductPage extends StatefulWidget {
  ProductPage({super.key, required this.gridView});
  Widget gridView;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  List<dynamic> products = [];
  @override
  void initState() {
    super.initState();
    //getProducts();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        //getProducts();
      },
      child: widget.gridView,
      // child: GridView.builder(
      //   itemCount: products.length,
      //   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      //     crossAxisCount: 2,
      //     mainAxisSpacing: 10,
      //     crossAxisSpacing: 10,
      //   ),
      //   padding: EdgeInsets.all(12.0),
      //   itemBuilder: (context, index) {
      //     return Container(
      //       decoration: BoxDecoration(
      //         color: Theme.of(context).canvasColor,
      //         boxShadow: [
      //           BoxShadow(
      //             color: Colors.black12,
      //             blurRadius: 1,
      //             spreadRadius: 1,
      //           ),
      //         ],
      //       ),
      //       child: Column(
      //         children: [
      //           Image.network(
      //             "https://sample-backend-2-s12d.onrender.com/static/${products[index][2]}",
      //             height: 100,
      //           ),
      //           ElevatedButton(
      //             onPressed: () {
      //               storeInCart(products[index][1]);
      //             },
      //             child: Text("Add to cart"),
      //           ),
      //           Text("${products[index][3]}"),
      //         ],
      //       ),
      //     );
      //   },
      // ),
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

  //GET Products from server
  /*Future<void> getProducts() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool connected = await InternetConnection().hasInternetAccess;
    if (connected) {
      if (preferences.getString("cookie") != null) {
        Uri url = Uri.parse(
          "https://devski-4ac04e15e7bd.herokuapp.com/all-products",
        );
        Response response = await get(
          url,
          headers: {"Cookie": ?preferences.getString("cookie")},
        );
        if (response.statusCode == 200) {
          Map body = jsonDecode(response.body);
          setState(() {
            products = body['products'];
          });
          print(body);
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
  }*/
}
