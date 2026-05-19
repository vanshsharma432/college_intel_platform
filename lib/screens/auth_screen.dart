import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../firebase/auth.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _branchController = TextEditingController();

  bool _isLoginMode = true;
  bool _isSubmitting = false;
  bool _obscurePassword = true;
  AppUserRole _selectedRole = AppUserRole.fresher;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _branchController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (_isLoginMode) {
        await signInUser(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        await registerUserProfile(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          name: _nameController.text.trim(),
          branch: _branchController.text.trim(),
          selectedRole: _selectedRole,
        );
      }
    } on FirebaseAuthException catch (error) {
      setState(() {
        _errorMessage = _friendlyAuthMessage(error);
      });
    } catch (error) {
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _friendlyAuthMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Log in instead.';
      case 'invalid-email':
        return 'Enter a valid college email address.';
      case 'weak-password':
        return 'Use a stronger password with at least 6 characters.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'profile-auth-mismatch':
        return 'A user profile exists in Firestore, but Auth sign-in failed for this email. Recheck password, and confirm this account was created through Firebase Authentication in the same project.';
      default:
        return '${error.message ?? 'Something went wrong while signing in.'} (code: ${error.code})';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF08111D), Color(0xFF101E35), Color(0xFF0A1322)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 920;
                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _HeroPanel(isLoginMode: _isLoginMode),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 4,
                            child: _AuthCard(
                              formKey: _formKey,
                              isLoginMode: _isLoginMode,
                              isSubmitting: _isSubmitting,
                              obscurePassword: _obscurePassword,
                              selectedRole: _selectedRole,
                              nameController: _nameController,
                              emailController: _emailController,
                              passwordController: _passwordController,
                              branchController: _branchController,
                              errorMessage: _errorMessage,
                              onToggleMode: () {
                                setState(() {
                                  _isLoginMode = !_isLoginMode;
                                  _errorMessage = null;
                                });
                              },
                              onTogglePassword: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              onRoleChanged: (value) {
                                setState(() {
                                  _selectedRole = value;
                                });
                              },
                              onSubmit: _submit,
                            ),
                          ),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _HeroPanel(isLoginMode: _isLoginMode),
                        const SizedBox(height: 24),
                        _AuthCard(
                          formKey: _formKey,
                          isLoginMode: _isLoginMode,
                          isSubmitting: _isSubmitting,
                          obscurePassword: _obscurePassword,
                          selectedRole: _selectedRole,
                          nameController: _nameController,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          branchController: _branchController,
                          errorMessage: _errorMessage,
                          onToggleMode: () {
                            setState(() {
                              _isLoginMode = !_isLoginMode;
                              _errorMessage = null;
                            });
                          },
                          onTogglePassword: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          onRoleChanged: (value) {
                            setState(() {
                              _selectedRole = value;
                            });
                          },
                          onSubmit: _submit,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.isLoginMode});

  final bool isLoginMode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF15243E), Color(0xFF0F1A2F), Color(0xFF08111D)],
        ),
        border: Border.all(color: const Color(0x2242E0BF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0x2211D0A5),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'College Intelligence Platform',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Verified college intelligence, routed by role.',
            style: TextStyle(
              fontSize: 42,
              height: 1.05,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isLoginMode
                ? 'Sign in to receive targeted opportunities, verified by seniors and moderated before they reach your feed.'
                : 'Create your profile once. The app stores your role in Firestore and redirects you into the correct experience instantly.',
            style: const TextStyle(
              fontSize: 16,
              height: 1.55,
              color: Color(0xFFB8C8E4),
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [
              _HeroBadge(label: 'Fresher feed'),
              _HeroBadge(label: 'Senior uploads'),
              _HeroBadge(label: 'Moderator checks'),
              _HeroBadge(label: 'Firestore sync'),
            ],
          ),
          const SizedBox(height: 32),
          const _VerificationCard(
            title: 'Role verification flow',
            points: [
              'Registration writes a user profile to Firestore.',
              'Role defaults to fresher unless approved as moderator.',
              'Approved moderator requests automatically unlock the console.',
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x1411D0A5),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x2211D0A5)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  const _VerificationCard({required this.title, required this.points});

  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x1415D6C2),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x2215D6C2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          ...points.map(
            (point) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: Color(0xFF7AE3C3),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      point,
                      style: const TextStyle(
                        color: Color(0xFFB8C8E4),
                        height: 1.4,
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

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.formKey,
    required this.isLoginMode,
    required this.isSubmitting,
    required this.obscurePassword,
    required this.selectedRole,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.branchController,
    required this.errorMessage,
    required this.onToggleMode,
    required this.onTogglePassword,
    required this.onRoleChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final bool isLoginMode;
  final bool isSubmitting;
  final bool obscurePassword;
  final AppUserRole selectedRole;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController branchController;
  final String? errorMessage;
  final VoidCallback onToggleMode;
  final VoidCallback onTogglePassword;
  final ValueChanged<AppUserRole> onRoleChanged;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1A2F),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0x2236D6B6)),
      ),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ToggleButtons(
                    isSelected: [isLoginMode, !isLoginMode],
                    onPressed: (index) {
                      if ((index == 0 && !isLoginMode) ||
                          (index == 1 && isLoginMode)) {
                        onToggleMode();
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    constraints: const BoxConstraints(minHeight: 46),
                    fillColor: const Color(0xFF1A2B49),
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: Text('Log in'),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 18),
                        child: Text('Register'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              isLoginMode ? 'Welcome back' : 'Create your account',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              isLoginMode
                  ? 'Access your role-based dashboard using the Firestore profile that was created during registration.'
                  : 'Register once. Seniors and moderators are stored separately so Firestore can drive the redirect path.',
              style: const TextStyle(color: Color(0xFFB7C6E4), height: 1.45),
            ),
            const SizedBox(height: 20),
            if (!isLoginMode) ...[
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter your full name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: branchController,
                decoration: const InputDecoration(
                  labelText: 'Branch / department',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter your branch or department.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<AppUserRole>(
                value: selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Select role',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: AppUserRole.fresher,
                    child: Text('Fresher'),
                  ),
                  DropdownMenuItem(
                    value: AppUserRole.senior,
                    child: Text('Senior'),
                  ),
                  DropdownMenuItem(
                    value: AppUserRole.moderator,
                    child: Text('Moderator request'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    onRoleChanged(value);
                  }
                },
              ),
              const SizedBox(height: 10),
              const Text(
                'Moderator requests stay pending until another moderator approves them.',
                style: TextStyle(
                  color: Color(0xFF8DA1C8),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
            ],
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Official email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return 'Enter your email.';
                }
                if (!text.contains('@')) {
                  return 'Enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: onTogglePassword,
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if ((value ?? '').trim().length < 6) {
                  return 'Use at least 6 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            if (errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0x22FF7A90),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x44FF7A90)),
                ),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Color(0xFFFFC9D1), height: 1.4),
                ),
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.3),
                    )
                  : Text(
                      isLoginMode ? 'Log in to dashboard' : 'Create account',
                    ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: isSubmitting ? null : onToggleMode,
              child: Text(
                isLoginMode
                    ? 'Need an account? Register here.'
                    : 'Already registered? Switch to login.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
