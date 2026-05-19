import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

String _normalizedEmail(String email) => email.trim().toLowerCase();

enum AppUserRole { fresher, senior, moderator }

extension AppUserRoleX on AppUserRole {
  String get value => name;

  String get label {
    switch (this) {
      case AppUserRole.fresher:
        return 'Fresher';
      case AppUserRole.senior:
        return 'Senior';
      case AppUserRole.moderator:
        return 'Moderator';
    }
  }

  static AppUserRole fromString(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'senior':
        return AppUserRole.senior;
      case 'moderator':
        return AppUserRole.moderator;
      default:
        return AppUserRole.fresher;
    }
  }
}

AppUserRole effectiveRoleFromProfile(Map<String, dynamic> profile) {
  final requestedRole = AppUserRoleX.fromString(
    profile['requestedRole'] as String?,
  );
  final storedRole = AppUserRoleX.fromString(profile['role'] as String?);
  final approvalStatus =
      (profile['moderatorApprovalStatus'] as String? ?? 'approved')
          .toLowerCase();

  if (requestedRole == AppUserRole.moderator && approvalStatus != 'approved') {
    return AppUserRole.fresher;
  }

  return storedRole;
}

Future<void> registerUserProfile({
  required String email,
  required String password,
  required String name,
  required String branch,
  required AppUserRole selectedRole,
}) async {
  final normalizedEmail = _normalizedEmail(email);
  final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
    email: normalizedEmail,
    password: password,
  );

  final user = credential.user;
  if (user == null) {
    throw FirebaseAuthException(
      code: 'registration-failed',
      message: 'Unable to create the account. Please try again.',
    );
  }

  final roleToStore = selectedRole == AppUserRole.moderator
      ? AppUserRole.fresher
      : selectedRole;

  await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
    'uid': user.uid,
    'name': name,
    'email': normalizedEmail,
    'emailOriginal': email.trim(),
    'branch': branch,
    'role': roleToStore.value,
    'requestedRole': selectedRole.value,
    'moderatorApprovalStatus': selectedRole == AppUserRole.moderator
        ? 'pending'
        : 'approved',
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

Future<void> signInUser({required String email, required String password}) {
  final normalizedEmail = _normalizedEmail(email);

  return FirebaseAuth.instance
      .signInWithEmailAndPassword(email: normalizedEmail, password: password)
      .catchError((Object error) async {
        if (error is! FirebaseAuthException) {
          throw error;
        }

        if (error.code != 'invalid-credential' &&
            error.code != 'user-not-found') {
          throw error;
        }

        final profile = await FirebaseFirestore.instance
            .collection('users')
            .where('email', isEqualTo: normalizedEmail)
            .limit(1)
            .get();

        if (profile.docs.isNotEmpty) {
          throw FirebaseAuthException(
            code: 'profile-auth-mismatch',
            message:
                'A Firestore profile exists for this email, but Firebase Auth sign-in failed. This usually means the password is incorrect or the Auth account was not created in this Firebase project.',
          );
        }

        throw error;
      });
}

Future<AppUserRole> resolveCurrentRole(String uid) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .get();
  final profile = snapshot.data();

  if (profile == null) {
    return AppUserRole.fresher;
  }

  final role = effectiveRoleFromProfile(profile);

  if (profile['role'] != role.value) {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'role': role.value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  return role;
}

Future<DocumentSnapshot<Map<String, dynamic>>?> loadUserProfile({
  required String uid,
  String? email,
}) async {
  final usersCollection = FirebaseFirestore.instance.collection('users');

  final uidSnapshot = await usersCollection.doc(uid).get();
  if (uidSnapshot.exists) {
    return uidSnapshot;
  }

  final normalizedEmail = email == null ? null : _normalizedEmail(email);
  if (normalizedEmail == null || normalizedEmail.isEmpty) {
    return null;
  }

  final emailQuery = await usersCollection
      .where('email', isEqualTo: normalizedEmail)
      .limit(1)
      .get();

  if (emailQuery.docs.isEmpty) {
    final legacyQuery = await usersCollection
        .where('emailOriginal', isEqualTo: email!.trim())
        .limit(1)
        .get();

    if (legacyQuery.docs.isEmpty) {
      return null;
    }

    final legacyDoc = legacyQuery.docs.first;
    await usersCollection.doc(uid).set({
      ...legacyDoc.data(),
      'uid': uid,
      'email': normalizedEmail,
      'emailOriginal': legacyDoc.data()['emailOriginal'] ?? email!.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
      'migratedFromLegacyDocId': legacyDoc.id,
    }, SetOptions(merge: true));

    return await usersCollection.doc(uid).get();
  }

  final matchedDoc = emailQuery.docs.first;
  await usersCollection.doc(uid).set({
    ...matchedDoc.data(),
    'uid': uid,
    'email': normalizedEmail,
    'emailOriginal': matchedDoc.data()['emailOriginal'] ?? email!.trim(),
    'updatedAt': FieldValue.serverTimestamp(),
    'migratedFromLegacyDocId': matchedDoc.id,
  }, SetOptions(merge: true));

  return await usersCollection.doc(uid).get();
}

Stream<QuerySnapshot<Map<String, dynamic>>> watchModeratorRequests() {
  return FirebaseFirestore.instance
      .collection('users')
      .where('requestedRole', isEqualTo: AppUserRole.moderator.value)
      .where('moderatorApprovalStatus', isEqualTo: 'pending')
      .snapshots();
}

