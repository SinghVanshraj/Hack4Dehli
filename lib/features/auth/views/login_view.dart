import 'package:flutter/material.dart';
import 'package:hack4delhi/core/services/data_base_service.dart';
import 'package:hack4delhi/features/auth/viewmodels/auth_view_model.dart';
import 'package:hack4delhi/features/auth/views/signup_view.dart';
import 'package:hack4delhi/features/auth/views/user_detail_form_view.dart';
import 'package:hack4delhi/rootscreen.dart';
import 'package:provider/provider.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isCheckingUserDetails = false;
  bool _hasChecked = false;

  Future<void> _checkUserDetails(String userId) async {
    if (_hasChecked) return; // Prevent multiple checks
    _hasChecked = true;

    if (!mounted) return;
    
    setState(() => _isCheckingUserDetails = true);

    final dbService = DatabaseService();
    final userDetail = await dbService.getUserDetail(userId);

    if (!mounted) return;
    
    setState(() => _isCheckingUserDetails = false);

    if (userDetail == null) {
      // User details don't exist, navigate to form
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const UserDetailFormView()),
        );
      }
    } else {
      // User details exist, navigate to home
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const Rootscreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVM = context.watch<AuthViewModel>();

    // Check if user is logged in and check their details
    if (authVM.user != null && !_isCheckingUserDetails && !_hasChecked) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _checkUserDetails(authVM.user!.uid);
        }
      });
    }

    if (_isCheckingUserDetails) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Checking user details...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            if (authVM.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  authVM.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (authVM.isLoading)
              const CircularProgressIndicator()
            else
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        authVM.signIn(
                          emailController.text.trim(),
                          passwordController.text,
                        );
                      },
                      child: const Text("Login"),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpView()),
                      );
                    },
                    child: const Text("Don't have an account? Sign Up"),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}