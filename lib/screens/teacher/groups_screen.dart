import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../services/firestore_service.dart';
import '../../models/group_model.dart';
import '../../utils/constants.dart';
import 'create_group_screen.dart';
import 'group_detail_screen.dart';
import 'dashboard_screen.dart';
import 'search_screen.dart';
import '../secretary/manage_students_screen.dart';

/// الشاشة الرئيسية للمدرس/السكرتير - تعرض المجموعات مع تنقل سفلي
class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _GroupsList(),
      const DashboardScreen(),
      const SearchScreen(),
    ];
    return Scaffold(
      body: pages[_tabIndex],
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateGroupScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('مجموعة جديدة'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.groups_rounded), label: 'المجموعات'),
          NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'الإحصائيات'),
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'بحث'),
        ],
      ),
    );
  }
}

class _GroupsList extends StatelessWidget {
  const _GroupsList();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final teacher = appState.currentTeacher!;
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('مجموعاتي'),
        actions: [
          if (appState.accountType == AccountType.secretary)
            IconButton(
              icon: const Icon(Icons.manage_accounts_rounded),
              tooltip: 'إدارة الطلاب',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageStudentsScreen()),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.dark_mode_rounded),
            onPressed: () => context.read<AppState>().toggleTheme(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AppState>().signOut(),
          ),
        ],
      ),
      body: StreamBuilder<List<GroupModel>>(
        stream: firestore.groupsForTeacher(teacher.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final groupList = snapshot.data!;
          if (groupList.isEmpty) {
            return const Center(child: Text('لا توجد مجموعات بعد. أضف مجموعة جديدة.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groupList.length,
            itemBuilder: (context, i) {
              final g = groupList[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text('${g.totalStudents}',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ),
                  title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${g.grade} • ${g.day} • ${g.startTime} - ${g.endTime}'),
                  trailing: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => GroupDetailScreen(group: g)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