Future<void> approveModeratorRequest({
  required String userId,
  required String verifiedBy,
}) async {
  await FirebaseFirestore.instance.collection('users').doc(userId).update({
    'role': AppUserRole.moderator.value,
    'requestedRole': AppUserRole.moderator.value,
    'moderatorApprovalStatus': 'approved',
    'verifiedBy': verifiedBy,
    'verifiedAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

Future<void> signOutUser() => FirebaseAuth.instance.signOut();

Future<void> uploadOpportunity({
  required String title,
  required String content,
  required String category,
  required DateTime deadline,
}) async {
  final currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser == null) {
    throw FirebaseAuthException(
      code: 'not-authenticated',
      message: 'You must be signed in to upload opportunities.',
    );
  }

  await FirebaseFirestore.instance.collection('opportunities').add({
    'title': title,
    'content': content,
    'category': category,
    'deadline': Timestamp.fromDate(deadline),
    'createdBy': currentUser.uid,
    'status': 'verified',
    'upvotes': 0,
    'downvotes': 0,
    'upvotedBy': <String>[],
    'downvotedBy': <String>[],
    'branch': null,
    'urgency': 'medium',
    'college': null,
    'verificationsCount': 1,
    'verifiedBy': [currentUser.uid],
    'timestamp': FieldValue.serverTimestamp(),
  });
}

Stream<QuerySnapshot<Map<String, dynamic>>> watchVerifiedOpportunities() {
  return FirebaseFirestore.instance
      .collection('opportunities')
      .where('status', isEqualTo: 'verified')
      .snapshots();
}

Future<void> upvoteOpportunity(String opportunityId) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) {
    throw FirebaseAuthException(
      code: 'not-authenticated',
      message: 'You must be signed in to upvote opportunities.',
    );
  }

  final document = FirebaseFirestore.instance
      .collection('opportunities')
      .doc(opportunityId);

  await FirebaseFirestore.instance.runTransaction((transaction) async {
    final snapshot = await transaction.get(document);
    final data = snapshot.data();
    if (data == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Opportunity not found.',
      );
    }

    final upvotedBy = List<String>.from(data['upvotedBy'] as List? ?? const []);
    final downvotedBy = List<String>.from(
      data['downvotedBy'] as List? ?? const [],
    );

    // If already upvoted, remove the upvote (toggle off).
    if (upvotedBy.contains(currentUser.uid)) {
      transaction.update(document, {
        'upvotes': FieldValue.increment(-1),
        'upvotedBy': FieldValue.arrayRemove([currentUser.uid]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    // Otherwise add an upvote. If the user had downvoted before, remove that downvote.
    final updates = <String, Object>{
      'upvotes': FieldValue.increment(1),
      'upvotedBy': FieldValue.arrayUnion([currentUser.uid]),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (downvotedBy.contains(currentUser.uid)) {
      updates['downvotes'] = FieldValue.increment(-1);
      updates['downvotedBy'] = FieldValue.arrayRemove([currentUser.uid]);
    }

    transaction.update(document, updates);
  });
}

Future<void> downvoteOpportunity(String opportunityId) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) {
    throw FirebaseAuthException(
      code: 'not-authenticated',
      message: 'You must be signed in to downvote opportunities.',
    );
  }

  final document = FirebaseFirestore.instance
      .collection('opportunities')
      .doc(opportunityId);

  await FirebaseFirestore.instance.runTransaction((transaction) async {
    final snapshot = await transaction.get(document);
    final data = snapshot.data();
    if (data == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Opportunity not found.',
      );
    }

    final upvotedBy = List<String>.from(data['upvotedBy'] as List? ?? const []);
    final downvotedBy = List<String>.from(
      data['downvotedBy'] as List? ?? const [],
    );

    // If already downvoted, remove the downvote (toggle off).
    if (downvotedBy.contains(currentUser.uid)) {
      transaction.update(document, {
        'downvotes': FieldValue.increment(-1),
        'downvotedBy': FieldValue.arrayRemove([currentUser.uid]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return;
    }

    // Otherwise add a downvote. If the user had upvoted before, remove that upvote.
    final updates = <String, Object>{
      'downvotes': FieldValue.increment(1),
      'downvotedBy': FieldValue.arrayUnion([currentUser.uid]),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (upvotedBy.contains(currentUser.uid)) {
      updates['upvotes'] = FieldValue.increment(-1);
      updates['upvotedBy'] = FieldValue.arrayRemove([currentUser.uid]);
    }

    transaction.update(document, updates);
  });
}

Future<void> verifyOpportunity(String opportunityId) async {
  final currentUser = FirebaseAuth.instance.currentUser;
  if (currentUser == null) {
    throw FirebaseAuthException(
      code: 'not-authenticated',
      message: 'You must be signed in to verify opportunities.',
    );
  }

  final document = FirebaseFirestore.instance
      .collection('opportunities')
      .doc(opportunityId);

  await FirebaseFirestore.instance.runTransaction((transaction) async {
    final snapshot = await transaction.get(document);
    final data = snapshot.data();
    if (data == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-found',
        message: 'Opportunity not found.',
      );
    }

      final verifiedBy = List<String>.from(data['verifiedBy'] as List? ?? const []);

      // Toggle: if already verified by this user, remove their verification.
      if (verifiedBy.contains(currentUser.uid)) {
        transaction.update(document, {
          'verificationsCount': FieldValue.increment(-1),
          'verifiedBy': FieldValue.arrayRemove([currentUser.uid]),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        return;
      }

      // Otherwise add a verification and mark as verified.
      transaction.update(document, {
        'status': 'verified',
        'verificationsCount': FieldValue.increment(1),
        'verifiedBy': FieldValue.arrayUnion([currentUser.uid]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
  });
}

Future<void> deleteOpportunity(String opportunityId) async {
  await FirebaseFirestore.instance
      .collection('opportunities')
      .doc(opportunityId)
      .delete();
}
