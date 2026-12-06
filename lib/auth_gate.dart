import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'admin_pages.dart';
import 'login_page.dart';
import 'student_pages.dart';
import 'teacher_pages.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = authSnap.data;

        if (user == null) {
          return const LoginPage();
        }
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snap) {
            if (snap.hasError) {
              return const _Message(
                child: Text(
                  'Could not load your profile. Check your internet.',
                ),
                showSignOut: true,
              );
            }
            if (!snap.hasData) {
              return const _Message(
                child: Text('Loading your profile...'),
                showSignOut: false,
              );
            }
            final profile = snap.data!.data();

            if (profile == null) {
              return const _Message(
                child: Text('Your account has no role yet. Ask the admin.'),
                showSignOut: true,
              );
            }
            switch (profile['role']) {
              case 'admin':
                return const AdminHome(profile: profile);
              case 'teacher':
                return const TeacherHome(uid: user.uid, profile: profile);
              case 'student':
                return const StudentHome(uid: user.uid, profile: profile);
              default:
                return const _Message(
                  child: Text('Unknown role.Ask the admin.'),
                  showSignOut: true,
                );
            }
          },
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  final Widget child;
  final bool showSignOut;

  const _Message({required this.child, this.showSignOut = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            child,
            if (showSignOut) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => FirebaseAuth.instance.signOut(),
                child: const Text('Sign out'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
