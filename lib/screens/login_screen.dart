import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import 'admin_dashboard.dart';
import 'child_dashboard.dart';
import 'bonus_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<AppUser> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.signInAnonymously(); // Ensure anonymous auth is ready
    await _firestoreService.initializeDatabase(); // Seed if necessary
    
    final users = await _firestoreService.getUsers();
    
    // Try auto login
    final currentUser = await authService.tryAutoLogin();
    if (currentUser != null && mounted) {
      _navigateToDashboard(currentUser);
      return;
    }

    setState(() {
      _users = users;
      _isLoading = false;
    });
  }

  void _navigateToDashboard(AppUser user) {
    Widget dashboard;
    if (user.isAdmin) {
      dashboard = const AdminDashboard();
    } else if (user.isBonusOnly) {
      dashboard = const BonusDashboard();
    } else {
      dashboard = const ChildDashboard();
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => dashboard),
    );
  }

  void _showPinDialog(AppUser user) {
    String enteredPin = '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.black,
          title: Text('PIN - ${user.name}', style: const TextStyle(color: AppTheme.electricBlue)),
          content: TextField(
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            style: const TextStyle(color: AppTheme.white, fontSize: 24, letterSpacing: 8),
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.electricBlue)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.electricBlue, width: 2)),
            ),
            onChanged: (val) {
              enteredPin = val;
              if (enteredPin.length == 4) {
                _verifyPin(user, enteredPin);
              }
            },
          ),
        );
      },
    );
  }

  Future<void> _verifyPin(AppUser user, String pin) async {
    Navigator.of(context).pop(); // Close dialog
    final authService = Provider.of<AuthService>(context, listen: false);
    final success = await authService.loginWithPin(user, pin);
    
    if (success && mounted) {
      _navigateToDashboard(user);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN Incorreto! Quebra de contrato!'),
          backgroundColor: AppTheme.redDanger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.electricBlue))
          : Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.35, // So it doesn't obfuscate the UI
                    child: Image.asset(
                      'assets/images/toji.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      'CONTRATO\nDO TOJI',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: AppTheme.electricBlue,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Selecione seu perfil',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 48),
                    Expanded(
                      child: Center(
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: WrapAlignment.center,
                          children: _users.map((user) {
                            return InkWell(
                              onTap: () => _showPinDialog(user),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2A2A2A).withOpacity(0.8),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFF3A3A3A)),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      user.isChild ? Icons.sports_martial_arts : Icons.shield,
                                      size: 40,
                                      color: user.isChild ? AppTheme.electricBlue : Colors.grey[400],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      user.name,
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                        color: AppTheme.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
    );
  }
}
