import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'firebase/auth.dart';
import 'firebase_options.dart';
import 'screens/auth_screen.dart';
import 'screens/fresher/fresher_home.dart';
import 'screens/moderator/moderator_home.dart';
import 'screens/senior/senior_home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!_supportsConfiguredFirebasePlatform()) {
    runApp(const PlatformUnsupportedApp());
    return;
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } on UnsupportedError {
    await Firebase.initializeApp();
  }

  runApp(const CollegeIntelApp());
}

bool _supportsConfiguredFirebasePlatform() {
  if (kIsWeb) {
    return true;
  }

  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
      return true;
    case TargetPlatform.fuchsia:
    case TargetPlatform.linux:
    case TargetPlatform.macOS:
    case TargetPlatform.windows:
      return false;
  }
}

class PlatformUnsupportedApp extends StatelessWidget {
  const PlatformUnsupportedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 520),
              child: Text(
                'This project is wired for Firebase-supported Flutter targets such as web, Android, and iOS. The Windows desktop target in this workspace does not have Firebase options configured yet.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CollegeIntelApp extends StatelessWidget {
  const CollegeIntelApp({super.key});

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFF0B1220);
    const accent = Color(0xFF7AE3C3);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'College Intelligence Platform',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: surface,
        fontFamily: "Nunito Sans",
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF101A30),
          primary: accent,
          secondary: Color(0xFF8BB7FF),
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF121D33),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0x223AD6B3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: accent, width: 1.5),
          ),
          labelStyle: const TextStyle(color: Color(0xFFBFD0F1)),
          hintStyle: const TextStyle(color: Color(0xFF6F82A8)),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _SplashView();
        }

        if (authSnapshot.hasError) {
          return _AuthMessageView(
            title: 'Authentication error',
            message: authSnapshot.error.toString(),
          );
        }

        final user = authSnapshot.data;
        if (user == null) {
          return const AuthScreen();
        }

        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>?>(
          future: loadUserProfile(uid: user.uid, email: user.email),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _SplashView(message: 'Loading your profile...');
            }

            if (profileSnapshot.hasError) {
              return _AuthMessageView(
                title: 'Profile lookup failed',
                message: profileSnapshot.error.toString(),
              );
            }

            final profile = profileSnapshot.data?.data();
            if (profile == null) {
              return _AuthMessageView(
                title: 'Profile missing',
                message:
                    'Your Firebase Auth account exists, but no Firestore user profile was found. If the profile was created under a different document id, sign out and sign in once more so the app can migrate it.',
                actionLabel: 'Sign out',
                onAction: () => signOutUser(),
              );
            }

            final effectiveRole = effectiveRoleFromProfile(profile);
            switch (effectiveRole) {
              case AppUserRole.fresher:
                return FresherHome(
                  userName:
                      profile['name'] as String? ??
                      user.displayName ??
                      'Fresher',
                  userEmail: profile['email'] as String? ?? user.email ?? '',
                );
              case AppUserRole.senior:
                return SeniorHome(
                  userName:
                      profile['name'] as String? ??
                      user.displayName ??
                      'Senior',
                  userEmail: profile['email'] as String? ?? user.email ?? '',
                );
              case AppUserRole.moderator:
                return ModeratorHome(
                  userName:
                      profile['name'] as String? ??
                      user.displayName ??
                      'Moderator',
                  userEmail: profile['email'] as String? ?? user.email ?? '',
                );
            }
          },
        );
      },
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView({this.message = 'Preparing your dashboard...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF09111D), Color(0xFF121F37), Color(0xFF0B1220)],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 54,
                height: 54,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: 20),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthMessageView extends StatelessWidget {
  const _AuthMessageView({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF09111D), Color(0xFF121F37), Color(0xFF0B1220)],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              color: const Color(0xFF101A30),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      style: const TextStyle(
                        height: 1.4,
                        color: Color(0xFFB7C6E4),
                      ),
                    ),
                    if (actionLabel != null && onAction != null) ...[
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: () async => onAction!(),
                        child: Text(actionLabel!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
