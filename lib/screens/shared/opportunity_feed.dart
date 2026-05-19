import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:college_intel_platform/screens/shared/role_dashboard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../firebase/auth.dart';

class OpportunityFeedCard extends StatelessWidget {
  const OpportunityFeedCard({
    this.width = 1140,
    super.key,
    this.canManage = false,
    this.canVote = true,
    this.canUpvote = false,
    this.canVerify = false,
  });

  final bool canManage;
  final bool canVote;
  final bool canUpvote;
  final bool canVerify;
  final double width;

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      title: 'Verified opportunities',
      subtitle:
          'Latest campus openings, club windows, and deadlines that have been verified and published into the feed.',
      width: width,
      accentColor: const Color(0xFF7AE3C3),
      child: _OpportunityFeed(
        canManage: canManage,
        canVote: canVote,
        canUpvote: canUpvote,
        canVerify: canVerify,
      ),
    );
  }
}

class OpportunityComposerCard extends StatefulWidget {
  const OpportunityComposerCard({super.key, this.width = 1140});

  final double width;

  @override
  State<OpportunityComposerCard> createState() => _OpportunityComposerCardState();
}

class _OpportunityComposerCardState extends State<OpportunityComposerCard> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _branchController = TextEditingController();
  final TextEditingController _collegeController = TextEditingController();
  final TextEditingController _deadlineController = TextEditingController();

  String _urgency = 'medium';
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _categoryController.dispose();
    _branchController.dispose();
    _collegeController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final deadline = DateTime.tryParse(_deadlineController.text.trim());
    if (deadline == null) {
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw FirebaseAuthException(
          code: 'not-authenticated',
          message: 'You must be signed in to publish opportunities.',
        );
      }

      await FirebaseFirestore.instance.collection('opportunities').add({
        'title': _titleController.text.trim(),
        'content': _contentController.text.trim(),
        'category': _categoryController.text.trim(),
        'branch': _branchController.text.trim(),
        'college': _collegeController.text.trim(),
        'urgency': _urgency,
        'deadline': Timestamp.fromDate(deadline),
        'createdBy': currentUser.uid,
        'status': 'verified',
        'verificationsCount': 1,
        'verifiedBy': [currentUser.uid],
        'upvotes': 0,
        'timestamp': FieldValue.serverTimestamp(),
      });

      _formKey.currentState?.reset();
      _titleController.clear();
      _contentController.clear();
      _categoryController.clear();
      _branchController.clear();
      _collegeController.clear();
      _deadlineController.clear();
      setState(() {
        _urgency = 'medium';
      });
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      title: 'Publish opportunity',
      subtitle:
          'Only seniors and moderators can publish or delete opportunities.',
      width: widget.width,
      accentColor: const Color(0xFF8BB7FF),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                    validator: _requiredField('Enter a title.'),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 160,
                  child: DropdownButtonFormField<String>(
                    value: _urgency,
                    decoration: const InputDecoration(labelText: 'Urgency'),
                    items: const [
                      DropdownMenuItem(value: 'low', child: Text('Low')),
                      DropdownMenuItem(value: 'medium', child: Text('Medium')),
                      DropdownMenuItem(value: 'high', child: Text('High')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _urgency = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _contentController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Content'),
              validator: _requiredField('Enter the opportunity details.'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(labelText: 'Category'),
                    validator: _requiredField('Enter a category.'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _branchController,
                    decoration: const InputDecoration(labelText: 'Branch'),
                    validator: _requiredField('Enter a branch.'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _collegeController,
                    decoration: const InputDecoration(labelText: 'College'),
                    validator: _requiredField('Enter a college.'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _deadlineController,
                    decoration: const InputDecoration(
                      labelText: 'Deadline (YYYY-MM-DD)',
                    ),
                    validator: _deadlineValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.publish_outlined),
                label: const Text('Publish opportunity'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? Function(String?) _requiredField(String message) {
    return (value) {
      if (value == null || value.trim().isEmpty) {
        return message;
      }
      return null;
    };
  }

  String? _deadlineValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Enter a deadline.';
    }
    if (DateTime.tryParse(text) == null) {
      return 'Use YYYY-MM-DD format.';
    }
    return null;
  }
}

class _OpportunityFeed extends StatelessWidget {
  const _OpportunityFeed({
    required this.canManage,
    required this.canVote,
    required this.canUpvote,
    required this.canVerify,
  });

  final bool canManage;
  final bool canVote;
  final bool canUpvote;
  final bool canVerify;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: watchVerifiedOpportunities(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Text('Unable to load opportunities: ${snapshot.error}');
        }

        final docs = snapshot.data?.docs ?? const [];
        if (docs.isEmpty) {
          return const Text(
            'No verified opportunities yet.',
            style: TextStyle(color: Color(0xFFB7C6E4)),
          );
        }

        final sortedDocs = [...docs]..sort((left, right) {
          final leftDeadline = left.data()['deadline'] as Timestamp?;
          final rightDeadline = right.data()['deadline'] as Timestamp?;
          final leftMillis = leftDeadline?.millisecondsSinceEpoch ?? 0;
          final rightMillis = rightDeadline?.millisecondsSinceEpoch ?? 0;
          return leftMillis.compareTo(rightMillis);
        });

        return Column(
          children: sortedDocs
              .map(
                (doc) => _OpportunityCard(
                  key: ValueKey(doc.id),
                  doc: doc,
                  canManage: canManage,
                  canVote: canVote,
                  canUpvote: canUpvote,
                  canVerify: canVerify,
                ),
              )
              .toList(),
        );
      },
    );
  }
}

enum _VoteState { none, upvoted, downvoted }

class _OpportunityCard extends StatefulWidget {
  const _OpportunityCard({
    super.key,
    required this.doc,
    required this.canManage,
    required this.canVote,
    required this.canUpvote,
    required this.canVerify,
  });

  final QueryDocumentSnapshot<Map<String, dynamic>> doc;
  final bool canManage;
  final bool canVote;
  final bool canUpvote;
  final bool canVerify;

  @override
  State<_OpportunityCard> createState() => _OpportunityCardState();
}

class _OpportunityCardState extends State<_OpportunityCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _voteController;
  late final Animation<double> _voteScale;
  _VoteState _optimisticVote = _VoteState.none;
  bool? _optimisticVerified;

  @override
  void initState() {
    super.initState();
    _voteController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _voteScale = Tween<double>(begin: 1, end: 1.08).animate(
      CurvedAnimation(parent: _voteController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _voteController.dispose();
    super.dispose();
  }

  _VoteState _currentVote(Map<String, dynamic> data) {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      return _VoteState.none;
    }

    final upvotedBy = List<String>.from(data['upvotedBy'] as List? ?? const []);
    if (upvotedBy.contains(currentUser.uid)) {
      return _VoteState.upvoted;
    }

    final downvotedBy = List<String>.from(
      data['downvotedBy'] as List? ?? const [],
    );
    if (downvotedBy.contains(currentUser.uid)) {
      return _VoteState.downvoted;
    }

    return _VoteState.none;
  }

  Future<void> _handleVote(Future<void> Function() action, _VoteState vote) async {
    setState(() {
      _optimisticVote = vote;
    });
    try {
      await _voteController.forward(from: 0);
      await action();
      await Future<void>.delayed(const Duration(milliseconds: 250));
    } finally {
      if (mounted) {
        setState(() {
          _optimisticVote = _VoteState.none;
        });
      }
    }
  }

  Future<void> _handleVerify(Future<void> Function() action, bool target) async {
    setState(() {
      _optimisticVerified = target;
    });
    try {
      await action();
      await Future<void>.delayed(const Duration(milliseconds: 250));
    } finally {
      if (mounted) {
        setState(() {
          _optimisticVerified = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.doc.data();
    final deadline = data['deadline'] as Timestamp?;
    final branch = data['branch'] as String?;
    final college = data['college'] as String?;
    final urgency = (data['urgency'] as String? ?? 'medium').toUpperCase();
    final verificationsCount = data['verificationsCount'] as int? ?? 0;
    final upvotes = data['upvotes'] as int? ?? 0;
    final downvotes = data['downvotes'] as int? ?? 0;
    final voteState = _optimisticVote == _VoteState.none
        ? _currentVote(data)
        : _optimisticVote;
    final canManage = widget.canManage;
    final canVote = widget.canVote;
    final canUpvote = widget.canUpvote;
    final canVerify = widget.canVerify;
    final isUpvoted = voteState == _VoteState.upvoted;
    final isDownvoted = voteState == _VoteState.downvoted;
    final verifiedBy = List<String>.from(data['verifiedBy'] as List? ?? const []);
    final currentUser = FirebaseAuth.instance.currentUser;
    final currentUserVerified = currentUser != null && verifiedBy.contains(currentUser.uid);
    final isVerified = _optimisticVerified == null ? currentUserVerified : _optimisticVerified!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D1627),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x223AD6B3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['title'] as String? ?? 'Untitled opportunity',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      data['content'] as String? ?? '',
                      style: const TextStyle(color: Color(0xFFD7E3F7)),
                    ),
                  ],
                ),
              ),
              if (canManage)
                TextButton.icon(
                  onPressed: () async {
                    await deleteOpportunity(widget.doc.id);
                  },
                  icon: const Icon(Icons.delete_outline, color: Color(0xFFFF6B6B)),
                  label: const Text('Delete', style: TextStyle(color: Color(0xFFFF6B6B))),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(label: data['category'] as String? ?? 'General'),
              if (branch != null && branch.trim().isNotEmpty)
                _Tag(label: branch),
              if (college != null && college.trim().isNotEmpty)
                _Tag(label: college),
              _Tag(label: 'Urgency: $urgency'),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.end,
            children: [
              if (canVote && canUpvote)
                _VoteActionButton(
                  label: 'Upvote',
                  count: upvotes,
                  icon: Icons.thumb_up_alt_outlined,
                  activeIcon: Icons.thumb_up,
                  activeColor: const Color(0xFF7AE3C3),
                  active: isUpvoted,
                  animation: _voteScale,
                  onPressed: () async {
                    final target = isUpvoted ? _VoteState.none : _VoteState.upvoted;
                    await _handleVote(
                      () => upvoteOpportunity(widget.doc.id),
                      target,
                    );
                  },
                ),
              if (canVote)
                _VoteActionButton(
                  label: 'Downvote',
                  count: downvotes,
                  icon: Icons.thumb_down_alt_outlined,
                  activeIcon: Icons.thumb_down,
                  activeColor: const Color(0xFFFF6B6B),
                  active: isDownvoted,
                  animation: _voteScale,
                  isTonal: true,
                  onPressed: () async {
                    final target = isDownvoted ? _VoteState.none : _VoteState.downvoted;
                    await _handleVote(
                      () => downvoteOpportunity(widget.doc.id),
                      target,
                    );
                  },
                ),
              _MetaStat(label: 'Verified by:', value: verificationsCount),
              if (canVerify)
                FilledButton.icon(
                  onPressed: () async {
                    final target = !currentUserVerified;
                    await _handleVerify(() => verifyOpportunity(widget.doc.id), target);
                  },
                  icon: Icon(isVerified ? Icons.verified : Icons.verified_outlined, color: isVerified ? const Color(0xFF7AE3C3) : null),
                  label: Text(isVerified ? 'Verified' : 'Verify', style: TextStyle(color: isVerified ? const Color(0xFF7AE3C3) : null),),
                  style: FilledButton.styleFrom(
                    backgroundColor: isVerified ? const Color(0xFF282C32) : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Deadline: ${deadline?.toDate().toLocal().toIso8601String().split('T').first ?? 'N/A'}',
            style: const TextStyle(color: Color(0xFFB7C6E4)),
          ),
        ],
      ),
    );
  }
}

