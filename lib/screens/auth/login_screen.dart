import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cargo_flow/services/auth_service.dart';

// Placeholder screens - replace with actual implementations if available
class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Customer Home')),
        body: const Center(child: Text('Welcome, Customer!')),
      );
}

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Driver Home')),
        body: const Center(child: Text('Welcome, Driver!')),
      );
}

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Employee Dashboard')),
        body: const Center(child: Text('Welcome, Employee!')),
      );
}

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Admin Dashboard')),
        body: const Center(child: Text('Welcome, Admin!')),
      );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  final AuthService _authService = AuthService();

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final User? user = await _authService.signInWithGoogle();
      if (user == null) {
        // Sign-in cancelled or failed
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sign-in cancelled.')),
          );
        }
        return;
      }

      // Get user role
      final String role = await _authService.getUserRole(user.uid);

      // Navigate to appropriate screen
      Widget homeScreen;
      switch (role) {
        case 'customer':
          homeScreen = const CustomerHomeScreen();
          break;
        case 'driver':
          homeScreen = const DriverHomeScreen();
          break;
        case 'employee':
          homeScreen = const EmployeeDashboardScreen();
          break;
        case 'admin':
          homeScreen = const AdminDashboardScreen();
          break;
        default:
          homeScreen = const CustomerHomeScreen();
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => homeScreen),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton.icon(
                icon: const Icon(Icons.login),
                label: const Text('Sign in with Google'),
                onPressed: _signInWithGoogle,
              ),
      ),
    );
  }
}
