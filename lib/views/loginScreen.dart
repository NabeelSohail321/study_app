import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/auth_controller.dart';
import 'package:study_app/views/signUpScreen.dart';
import 'package:study_app/widgets/auth/auth_header.dart';
import 'package:study_app/widgets/auth/auth_text_field.dart';
import 'package:study_app/widgets/auth/auth_footer.dart';

import '../widgets/auth/custom_button.dart';

class LoginView extends StatelessWidget {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final authController = Provider.of<AuthController>(context);
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final textScale = mediaQuery.textScaleFactor.clamp(0.8, 1.2);

    // Theme-specific colors
    final primaryColor = theme.primaryColor;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final dividerColor = isDarkMode ? Colors.grey[700] : Colors.grey[300];
    final cardColor = theme.cardColor;

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: size.width,
          height: size.height,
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
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.08,
              vertical: size.height * 0.02,
            ),
            child: MediaQuery(
              data: mediaQuery.copyWith(textScaleFactor: textScale),
              child: Form(
                key: _formKey,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: size.height - mediaQuery.padding.vertical,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          SizedBox(height: size.height * 0.05),
                          AuthHeader(
                            icon: Icons.school,
                            title: 'Usama Patente',
                            subtitle: 'Education',
                            isDarkMode: isDarkMode,
                          ),
                          SizedBox(height: size.height * 0.04),
                          Text(
                            'Welcome Back!',
                            style: TextStyle(
                              fontSize: size.width * 0.06,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                          SizedBox(height: size.height * 0.01),
                          Text(
                            'Please login to continue your learning journey',
                            style: TextStyle(
                              fontSize: size.width * 0.035,
                              color: isDarkMode ? Colors.grey[400] : Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: size.height * 0.05),
                          AuthTextField(
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.email,
                            isDarkMode: isDarkMode,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!value.contains('@')) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if (authController.errorMessage != null) {
                                authController.setError(null);
                              }
                            },
                          ),
                          SizedBox(height: size.height * 0.025),
                          AuthTextField(
                            controller: _passwordController,
                            label: 'Password',
                            icon: Icons.lock,
                            obscureText: true,
                            isDarkMode: isDarkMode,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              if (authController.errorMessage != null) {
                                authController.setError(null);
                              }
                            },
                          ),
                          SizedBox(height: size.height * 0.01),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                // Add forgot password functionality
                              },
                              child: Text(
                                'Forgot Password?',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontSize: size.width * 0.035,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: size.height * 0.04),
                          CustomButton(
                            text: 'LOGIN',
                            isLoading: authController.isLoading,
                            isDarkMode: isDarkMode,
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                FocusScope.of(context).unfocus();
                                final role = await authController.login(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text.trim(),
                                  context: context
                                );
                                if (role != null) {
                                  authController.navigateToRolePage(context, role as int);
                                }
                              }
                            },
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          SizedBox(height: size.height * 0.05),
                          _buildOrDivider(size, dividerColor: dividerColor as Color),
                          SizedBox(height: size.height * 0.03),
                          AuthFooter(
                            text: "Don't have an account? ",
                            buttonText: 'Sign Up',
                            isDarkMode: isDarkMode,
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) {
                                return SignUpView();
                              },));
                              // Navigate to sign up screen
                            },
                          ),
                          SizedBox(height: size.height * 0.02),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrDivider(Size size, {required Color dividerColor}) {
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: dividerColor,
            thickness: 0.5,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
          child: Text(
            'OR',
            style: TextStyle(
              color: dividerColor,
              fontSize: size.width * 0.04,
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: dividerColor,
            thickness: 0.5,
          ),
        ),
      ],
    );
  }
}