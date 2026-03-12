import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _searchQuery = '';
  String _activeFilter = 'All';

  final List<String> _filters = ['All', 'Active', 'Pending', 'Suspended'];

  final List<_MockMember> _members = [
    _MockMember('Abebe Kebede', 'abebe.k@email.com', 'MEMBER', 'ACTIVE', '+251 91 234 5678'),
    _MockMember('Sara Hailu', 'sara.h@email.com', 'MEMBER', 'ACTIVE', '+251 91 345 6789'),
    _MockMember('Dawit Tadesse', 'dawit.t@email.com', 'COACH', 'ACTIVE', '+251 91 456 7890'),
    _MockMember('Meron Assefa', 'meron.a@email.com', 'MEMBER', 'PENDING', '+251 91 567 8901'),
    _MockMember('Yonas Bekele', 'yonas.b@email.com', 'MEMBER', 'ACTIVE', '+251 91 678 9012'),
    _MockMember('Tigist Wolde', 'tigist.w@email.com', 'ADMIN', 'ACTIVE', '+251 91 789 0123'),
    _MockMember('Henok Girma', 'henok.g@email.com', 'MEMBER', 'SUSPENDED', '+251 91 890 1234'),
    _MockMember('Liya Mekonnen', 'liya.m@email.com', 'MEMBER', 'ACTIVE', '+251 91 901 2345'),
    _MockMember('Fikadu Demisse', 'fikadu.d@email.com', 'MEMBER', 'PENDING', '+251 91 012 3456'),
    _MockMember('Hana Tessema', 'hana.t@email.com', 'COACH', 'ACTIVE', '+251 91 123 4567'),
  ];

  List<_MockMember> get _filteredMembers {
    var list = _members;
    if (_searchQuery.isNotEmpty) {
      list = list.where((m) =>
          m.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          m.email.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    if (_activeFilter != 'All') {
      list = list.where((m) => m.status == _activeFilter.toUpperCase()).toList();
    }
    return list;
  }

  int get _activeCount => _members.where((m) => m.status == 'ACTIVE').length;
  int get _pendingCount => _members.where((m) => m.status == 'PENDING').length;

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredMembers;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Members'),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1, color: AppColors.primary),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.card,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search members...',
                hintStyle: const TextStyle(color: AppColors.mutedForeground, fontSize: 14),
                prefixIcon: const Icon(Icons.search, color: AppColors.mutedForeground, size: 20),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _statCard('Total Members', '${_members.length}', Icons.people, AppColors.primary),
                const SizedBox(width: 8),
                _statCard('Active', '$_activeCount', Icons.check_circle, AppColors.success),
                const SizedBox(width: 8),
                _statCard('New This Month', '3', Icons.trending_up, AppColors.info),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                final isActive = f == _activeFilter;
                return FilterChip(
                  label: Text(f),
                  selected: isActive,
                  onSelected: (_) => setState(() => _activeFilter = f),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.card,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isActive ? AppColors.primaryForeground : AppColors.mutedForeground,
                  ),
                  side: BorderSide(color: isActive ? AppColors.primary : AppColors.border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _buildMemberCard(filtered[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.foreground)),
            const SizedBox(height: 2),
            Text(title, style: const TextStyle(fontSize: 10, color: AppColors.mutedForeground), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberCard(_MockMember member) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Text(
                member.name[0],
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          member.name,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.foreground),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _roleBadge(member.role),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.email,
                    style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    member.phone,
                    style: const TextStyle(fontSize: 12, color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge.fromStatus(member.status),
          ],
        ),
      ),
    );
  }

  Widget _roleBadge(String role) {
    final color = switch (role) {
      'ADMIN' => AppColors.destructive,
      'COACH' => AppColors.secondary,
      _ => AppColors.mutedForeground,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        role,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

class _MockMember {
  final String name;
  final String email;
  final String role;
  final String status;
  final String phone;
  const _MockMember(this.name, this.email, this.role, this.status, this.phone);
}
