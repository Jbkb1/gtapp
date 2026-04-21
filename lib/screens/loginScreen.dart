import 'package:flutter/material.dart';
import 'package:social_app/firebaseService.dart';
import 'createAccount.dart';
import 'HomePage.dart';
import 'FeedPage.dart';
import 'ForgotPassword.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final remembered = prefs.getBool('rememberMe') ?? false;
    final email = prefs.getString('rememberedEmail') ?? '';
    setState(() {
      _rememberMe = remembered;
      if (remembered) _emailController.text = email;
    });
  }

  Future<void> _setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _rememberMe = value);
    await prefs.setBool('rememberMe', value);
    if (value) {
      await prefs.setString('rememberedEmail', _emailController.text.trim());
    } else {
      await prefs.remove('rememberedEmail');
    }
  }

  void _loginUser() async {
    setState(() => _isLoading = true);
    final user = await _firebaseService.signInUser(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );
    setState(() => _isLoading = false);
    if (user != null) {
      if (_rememberMe) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('rememberedEmail', _emailController.text.trim());
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => FeedPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed. Check your credentials.")),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return;
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await FirebaseAuth.instance.signInWithCredential(credential);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => FeedPage()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Google sign-in failed')));
    }
  }

  Future<void> _signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: credential.identityToken,
        accessToken: credential.authorizationCode,
      );
      await FirebaseAuth.instance.signInWithCredential(oauthCredential);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => FeedPage()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Apple sign-in failed')));
    }
  }

  // LinkedIn sign-in requires a package and setup; see flutter_linkedin_login docs.
  Future<void> _signInWithLinkedIn() async {
    // TODO: Implement LinkedIn login using a package like flutter_linkedin_login
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('LinkedIn login not yet implemented')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  isDark
                    ? 'assets/LogoNB(W).png'   // <-- use this for dark theme
                    : 'assets/LogoNB(B).png',  // <-- use this for light theme
                  width: 150,
                  height: 150,
                ),
                SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: TextField(
                    controller: _emailController,
                    cursorColor: colorScheme.onSurface,
                    style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
                    decoration: InputDecoration(
                      hintText: 'Email, Username, or Phone Number',
                      hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest ?? Colors.lightBlue[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: TextField(
                    controller: _passwordController,
                    obscureText: true,
                    cursorColor: colorScheme.onSurface,
                    style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest ?? Colors.lightBlue[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (value) => _setRememberMe(value ?? false),
                            activeColor: Colors.blue,
                          ),
                          Text('Remember Me', style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface)),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ForgotPasswordScreen()),
                          );
                        },
                        child: Text(
                          'Forgot Password?',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                _isLoading
                    ? CircularProgressIndicator(color: Colors.blue)
                    : ElevatedButton(
                        onPressed: _loginUser,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(
                          'Login',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                SizedBox(height: 30),
                Text(
                  'OR',
                  style: theme.textTheme.bodyLarge?.copyWith(fontSize: 16, color: colorScheme.onSurface.withOpacity(0.6)),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: _signInWithGoogle,
                      icon: FaIcon(FontAwesomeIcons.google),
                      iconSize: 30,
                      color: colorScheme.onSurface,
                    ),
                    SizedBox(width: 20),
                    IconButton(
                      onPressed: _signInWithApple,
                      icon: FaIcon(FontAwesomeIcons.apple),
                      iconSize: 30,
                      color: colorScheme.onSurface,
                    ),
                    SizedBox(width: 20),
                    IconButton(
                      onPressed: _signInWithLinkedIn,
                      icon: FaIcon(FontAwesomeIcons.linkedin),
                      iconSize: 30,
                      color: colorScheme.onSurface,
                    ),
                  ],
                ),
                SizedBox(height: 30),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CreateAccountScreen()),
                    );
                  },
                  child: Text(
                    "Don't have an account? Create one",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
