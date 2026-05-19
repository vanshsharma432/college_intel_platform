import 'package:flutter/material.dart';

import '../../firebase/auth.dart';
import '../shared/role_dashboard.dart';
import '../shared/opportunity_feed.dart';

class FresherHome extends StatelessWidget {
  const FresherHome({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  final String userName;
  final String userEmail;

  @override
  Widget build(BuildContext context) {
    return RoleDashboardPage(
      title: 'Freshers dashboard',
      subtitle:
          'Your feed surfaces only verified opportunities and useful college intelligence that seniors and moderators have already checked.',
      accentColor: const Color(0xFF7AE3C3),
      userName: userName,
      userEmail: userEmail,
      onSignOut: () => signOutUser(),
      sections: const [
        OpportunityFeedCard(canUpvote: true, width: double.infinity),
        DashboardCard(
          width: double.infinity,
          title: 'Today\'s priorities',
          subtitle:
              'Deadlines, club openings, and professor-specific tips tailored for new students.',
          child: _BulletList(
            items: [
              'First-year friendly opportunities',
              'Branch-specific updates',
              'Expiry-aware alerts',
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
                  const Icon(Icons.circle, size: 8, color: Color(0xFF7AE3C3)),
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
