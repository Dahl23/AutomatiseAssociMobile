import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../../core/utils/formatters.dart';
import '../../../attendance/domain/entities/attendance.dart';
import '../../../meetings/domain/entities/meeting.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/presentation/providers/app_data_controller.dart';

class PdfExportService {
  const PdfExportService._();

  static Future<void> shareGlobalReport({
    required AppDataController data,
  }) async {
    final bytes = await buildGlobalReport(data: data);
    await Printing.sharePdf(bytes: bytes, filename: 'poillissime-global.pdf');
  }

  static Future<void> shareMemberReport({
    required AppDataController data,
    required Member member,
  }) async {
    final bytes = await buildMemberReport(data: data, member: member);
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'poillissime-${_slug(member.name)}.pdf',
    );
  }

  static Future<void> shareMeetingReport({
    required AppDataController data,
    required Meeting meeting,
  }) async {
    final bytes = await buildMeetingReport(data: data, meeting: meeting);
    await Printing.sharePdf(
      bytes: bytes,
      filename:
          'poillissime-reunion-${AppFormatters.shortDate(meeting.date).replaceAll('/', '-')}.pdf',
    );
  }

  static Future<Uint8List> buildGlobalReport({
    required AppDataController data,
  }) async {
    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(),
        build: (context) => [
          _header('Poillissime', 'Rapport global association'),
          _summaryTable([
            ['Membres', data.members.length.toString()],
            ['Total cotisations', _money(data.totalContributions)],
            ['Total credits', _money(data.totalLoaned)],
            ['Credits en cours', _money(data.outstandingLoans)],
            ['Amendes collectees', _money(data.totalFinesPaid)],
            ['Amendes non payees', _money(data.totalFinesUnpaid)],
            ['Caisse estimee', _money(data.estimatedCash)],
          ]),
          _section('Membres'),
          _table(
            headers: [
              'Nom',
              'Telephone',
              'Inscription',
              'Cotise',
              'Solde credit',
            ],
            rows: data.members.map((member) {
              return [
                member.name,
                member.phone,
                AppFormatters.shortDate(member.createdAt),
                _money(data.totalContributedForMember(member.id)),
                _money(data.remainingForMember(member.id)),
              ];
            }).toList(),
          ),
          _section('Historique des operations'),
          _table(
            headers: ['Date', 'Type', 'Membre', 'Montant'],
            rows: data.recentActivities(limit: 1000).map((activity) {
              return [
                AppFormatters.shortDate(activity.date),
                activity.title,
                activity.subtitle,
                _money(activity.amount),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    return document.save();
  }

  static Future<Uint8List> buildMemberReport({
    required AppDataController data,
    required Member member,
  }) async {
    final contributions = data.contributionsForMember(member.id);
    final loans = data.loansForMember(member.id);
    final repayments = data.repaymentsForMember(member.id);
    final fines = data.finesForMember(member.id);

    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(),
        build: (context) => [
          _header('Poillissime', 'Rapport individuel'),
          _summaryTable([
            ['Membre', member.name],
            ['Telephone', member.phone],
            ['Date inscription', AppFormatters.shortDate(member.createdAt)],
            ['Total cotise', _money(data.totalContributedForMember(member.id))],
            ['Total emprunte', _money(data.totalBorrowedForMember(member.id))],
            ['Total rembourse', _money(data.totalRepaidForMember(member.id))],
            ['Amendes payees', _money(data.paidFinesForMember(member.id))],
            ['Amendes dues', _money(data.unpaidFinesForMember(member.id))],
            [
              'Solde credit restant',
              _money(data.remainingForMember(member.id)),
            ],
          ]),
          _section('Cotisations'),
          _table(
            headers: ['Date', 'Montant', 'Commentaire'],
            rows: contributions.map((item) {
              return [
                AppFormatters.shortDate(item.date),
                _money(item.amount),
                item.comment ?? '',
              ];
            }).toList(),
          ),
          _section('Credits'),
          _table(
            headers: ['Date', 'Montant', 'Statut', 'Reste'],
            rows: loans.map((loan) {
              return [
                AppFormatters.shortDate(loan.date),
                _money(loan.amount),
                loan.status.label,
                _money(data.remainingForLoan(loan.id)),
              ];
            }).toList(),
          ),
          _section('Remboursements'),
          _table(
            headers: ['Date', 'Credit', 'Montant'],
            rows: repayments.map((repayment) {
              final loan = data.loanById(repayment.loanId);
              return [
                AppFormatters.shortDate(repayment.date),
                loan == null
                    ? 'Credit supprime'
                    : AppFormatters.shortDate(loan.date),
                _money(repayment.amount),
              ];
            }).toList(),
          ),
          _section('Amendes'),
          _table(
            headers: ['Date', 'Type', 'Montant', 'Statut'],
            rows: fines.map((fine) {
              return [
                AppFormatters.shortDate(fine.date),
                fine.type.label,
                _money(fine.amount),
                fine.isPaid ? 'Paye' : 'Non paye',
              ];
            }).toList(),
          ),
        ],
      ),
    );

    return document.save();
  }

  static Future<Uint8List> buildMeetingReport({
    required AppDataController data,
    required Meeting meeting,
  }) async {
    final attendances = data.attendancesForMeeting(meeting.id);
    final fines = data.finesForMeeting(meeting.id);
    final contributedCount = attendances
        .where((item) => item.contributed)
        .length;

    final document = pw.Document();
    document.addPage(
      pw.MultiPage(
        pageTheme: _pageTheme(),
        build: (context) => [
          _header('Poillissime', 'Rapport reunion'),
          _summaryTable([
            ['Date', AppFormatters.shortDate(meeting.date)],
            ['Heure prevue', meeting.expectedTime],
            [
              'Membres presents',
              _countStatus(attendances, AttendanceStatus.present).toString(),
            ],
            [
              'Retards',
              _countStatus(attendances, AttendanceStatus.late).toString(),
            ],
            [
              'Absences',
              _countStatus(attendances, AttendanceStatus.absent).toString(),
            ],
            ['Cotisations du jour', contributedCount.toString()],
            [
              'Total amendes',
              _money(fines.fold(0, (sum, fine) => sum + fine.amount)),
            ],
          ]),
          _section('Presence'),
          _table(
            headers: ['Membre', 'Statut', 'Cotise'],
            rows: attendances.map((attendance) {
              return [
                data.memberName(attendance.memberId),
                attendance.status.label,
                attendance.contributed ? 'Oui' : 'Non',
              ];
            }).toList(),
          ),
          _section('Retards et absences'),
          _table(
            headers: ['Membre', 'Type', 'Montant', 'Statut'],
            rows: fines.map((fine) {
              return [
                data.memberName(fine.memberId),
                fine.type.label,
                _money(fine.amount),
                fine.isPaid ? 'Paye' : 'Non paye',
              ];
            }).toList(),
          ),
        ],
      ),
    );

    return document.save();
  }

  static pw.PageTheme _pageTheme() {
    return const pw.PageTheme(
      margin: pw.EdgeInsets.all(32),
      pageFormat: PdfPageFormat.a4,
    );
  }

  static pw.Widget _header(String title, String subtitle) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 14),
      margin: const pw.EdgeInsets.only(bottom: 18),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: PdfColors.teal700, width: 2),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.teal800,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(subtitle, style: const pw.TextStyle(fontSize: 12)),
            ],
          ),
          pw.Text(
            AppFormatters.shortDate(DateTime.now()),
            style: const pw.TextStyle(color: PdfColors.grey700),
          ),
        ],
      ),
    );
  }

  static pw.Widget _section(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 16, bottom: 8),
      child: pw.Text(
        title,
        style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
      ),
    );
  }

  static pw.Widget _summaryTable(List<List<String>> rows) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: const {0: pw.FlexColumnWidth(2), 1: pw.FlexColumnWidth(3)},
      children: rows.map((row) {
        return pw.TableRow(
          children: [_summaryCell(row[0], bold: true), _summaryCell(row[1])],
        );
      }).toList(),
    );
  }

  static pw.Widget _summaryCell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static pw.Widget _table({
    required List<String> headers,
    required List<List<String>> rows,
  }) {
    if (rows.isEmpty) {
      return pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
        ),
        child: pw.Text(
          'Aucune donnee',
          style: const pw.TextStyle(fontSize: 10),
        ),
      );
    }

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      border: pw.TableBorder.all(color: PdfColors.grey300),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.teal50),
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
      cellStyle: const pw.TextStyle(fontSize: 8),
      cellPadding: const pw.EdgeInsets.all(6),
    );
  }

  static int _countStatus(
    List<Attendance> attendances,
    AttendanceStatus status,
  ) {
    return attendances
        .where((attendance) => attendance.status == status)
        .length;
  }

  static String _money(double amount) {
    final rounded = amount.round();
    final text = rounded.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ' ',
    );
    return '$text FBU';
  }

  static String _slug(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }
}
