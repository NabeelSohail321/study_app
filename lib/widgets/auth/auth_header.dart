import 'package:flutter/material.dart';

// auth_header.dart
class AuthHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDarkMode;

  const AuthHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isDarkMode = false,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Column(
      children: [
        Container(
          width: size.width * 0.25,
          height: size.width * 0.25,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDarkMode ? Colors.grey[800] : Colors.white,
            boxShadow: [
              BoxShadow(
                color: isDarkMode ? Colors.black : Colors.black12,
                blurRadius: 8,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              icon,
              size: size.width * 0.12,
              color: isDarkMode ? Color(0xFF80DEEA) : Color(0xFF006064),
            ),
          ),
        ),
        SizedBox(height: 10),
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: '$title\n',
                style: TextStyle(
                  fontSize: size.width * 0.07,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Color(0xFF006064),
                ),
              ),
              TextSpan(
                text: subtitle,
                style: TextStyle(
                  fontSize: size.width * 0.065,
                  color: isDarkMode ? Colors.grey[300] : Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}