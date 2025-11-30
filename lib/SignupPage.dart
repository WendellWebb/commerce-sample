//Sign Up Page
import 'dart:convert';

import 'package:commerce_sample/main.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});
  @override
  State<SignUp> createState() => _SignUpState();
}

//Sign Up Page Details
class _SignUpState extends State<SignUp> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  bool obscurePassword = false;
  String? email;
  String? password;
  String? passwordConfirmation;
  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            //Form TITLE
            Row(
              children: [
                Text(
                  "Register",
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.normal,
                    color: Theme.of(context).colorScheme.inversePrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.0),

            //EMAIL
            TextFormField(
              decoration: InputDecoration(
                label: Text("Email"),
                hintText: "Use a fake or non existing mail",
                hintStyle: TextStyle(color: Colors.black45),
              ),
              validator: validateEmail,
              onSaved: emailSaved,
            ),
            SizedBox(height: 12.0),

            //PASSWORD
            TextFormField(
              decoration: InputDecoration(
                label: Text("Password"),
                hintText: "Password",
                hintStyle: TextStyle(color: Colors.black45),
                suffix: IconButton(
                  onPressed: obscureText,
                  icon: obscurePassword == true
                      ? Icon(Icons.visibility)
                      : Icon(Icons.visibility_off),
                ),
              ),
              obscureText: obscurePassword,
              validator: validatePassword,
              onChanged: passwordSaved,
            ),
            SizedBox(height: 12.0),

            //PASSWORD Confirmation
            TextFormField(
              decoration: InputDecoration(
                label: Text("Password confirmation"),
                hintText: "Confirmation",
                hintStyle: TextStyle(color: Colors.black45),
                suffix: IconButton(
                  onPressed: obscureText,
                  icon: obscurePassword == true
                      ? Icon(Icons.visibility)
                      : Icon(Icons.visibility_off),
                ),
              ),
              validator: compareTwoPasswords,
              obscureText: obscurePassword,
            ),

            //Submit BUTTON in a padding
            SizedBox(height: 24.0),
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: ElevatedButton(
                onPressed: submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.inversePrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(5),
                  ),
                  foregroundColor: Colors.black,
                ),
                child: Text("Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Submit form to server and get Response
  Future<void> submitForm() async {
    //TODO: Change to https in production
    if (_formKey.currentState!.validate() == true) {
      _formKey.currentState!.save();
      bool connected = await InternetConnection().hasInternetAccess;
      if (connected == true) {
        Uri url = Uri.parse(
          'https://devski-064d6c653c43.herokuapp.com/register',
        );
        String name = "randomName";
        Response response = await post(
          url,
          body: {"email": email, "password": password, "name": name},
        );

        if (response.statusCode == 200) {
          Map body = jsonDecode(response.body);
          if (body['created'] == true) {
            SharedPreferences preferences =
                await SharedPreferences.getInstance();
            String sessionCookie = response.headers['set-cookie']!
                .split(";")
                .first;
            bool preferenceStored = await preferences.setString(
              "cookie",
              sessionCookie,
            );
            if (preferenceStored) {
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) {
                      return MyHomePage(
                        title: "Commerce Sample",
                        preferences: preferences,
                      );
                    },
                  ),
                );
              }
            }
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
    }
  }

  //Validate Email on Frontend
  String? validateEmail(String? email) {
    if (email != null) {
      String mail = email.trim();
      if (mail.length > 3) {
        return null;
      } else {
        return "Email too short";
      }
    } else {
      return "Email is empty";
    }
  }

  //Validate Password on Frontend
  String? validatePassword(String? password) {
    if (password != null) {
      String mail = password.trim();
      if (mail.length > 7) {
        return null;
      } else {
        print(password);

        return "Must be at least 8 characters";
      }
    } else {
      return "Password is empty";
    }
  }

  //Compare Password with Password Confirmation
  String? compareTwoPasswords(String? passwordConfirmation) {
    if (passwordConfirmation != null) {
      if (passwordConfirmation == password) {
        return null;
      } else {
        return "Passwords are not equal";
      }
    } else {
      return "Password confirmation is empty";
    }
  }

  void passwordSaved(String? passwordValue) {
    password = passwordValue;
  }

  void emailSaved(String? emailValue) {
    email = emailValue;
  }

  void obscureText() {
    setState(() {
      obscurePassword = !obscurePassword;
    });
    print(obscurePassword);
  }
}
