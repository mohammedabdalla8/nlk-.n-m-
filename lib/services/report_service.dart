import 'dart:io';
import 'package:excel/excel.dart' as xls;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import '../models/student_model.dart';

/// خدمة توليد تقارير PDF وExcel لكشوف الحضور والغياب وقوائم الطلاب
class ReportService {
  /// تصدير قائمة طلاب (حضور/غياب/كل الطلاب) إلى PDF
  Future<File> exportStudentsPdf({
    required String title,
    required List<StudentModel> students,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Header(level: 0, text: title, textDirection: pw.TextDirection.rtl),
          pw.Table.fromTextArray(
            headers: ['م', 'الاسم', 'الهاتف', 'هاتف ولي الأمر', 'الصف', 'المجموعة'],
            data: List.generate(students.length, (i) {
              final s = students[i];
              return [
                '${i + 1}',
                s.name,
                s.phone,
                s.parentPhone,
                s.grade,
                s.groupName,
              ];
            }),
            headerDirection: pw.TextDirection.rtl,
            cellAlignment: pw.Alignment.centerRight,
          ),
        ],
      ),
    );
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$title.pdf');
    await file.writeAsBytes(await doc.save());
    return file;
  }

  Future<void> printOrShare(File file) async {
    await Printing.sharePdf(bytes: await file.readAsBytes(), filename: file.path.split('/').last);
  }

  /// تصدير قائمة طلاب إلى Excel
  Future<File> exportStudentsExcel({
    required String title,
    required List<StudentModel> students,
  }) async {
    final workbook = xls.Excel.createExcel();
    final sheet = workbook['Sheet1'];
    sheet.appendRow([
      xls.TextCellValue('الاسم'),
      xls.TextCellValue('الهاتف'),
      xls.TextCellValue('هاتف ولي الأمر'),
      xls.TextCellValue('الصف'),
      xls.TextCellValue('المجموعة'),
      xls.TextCellValue('عدد الحضور'),
      xls.TextCellValue('عدد الغياب'),
    ]);
    for (final s in students) {
      sheet.appendRow([
        xls.TextCellValue(s.name),
        xls.TextCellValue(s.phone),
        xls.TextCellValue(s.parentPhone),
        xls.TextCellValue(s.grade),
        xls.TextCellValue(s.groupName),
        xls.IntCellValue(s.attendanceCount),
        xls.IntCellValue(s.absenceCount),
      ]);
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$title.xlsx');
    final bytes = workbook.encode();
    if (bytes != null) await file.writeAsBytes(bytes);
    return file;
  }
}
