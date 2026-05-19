import 'package:flutter/material.dart';

import '../../firebase/auth.dart';
import '../shared/role_dashboard.dart';
import '../shared/opportunity_feed.dart';

class SeniorHome extends StatelessWidget {
  const SeniorHome({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  final String userName;
  final String userEmail;

  @override
  Widget build(BuildContext context) {
    return RoleDashboardPage(
      title: 'Senior contributor hub',
      subtitle:
          'Upload opportunities, add context, and help juniors see openings before deadlines close.',
      accentColor: const Color(0xFF8BB7FF),
      userName: userName,
      userEmail: userEmail,
      onSignOut: () => signOutUser(),
      sections: const [
        OpportunityComposerCard(),
        OpportunityFeedCard(canManage: true, canVerify: true, canVote: false),
        DashboardCard(
          title: 'Contribution lane',
          subtitle:
              'Use the opportunity uploader to submit internships, club openings, events, and hidden campus tips.',
          child: _BulletList(
            items: [
              'Branch-tagged uploads',
              'Deadline-aware posts',
              'Pending verification queue',
            ],
          ),
        ),
        DashboardCard(
          title: 'Credibility layer',
          subtitle:
              'Higher-quality contributions improve trust and help the freshest intel rise to the top.',
          child: _BulletList(
            items: [
              'Verified posts outrank noise',
              'Community upvotes improve reach',
              'Expired posts fall out automatically',
            ],
          ),
        ),
      ],
    );
  }
}

class _BulletList extends StatelessWidget {
  const _BulletList({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items
          .map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.circle, size: 8, color: Color(0xFF8BB7FF)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(item, style: const TextStyle(height: 1.4)),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
