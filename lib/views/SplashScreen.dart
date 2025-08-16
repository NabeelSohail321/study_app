import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import 'loginScreen.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to login after 3 seconds
    Future.delayed(Duration(seconds: 3), () {
      Provider.of<AuthController>(context, listen: false).checkUserAndNavigate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final primaryColor = theme.primaryColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          final width = constraints.maxWidth;

          return Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient: isDarkMode
                  ? LinearGradient(
                colors: [Color(0xFF121212), Color(0xFF263238)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
                  : LinearGradient(
                colors: [Color(0xFFE0F7FA), Color(0xFF80DEEA)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: width * 0.08),
            child: Stack(
              children: [
                // Centered Content
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      Container(
                        width: width * 0.3,
                        height: width * 0.3,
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
                            Icons.school,
                            size: width * 0.15,
                            color: isDarkMode ? Color(0xFF80DEEA) : Color(0xFF006064),
                          ),
                        ),
                      ),
                      SizedBox(height: height * 0.04),
                      // App Name
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Usama Patente\n',
                              style: TextStyle(
                                fontSize: width * 0.08,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode ? Colors.white : Color(0xFF006064),
                              ),
                            ),
                            TextSpan(
                              text: 'Education',
                              style: TextStyle(
                                fontSize: width * 0.075,
                                color: isDarkMode ? Colors.grey[300] : Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: height * 0.02),
                      // Tagline
                      Text(
                        'Your Companion Towards Education',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: width * 0.04,
                          color: isDarkMode ? Colors.grey[400] : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                // Footer at the bottom
                Positioned(
                  bottom: 20,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      '© 2025 Usama Patente Education',
                      style: TextStyle(
                        color: isDarkMode ? Colors.grey[500] : Color(0xFF006064),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}