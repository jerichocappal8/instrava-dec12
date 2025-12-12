// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  String _email = '';
  String _password = '';
  bool _obscure = true;
  bool _loading = false;

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _loading = true);

    // Simulate a short login delay, then navigate to HomeScreen.
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      setState(() => _loading = false);

      // Replace login route with home.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  Widget _socialButton(IconData icon, Color bg, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: CircleAvatar(
        radius: 22,
        backgroundColor: Colors.white,
        child: Icon(icon, color: bg),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const background = Colors.white;
    const accent = Color(0xFFFAEFB2); // pale yellow used for button

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                const Text(
                  'Welcome\nBack!',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 22),

                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Email
                      TextFormField(
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          prefixIcon: const Icon(Icons.person_outline),
                          hintText: 'Username or Email',
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 18, horizontal: 12),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300)),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter email'
                            : null,
                        onSaved: (v) => _email = v!.trim(),
                      ),
                      const SizedBox(height: 12),

                      // Password
                      TextFormField(
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          prefixIcon: const Icon(Icons.lock_outline),
                          hintText: 'Password',
                          suffixIcon: IconButton(
                            icon: Icon(_obscure
                                ? Icons.visibility_off
                                : Icons.visibility),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 18, horizontal: 12),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide:
                                  BorderSide(color: Colors.grey.shade300)),
                        ),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Please enter password'
                            : null,
                        onSaved: (v) => _password = v ?? '',
                      ),

                      // forgot password link
                      Container(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const ForgotPasswordScreen())),
                          child: const Text('Forgot Password?',
                              style: TextStyle(color: Colors.pink)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Login Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Login',
                            style:
                                TextStyle(color: Colors.black87, fontSize: 16)),
                  ),
                ),

                const SizedBox(height: 18),

                const Center(
                    child: Text('- OR Continue with -',
                        style: TextStyle(color: Colors.black54))),

                const SizedBox(height: 14),

                // social icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialButton(
                        Icons.g_mobiledata,
                        Colors.red,
                        () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Google (simulated)')))),
                    const SizedBox(width: 14),
                    _socialButton(
                        Icons.apple,
                        Colors.black,
                        () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Apple (simulated)')))),
                    const SizedBox(width: 14),
                    _socialButton(
                        Icons.facebook,
                        Colors.blue,
                        () => ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Facebook (simulated)')))),
                  ],
                ),

                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Create An Account ',
                        style: TextStyle(color: Colors.black54)),
                    TextButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                                content: Text('Sign up tapped (simulated)'))),
                        child: const Text('Sign Up',
                            style: TextStyle(color: Colors.pink))),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
