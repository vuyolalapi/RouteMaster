import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/screens/home_screen.dart';
import 'package:routemaster/screens/selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _checkUserLoggedIn();
  }

  // Check if the user is already logged in
  void _checkUserLoggedIn() async {
    User? user = _auth.currentUser;

    if (user != null) {
      // User is logged in, navigate to the home screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreenNavBar(),
          ),
        );
      });
    } else {
      // User is not logged in, navigate to the login screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const SelectionScreen(),
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            const Image(
              image: AssetImage('assets/logo.png'),
            ),
            Container(
              color: Colors.white,
              width: 100,
              height: 100,
              child: const LoadingIndicator(
                  indicatorType: Indicator.ballScale,

                  /// Required, The loading type of the widget
                  colors: [Colors.blue],

                  /// Optional, The color collections
                  strokeWidth: 2,

                  /// Optional, The stroke of the line, only applicable to widget which contains line
                  // backgroundColor: Colors.black,

                  /// Optional, Background of the widget
                  pathBackgroundColor: Colors.black

                  /// Optional, the stroke backgroundColor
                  ),
            ),

            // CircularProgressIndicator(
            //   color: Colors.blue,
            // ),
          ],
        ), // Show a loading spinner while checking login state
      ),
    );
  }
}
