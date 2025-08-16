import 'package:flutter/material.dart';

class SocialLoginButtons extends StatelessWidget {
  const SocialLoginButtons({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Divider(
                color: Colors.black54,
                thickness: 0.5,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                'OR',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            Expanded(
              child: Divider(
                color: Colors.black54,
                thickness: 0.5,
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Image.asset('assets/images/google.png', width: 40),
              onPressed: () {
                // Add Google login functionality
              },
            ),
            SizedBox(width: 20),
            IconButton(
              icon: Image.asset('assets/images/facebook.png', width: 40),
              onPressed: () {
                // Add Facebook login functionality
              },
            ),
          ],
        ),
      ],
    );
  }
}