import 'package:flutter/material.dart';
import 'package:routemaster/screens/log_in_screen.dart';
import 'package:routemaster/screens/signup_screen.dart';

class SelectionScreen extends StatefulWidget {
  const SelectionScreen({super.key});

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Image(image: AssetImage('assets/logo.png'),),
                const Divider(
                  height: 5,
                  thickness: 1,
                  indent: 15,
                  endIndent: 15,
                  color: Colors.black,
                ),
              const Text("Already have an account?"),
              const SizedBox(
                height: 8,
              ),
              ElevatedButton(
                onPressed: () {
                  // Use addPostFrameCallback to avoid calling Navigator during the build process
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    );
                  });
                },
                child: const Text('Login'),
              ),
              const SizedBox(height: 15),
              const Text("Don't have an account?"),
              const SizedBox(
                height: 8,
              ),
              
              ElevatedButton(
                onPressed: () {
                  // Use addPostFrameCallback to avoid calling Navigator during the build process
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const SignUpScreen()),
                    );
                  });
                },
                child: const Text('Sign Up'),  // Corrected the label
              ),
              const Divider(
                  height: 5,
                  thickness: 1,
                  indent: 15,
                  endIndent: 15,
                  color: Colors.black,
                ),
                TextButton(onPressed: (){}, child: const Text('Terms and Condition'),),
                TextButton(onPressed: (){}, child: const Text('About Us'),),
                TextButton(onPressed: (){}, child: const Text('Contact Us'),),
            ],
          ),
        ),
      ),
    );
  }
}
