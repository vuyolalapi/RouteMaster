import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/screens/log_in_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({Key? key}) : super(key: key);

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isResending = false;

  // Check if email is verified
  Future<void> _checkEmailVerified() async {
    User? user = _auth.currentUser;
    await user?.reload();
    if (user?.emailVerified ?? false) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email is not verified yet.')),
        );
      }
    }
  }

  // Resend the email verification link
  Future<void> _resendEmailVerification() async {
    setState(() {
      _isResending = true;
    });

    try {
      User? user = _auth.currentUser;
      await user?.sendEmailVerification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification email sent!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send verification email: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Please verify your email.'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkEmailVerified,
              child: const Text('Email Verifyied'),
            ),
            const SizedBox(height: 20),
            _isResending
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
                    onPressed: _resendEmailVerification,
                    child: const Text('Resend verification email'),
                  ),
          ],
        ),
      ),
    );
  }
}