class _VoteActionButton extends StatelessWidget {
  const _VoteActionButton({
    required this.label,
    required this.count,
    required this.icon,
    required this.activeIcon,
    required this.activeColor,
    required this.active,
    required this.onPressed,
    required this.animation,
    this.isTonal = false,
  });

  final String label;
  final int count;
  final IconData icon;
  final IconData activeIcon;
  final Color activeColor;
  final bool active;
  final VoidCallback? onPressed;
  final Animation<double> animation;
  final bool isTonal;

  @override
  Widget build(BuildContext context) {
    final buttonIcon = Icon(
      active ? activeIcon : icon,
      color: active ? activeColor : null,
    );

    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: active ? const Color(0xFF282C32) : null,
    );

    final button = isTonal
        ? FilledButton.tonalIcon(
            onPressed: onPressed,
            icon: buttonIcon,
            label: Text(label, style: TextStyle(color: active? activeColor:  Colors.black),),
            style: buttonStyle,
          )
        : FilledButton.icon(
            onPressed: onPressed,
            icon: buttonIcon,
            label: Text(label, style: TextStyle(color: active? activeColor:  Colors.black)),
            style: buttonStyle,
          );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final scale = active ? animation.value : 1.0;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.scale(scale: scale, child: child),
            const SizedBox(width: 6),
            _CountChip(count: count),
          ],
        );
      },
      child: button,
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0x2211D0A5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _MetaStat extends StatelessWidget {
  const _MetaStat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0x1411D0A5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label $value',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x2211D0A5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}