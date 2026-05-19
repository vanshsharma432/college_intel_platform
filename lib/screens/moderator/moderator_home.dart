import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../firebase/auth.dart';
import '../shared/opportunity_feed.dart';
import '../shared/role_dashboard.dart';

class ModeratorHome extends StatelessWidget {
  const ModeratorHome({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  final String userName;
  final String userEmail;

  @override
  Widget build(BuildContext context) {
    return RoleDashboardPage(
      title: 'Moderator console',
      subtitle:
          'Approve moderator requests, keep the directory clean, and make sure the intelligence feed stays accurate.',
      accentColor: const Color(0xFFFFB76B),
      userName: userName,
      userEmail: userEmail,
      onSignOut: () => signOutUser(),
      sections: [
        const OpportunityComposerCard(width: double.infinity),
        const OpportunityFeedCard(canManage: true, canVerify: true, canVote: false, width: double.infinity),
        DashboardCard(
          title: 'Verification queue',
          subtitle:
              'Approved moderators can review pending moderator requests and promote trusted users.',
          child: _ModeratorQueue(),
          width: double.infinity,
          accentColor: const Color(0xFFFFB76B),
        ),
      ],
    );
  }
}

class _ModeratorQueue extends StatelessWidget {
  const _ModeratorQueue();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: watchModeratorRequests(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Text('Unable to load requests: ${snapshot.error}');
        }

        final docs = snapshot.data?.docs ?? const [];
        if (docs.isEmpty) {
          return const Text(
            'No pending moderator requests right now.',
            style: TextStyle(color: Color(0xFFB7C6E4)),
          );
        }

        final sortedDocs = [...docs]..sort((left, right) {
          final leftTimestamp = left.data()['createdAt'] as Timestamp?;
          final rightTimestamp = right.data()['createdAt'] as Timestamp?;

          final leftMillis = leftTimestamp?.millisecondsSinceEpoch ?? 0;
          final rightMillis = rightTimestamp?.millisecondsSinceEpoch ?? 0;
          return rightMillis.compareTo(leftMillis);
        });

        return Column(
          children: sortedDocs.map((doc) {
            final data = doc.data();
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1627),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0x22FFB76B)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['name'] as String? ?? 'Unnamed user',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${data['email'] ?? ''} · ${data['branch'] ?? 'No branch provided'}',
                    style: const TextStyle(color: Color(0xFFB7C6E4)),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFB76B),
                      ),
                      onPressed: () async {
                        final currentUser = FirebaseAuth.instance.currentUser;
                        if (currentUser == null) {
                          return;
                        }

                        await approveModeratorRequest(
                          userId: doc.id,
                          verifiedBy: currentUser.uid,
                        );
                      },
                      child: const Text('Approve moderator'),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _ToolsList extends StatelessWidget {
  const _ToolsList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ToolItem(title: 'Approve or reject pending moderator requests'),
        SizedBox(height: 10),
        _ToolItem(title: 'Watch for expired or low-quality opportunity posts'),
        SizedBox(height: 10),
        _ToolItem(title: 'Keep the fresher feed safe and actionable'),
      ],
    );
  }
}

class _ToolItem extends StatelessWidget {
  const _ToolItem({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.shield_outlined, size: 18, color: Color(0xFFFFB76B)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Color(0xFFD7E3F7), height: 1.4),
          ),
        ),
      ],
    );
  }
}
