import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/app_state.dart';
import '../../services/firestore_service.dart';
import '../../models/group_model.dart';
import '../../models/student_model.dart';
import '../../utils/constants.dart';

/// لوحة تحكم المدرس: إحصائيات عامة + رسوم بيانية لنسب الحضور والغياب
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final teacher = context.watch<AppState>().currentTeacher!;
    final firestore = FirestoreService();

    return Scaffold(
      appBar: AppBar(title: const Text('الإحصائيات')),
      body: StreamBuilder<List<GroupModel>>(
        stream: firestore.groupsForTeacher(teacher.id),
        builder: (context, groupSnap) {
          if (!groupSnap.hasData) return const Center(child: CircularProgressIndicator());
          final groupList = groupSnap.data!;
          return StreamBuilder<List<StudentModel>>(
            stream: firestore.studentsForTeacher(teacher.id),
            builder: (context, studentSnap) {
              if (!studentSnap.hasData) return const Center(child: CircularProgressIndicator());
              final studentList = studentSnap.data!;
              final totalAttendance = studentList.fold<int>(0, (sum, s) => sum + s.attendanceCount);
              final totalAbsence = studentList.fold<int>(0, (sum, s) => sum + s.absenceCount);
              final boys = studentList.where((s) => s.gender == 'male').length;
              final girls = studentList.where((s) => s.gender == 'female').length;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.6,
                    children: [
                      _StatCard(title: 'عدد المجموعات', value: '${groupList.length}', color: AppColors.primary, icon: Icons.groups_rounded),
                      _StatCard(title: 'عدد الطلاب', value: '$boys', color: AppColors.secondary, icon: Icons.boy_rounded),
                      _StatCard(title: 'عدد الطالبات', value: '$girls', color: const Color(0xFFDB6BA6), icon: Icons.girl_rounded),
                      _StatCard(title: 'إجمالي الحضور', value: '$totalAttendance', color: AppColors.success, icon: Icons.check_circle_rounded),
                      _StatCard(title: 'إجمالي الغياب', value: '$totalAbsence', color: AppColors.danger, icon: Icons.cancel_rounded),
                      _StatCard(title: 'إجمالي الطلاب', value: '${studentList.length}', color: AppColors.warning, icon: Icons.people_alt_rounded),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('نسبة الحضور مقابل الغياب', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 180,
                    child: (totalAttendance + totalAbsence) == 0
                        ? const Center(child: Text('لا توجد بيانات كافية بعد'))
                        : PieChart(
                            PieChartData(
                              sections: [
                                PieChartSectionData(
                                  value: totalAttendance.toDouble(),
                                  color: AppColors.success,
                                  title: 'حضور',
                                  radius: 60,
                                ),
                                PieChartSectionData(
                                  value: totalAbsence.toDouble(),
                                  color: AppColors.danger,
                                  title: 'غياب',
                                  radius: 60,
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 24),
                  const Text('عدد الطلاب في كل مجموعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: groupList.isEmpty
                        ? const Center(child: Text('لا توجد مجموعات بعد'))
                        : BarChart(
                            BarChartData(
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final idx = value.toInt();
                                      if (idx < 0 || idx >= groupList.length) return const SizedBox();
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          groupList[idx].name,
                                          style: const TextStyle(fontSize: 9),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              barGroups: List.generate(groupList.length, (i) {
                                return BarChartGroupData(x: i, barRods: [
                                  BarChartRodData(
                                    toY: groupList[i].totalStudents.toDouble(),
                                    color: AppColors.primary,
                                    width: 18,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ]);
                              }),
                            ),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;
  const _StatCard({required this.title, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const Spacer(),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
          Text(title, style: TextStyle(color: color, fontSize: 11)),
        ],
      ),
    );
  }
}
