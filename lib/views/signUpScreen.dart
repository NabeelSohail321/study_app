import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/auth_controller.dart';
import 'package:study_app/widgets/auth/auth_header.dart';
import 'package:study_app/widgets/auth/auth_text_field.dart';
import 'package:study_app/widgets/auth/auth_footer.dart';

import '../widgets/auth/custom_button.dart';
import 'SplashScreen.dart';

class SignUpView extends StatelessWidget {
  final TextEditingController _nameController = TextEditingController();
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
                            'Create Account',
                            style: TextStyle(
                              fontSize: size.width * 0.06,
                              fontWeight: FontWeight.bold,
                              color: theme.primaryColor,
                            ),
                          ),
                          SizedBox(height: size.height * 0.01),
                          Text(
                            'Start your educational journey with us',
                            style: TextStyle(
                              fontSize: size.width * 0.035,
                              color: isDarkMode ? Colors.grey[400] : Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: size.height * 0.05),
                          AuthTextField(
                            controller: _nameController,
                            label: 'Full Name',
                            icon: Icons.person,
                            isDarkMode: isDarkMode,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your name';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: size.height * 0.025),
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
                          ),
                          SizedBox(height: size.height * 0.04),
                          CustomButton(
                            text: 'SIGN UP',
                            isLoading: authController.isLoading,
                            isDarkMode: isDarkMode,
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                FocusScope.of(context).unfocus();
                                final success = await authController.signUp(
                                  name: _nameController.text.trim(),
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text.trim(),
                                );
                                if (success) {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(builder: (context) => SplashScreen()),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          SizedBox(height: size.height * 0.05),
                          _buildOrDivider(size, context),
                          SizedBox(height: size.height * 0.03),
                          AuthFooter(
                            text: "Already have an account? ",
                            buttonText: 'Login',
                            isDarkMode: isDarkMode,
                            onPressed: () {
                              Navigator.pop(context);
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

  Widget _buildOrDivider(Size size, BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor;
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