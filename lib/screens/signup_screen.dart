import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/screens/email_verification_screen.dart';
import 'package:routemaster/screens/selection_screen.dart';
import 'package:routemaster/services/authentication.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _contactNrController = TextEditingController();

  bool _isLoading = false; // Loading indicator
  final AuthService _authService = AuthService(); // Auth service instance

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _contactNrController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Image(height: 280,
                image: AssetImage('assets/logo.png'),
              ),
              const Divider(
                height: 5,
                thickness: 1,
                indent: 15,
                endIndent: 15,
                color: Colors.black,
              ),const SizedBox(height: 1,),
              Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.only(left: 15,right: 15,),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10,),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Enter Your:'),
                          TextFormField(
                            controller: _usernameController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30.0),
                              ),
                              label: const Text("Username"),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your username";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration:  InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30.0),),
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
                            obscureText: true, // Hide password input
                            decoration:  InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30.0),),
                              label: const Text("Password"),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your password";
                              } else if (value.length < 6) {
                                return "Password must be at least 6 characters long";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _contactNrController,
                            keyboardType: TextInputType.phone,
                            decoration:  InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30.0),),
                              label: const Text("Contact Number"),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please enter your contact number";
                              }
                              return null;
                            },
                          ),
                        ],
                      ),const SizedBox(height: 13,),
                      
                      const Divider(
                        height: 5,
                        thickness: 1,
                        indent: 15,
                        endIndent: 15,
                        color: Colors.black,
                      ),const SizedBox(height: 15,),
                      _isLoading
                          ?
                          //  const CircularProgressIndicator()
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
                           // Show loading indicator
                          : ElevatedButton(
                              onPressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  _formKey.currentState!.save();

                                  setState(() {
                                    _isLoading = true; // Show loading indicator
                                  });

                                  String username =
                                      _usernameController.text.trim();
                                  String email = _emailController.text.trim();
                                  String password =
                                      _passwordController.text.trim();
                                  String contactNr =
                                      _contactNrController.text.trim();

                                  try {
                                    User? user =
                                        await _authService.registerUser(email,
                                            password, username, contactNr);

                                    if (user != null) {
                                      // Send email verification
                                      await user.sendEmailVerification();

                                      // Check if mounted before accessing context
                                      if (mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Registration successful! Please check your email to verify your account.')),
                                        );

                                        // Navigate to Email Verification screen
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const EmailVerificationScreen()),
                                        );
                                      }
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Registration failed: $e')),
                                      );
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() {
                                        _isLoading =
                                            false; // Hide loading indicator
                                      });
                                    }
                                  }
                                }
                              },
                              child: const Text('Register'),
                            ),
                            const SizedBox(height: 15,),
                      const Divider(
                        height: 5,
                        thickness: 1,
                        indent: 15,
                        endIndent: 15,
                        color: Colors.black,
                      ),
                      const SizedBox(height: 15,),
                      ElevatedButton(
                        
                          onPressed: () {
                            Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  const SelectionScreen()),
                                        );
                          },
                          child: const Text('Back'),),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
