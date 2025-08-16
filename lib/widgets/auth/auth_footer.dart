import 'package:flutter/material.dart';

class AuthFooter extends StatelessWidget {
  final String text;
  final String buttonText;
  final VoidCallback onPressed;
  final bool isDarkMode;

  const AuthFooter({
    required this.text,
    required this.buttonText,
    required this.onPressed,
    this.isDarkMode = false,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          text,
          style: TextStyle(
            color: isDarkMode ? Colors.grey[400] : Colors.black54,
          ),
        ),
        TextButton(
          onPressed: onPressed,
          child: Text(
            buttonText,
            style: TextStyle(
                color: isDarkMode ? Colors.tealAccent[400] : Color(0xFF006064),
                fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}