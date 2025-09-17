import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/screens/home_screen.dart';
import 'package:routemaster/screens/selection_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Method to send password reset email
  Future<void> _resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send password reset email: $e')),
        );
      }
    }
  }

  // Dialog for entering email to reset password
  Future<void> _showForgotPasswordDialog() async {
    final TextEditingController emailController = TextEditingController();
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Forgot Password'),
          content: TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              hintText: 'Enter your email',
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                String email = emailController.text.trim();
                if (email.isNotEmpty) {
                  _resetPassword(email);
                  Navigator.of(context).pop();
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter your email')),
                    );
                  }
                }
              },
              child: const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            children: [
              const Image(
                height: 280,
                image: AssetImage('assets/logo.png'),
              ),
              const Divider(
                height: 5,
                thickness: 1,
                indent: 15,
                endIndent: 15,
                color: Colors.black,
              ),
              const SizedBox(
                height: 8,
              ),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 15, right: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Enter Your:'),
                          const SizedBox(
                            height: 8,
                          ),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              label: const Text("Email"),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your email";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              label: const Text("Password"),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your password";
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _isLoading
                        ? 
                        // const CircularProgressIndicator()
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
                      )
                        : ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                setState(() {
                                  _isLoading = true;
                                });

                                String email = _emailController.text.trim();
                                String password =
                                    _passwordController.text.trim();

                                try {
                                  // Log the user in
                                  UserCredential userCredential =
                                      await _auth.signInWithEmailAndPassword(
                                          email: email, password: password);

                                  if (userCredential.user != null && mounted) {
                                    // Navigate to the home screen if login is successful
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const HomeScreenNavBar()),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text('Login failed: $e')),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                  }
                                }
                              }
                            },
                            child: const Text('Login'),
                          ),
                    const SizedBox(height: 10),
                    // Forgot password link
                    TextButton(
                      onPressed: _showForgotPasswordDialog,
                      child: const Text('Forgot Password?'),
                    ),
                    const Divider(
                      height: 5,
                      thickness: 1,
                      indent: 15,
                      endIndent: 15,
                      color: Colors.black,
                    ),

                    const SizedBox(
                      height: 15,
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const SelectionScreen()),
                        );
                      },
                      child: const Text('Back'),
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                    const Divider(
                      height: 5,
                      thickness: 1,
                      indent: 15,
                      endIndent: 15,
                      color: Colors.black,
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Terms and Condition'),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('About Us'),
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Contact Us'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
