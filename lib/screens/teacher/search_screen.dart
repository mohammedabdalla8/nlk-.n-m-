import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../services/firestore_service.dart';
import '../../models/student_model.dart';

/// محرك بحث سريع عن الطلاب بالاسم/الهاتف/هاتف ولي الأمر/المجموعة/الصف
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _firestore = FirestoreService();
  List<StudentModel> _results = [];
  bool _loading = false;

  Future<void> _search(String query) async {
    setState(() => _loading = true);
    final teacherId = context.read<AppState>().currentTeacher!.id;
    final results = await _firestore.searchStudents(teacherId, query);
    if (mounted) setState(() {
      _results = results;
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          onChanged: _search,
          decoration: const InputDecoration(
            hintText: 'ابحث بالاسم، الهاتف، المجموعة، الصف...',
            border: InputBorder.none,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _results.length,
              itemBuilder: (context, i) {
                final s = _results[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(s.name.isNotEmpty ? s.name[0] : '?')),
                    title: Text(s.name),
                    subtitle: Text('${s.grade} • ${s.groupName} • ${s.phone}'),
                  ),
                );
              },
            ),
    );
  }
}
