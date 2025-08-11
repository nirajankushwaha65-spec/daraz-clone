import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:loginpage/MainPage/mainpage.dart';
import 'package:loginpage/Registrationpage.dart';
import 'package:loginpage/MainPage/homepage.dart';


class login extends StatefulWidget {
  const login({super.key});

  @override
  State<login> createState() => _testState();
}

class _testState extends State<login> {

  FirebaseAuth _auth = FirebaseAuth.instance;
  Future<void> login() async {
    try {

      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.text,
        password: password.text,
      );

      final User? user = userCredential.user;

      if (user != null) {
        log(_auth.currentUser!.email!);
        Navigator.push(context, MaterialPageRoute(builder: (context)=> Mainpage()));

        Fluttertoast.showToast(
          msg: "Login Successful!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );

      }
      else {
        print("user not found");
      }


    } catch (e, stacktrace) {
      print("Registration Error: $e");
      print("StackTrace: $stacktrace");
    }
  }

  Future<void> _authenticateWithBiometrics() async {
    try {
      bool didAuthenticate = await auth.authenticate(
        localizedReason: 'Please authenticate to login',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      if(didAuthenticate){
        log("logged in");
       Navigator.push(context, MaterialPageRoute(builder: (context)=> homepage()));
      }else{

      }
    } on PlatformException catch (e) {
      if (e.code == 'LockedOut') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Too many failed attempts. Please try again in 30 seconds.",
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
        debugPrint(e.toString());
      }
    }
  }

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  bool obsecure = true;
  bool ischecked =false;

  final LocalAuthentication auth = LocalAuthentication();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: 120,),
                  Center(
                    child: Text("Welcome back!",style: TextStyle(
                      fontSize: 28,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),),
                  ),
                  SizedBox(height: 30,),
                  Image.asset('assets/darazlogo.jpg',height: 100,),
                  SizedBox(height: 50,),
                  TextFormField(controller: email,
                    decoration: InputDecoration(
                      filled: true,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),
                      fillColor: Colors.white60,
                      hintText: "Enter your Email",
                      prefixIcon: Icon(Icons.email),
                    ),),
                  SizedBox(height: 25,),
                  TextFormField(controller: password,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Colors.black,
                            width: 5.0),
                      ),


                      filled: true,
                      fillColor: Colors.white60,
                      hintText: "Enter your password",
                      prefixIcon: Icon(Icons.password),
                    ),),
                  SizedBox(height:4),
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0,left: 240),
                    child: Text("Forget Password",style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange.shade700,
                    ),),
                  ),
                  SizedBox(height:16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Checkbox(value: ischecked,
                          onChanged: (bool? value){
                            setState(() {
                              ischecked = value!;
                            });
                          }),
                      Text("Remember me"),
                    ],
                  ),
                  SizedBox(height:40),
                  Container(
                      height: 50,
                      width: MediaQuery.of(context).size.width,
                      child: OutlinedButton(onPressed: (){
                        login();
                      },
                          child: Text("Login"))),
                  Padding(
                    padding: const EdgeInsets.only(top: 120.0),
                    child: Container(
                        height: 50,
                        width: MediaQuery.of(context).size.width,
                        child: OutlinedButton(onPressed: (){
                        }, child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset("assets/googlelogo.jpg",height: 40,),
                            Text("Sign in with Google"),
                          ],
                        ))),
                  ),
                  SizedBox(height: 15,),
                  Row(

                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("New Memeber?"),
                      InkWell(
                          onTap: (){
                            Navigator.push(context, MaterialPageRoute(builder: (context)=>signup()));
                          },
                          child: Text(" Signup",style: TextStyle(
                              color: Colors.deepOrange.shade700,
                              fontWeight: FontWeight.bold,
                          ),)),
                    ],
                  )

                ],
              ),
            ),
            ),
        );
    }
}
