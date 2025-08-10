import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/responsive.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.login(
      _userIdController.text.trim(),
      _passwordController.text.trim(),
    );

    if (mounted) {
      if (success) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid credentials. Please try again.'),
            backgroundColor: Color(0xFFDC3545), // Professional Red
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Clean Off-White background
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: ResponsiveHelper.getKeyboardAwarePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: ResponsiveHelper.getHeight(context, 8)),

              // App Logo/Icon
              Center(
                child: Container(
                  height: ResponsiveHelper.getIconSize(context, 130),
                  width: ResponsiveHelper.getIconSize(context, 130),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF1A1A2E), // Deep Navy
                        Color(0xFF2E5266), // Slate Blue
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1A1A2E).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.location_city,
                    size: ResponsiveHelper.getIconSize(context, 65),
                    color: Colors.white,
                  ),
                ),
              ),

              SizedBox(height: ResponsiveHelper.getHeight(context, 4)),

              // App Title
              Text(
                'Sachet',
                textAlign: TextAlign.center,
                style: ResponsiveTextStyles.getHeadline(context).copyWith(
                  fontSize: ResponsiveHelper.getFontSize(context, 36),
                  letterSpacing: -0.8,
                ),
              ),

              SizedBox(height: ResponsiveHelper.getHeight(context, 1)),

              Text(
                'Government Complaint Portal',
                textAlign: TextAlign.center,
                style: ResponsiveTextStyles.getBody(context).copyWith(
                  fontSize: ResponsiveHelper.getFontSize(context, 18),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFD4AF37), // Elegant Gold
                  letterSpacing: 0.2,
                ),
              ),

              SizedBox(height: ResponsiveHelper.getHeight(context, 6)),

              // Login Form
              Card(
                elevation: 8,
                color: const Color(0xFFFFFFFF), // Pure White card
                shadowColor: const Color(0x1A000000),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.getCardBorderRadius(context),
                  ),
                ),
                child: Padding(
                  padding: ResponsiveHelper.getResponsivePadding(context),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Login to Your Account',
                          textAlign: TextAlign.center,
                          style: ResponsiveTextStyles.getTitle(context)
                              .copyWith(
                                fontSize: ResponsiveHelper.getFontSize(
                                  context,
                                  20,
                                ),
                              ),
                        ),

                        SizedBox(
                          height: ResponsiveHelper.getHeight(context, 3),
                        ),

                        // User ID Field
                        TextFormField(
                          controller: _userIdController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'User ID',
                            hintText: 'Enter your user ID',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5E5EA),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF1A1A2E),
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFFFFFFF),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your user ID';
                            }
                            return null;
                          },
                        ),

                        SizedBox(
                          height: ResponsiveHelper.getHeight(context, 2),
                        ),

                        // Password Field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _login(),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: 'Enter your password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5E5EA),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF1A1A2E),
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFFFFFFF),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                        ),

                        SizedBox(
                          height: ResponsiveHelper.getHeight(context, 3),
                        ),

                        // Login Button
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, child) {
                            return SizedBox(
                              height: ResponsiveHelper.getButtonHeight(context),
                              child: ElevatedButton(
                                onPressed: authProvider.isLoading
                                    ? null
                                    : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(
                                    0xFF1A1A2E,
                                  ), // Deep Navy
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 4,
                                  shadowColor: const Color(
                                    0xFF1A1A2E,
                                  ).withOpacity(0.3),
                                ),
                                child: authProvider.isLoading
                                    ? const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Colors.white,
                                                  ),
                                            ),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'Signing in...',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Text(
                                        'Login',
                                        style: ResponsiveTextStyles.getButton(
                                          context,
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: ResponsiveHelper.getHeight(context, 3)),

              // Demo credentials info
              Card(
                color: const Color(0xFFFFF9E6), // Light gold background
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    ResponsiveHelper.getCardBorderRadius(context),
                  ),
                ),
                child: Padding(
                  padding: ResponsiveHelper.getResponsivePadding(context),
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: const Color(0xFFD4AF37), // Elegant Gold
                        size: ResponsiveHelper.getIconSize(context, 24),
                      ),
                      SizedBox(height: ResponsiveHelper.getHeight(context, 1)),
                      Text(
                        'Demo Mode',
                        style: ResponsiveTextStyles.getBody(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD4AF37),
                        ),
                      ),
                      SizedBox(
                        height: ResponsiveHelper.getHeight(context, 0.5),
                      ),
                      Text(
                        'Enter any User ID and Password to login',
                        style: ResponsiveTextStyles.getCaption(
                          context,
                        ).copyWith(color: const Color(0xFFD4AF37)),
                        textAlign: TextAlign.center,
                      ),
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
