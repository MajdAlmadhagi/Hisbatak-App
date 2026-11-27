import 'dart:typed_data';
import 'package:flutter/material.dart' show BuildContext;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/entities/accounting_report_entity.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/expense_split_entity.dart';
import '../../domain/entities/user_profile.dart';
import '../utils/formatters.dart';

/// Contract for PDF Accounting Report Generation & Exporting.
///
/// SOLID Principles:
/// - Single Responsibility Principle (SRP): Handles solely the PDF document creation, formatting, previewing and sharing.
/// - Interface Segregation Principle (ISP): High level abstraction for printing and exporting accounting statements.
abstract class IPdfAccountingService {
  Future<Uint8List> generateGroupReportPdf(
    GroupAccountingReport report, {
    UserProfile? userProfile,
    pw.Font? regularFont,
    pw.Font? boldFont,
  });

  Future<Uint8List> generateMemberReportPdf(
    MemberAccountingReport report, {
    UserProfile? userProfile,
    pw.Font? regularFont,
    pw.Font? boldFont,
  });

  Future<void> previewOrPrintGroupReport(
    BuildContext context,
    GroupAccountingReport report, {
    UserProfile? userProfile,
  });

  Future<void> previewOrPrintMemberReport(
    BuildContext context,
    MemberAccountingReport report, {
    UserProfile? userProfile,
  });

  Future<void> shareGroupReportPdf(
    BuildContext context,
    GroupAccountingReport report, {
    UserProfile? userProfile,
  });

  Future<void> shareMemberReportPdf(
    BuildContext context,
    MemberAccountingReport report, {
    UserProfile? userProfile,
  });
}

/// Concrete implementation of [IPdfAccountingService] using `pdf` and `printing` packages.
class PdfAccountingService implements IPdfAccountingService {
  // Theme Color Palette
  static final PdfColor _primaryDark = PdfColor.fromHex('#0F172A');
  static final PdfColor _primaryEmerald = PdfColor.fromHex('#10B981');
  static final PdfColor _secondarySlate = PdfColor.fromHex('#1E293B');
  static final PdfColor _bgLight = PdfColor.fromHex('#F8FAFC');
  static final PdfColor _surfaceWhite = PdfColor.fromHex('#FFFFFF');
  static final PdfColor _borderColor = PdfColor.fromHex('#E2E8F0');
  static final PdfColor _textPrimary = PdfColor.fromHex('#0F172A');
  static final PdfColor _textMuted = PdfColor.fromHex('#64748B');
  static final PdfColor _expenseRed = PdfColor.fromHex('#EF4444');
  static final PdfColor _incomeGreen = PdfColor.fromHex('#10B981');
  static final PdfColor _badgeGreenBg = PdfColor.fromHex('#DCFCE7');
  static final PdfColor _badgeRedBg = PdfColor.fromHex('#FEE2E2');
  static final PdfColor _badgeNeutralBg = PdfColor.fromHex('#F1F5F9');

  Future<pw.Font> _loadRegularFont() async {
    try {
      return await PdfGoogleFonts.cairoRegular();
    } catch (_) {
      try {
        return await PdfGoogleFonts.amiriRegular();
      } catch (_) {
        return pw.Font.helvetica();
      }
    }
  }

  Future<pw.Font> _loadBoldFont() async {
    try {
      return await PdfGoogleFonts.cairoBold();
    } catch (_) {
      try {
        return await PdfGoogleFonts.amiriBold();
      } catch (_) {
        return pw.Font.helveticaBold();
      }
    }
  }

  @override
  Future<Uint8List> generateGroupReportPdf(
    GroupAccountingReport report, {
    UserProfile? userProfile,
    pw.Font? regularFont,
    pw.Font? boldFont,
  }) async {
    final pdf = pw.Document();
    final fontRegular = regularFont ?? await _loadRegularFont();
    final fontBold = boldFont ?? await _loadBoldFont();

    final currency = userProfile?.currencySymbol ?? 'ر.س';
    final userName = userProfile?.fullName ?? 'أحمد الشمري';
    final dateStr = DateFormat('yyyy/MM/dd - hh:mm a', 'en_US')
        .format(report.generatedAt)
        .replaceAll('AM', 'صباحاً')
        .replaceAll('PM', 'مساءً');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        header: (context) => _buildPdfHeader(
          title: 'كشف حساب المجموعة',
          subtitle: report.group.name,
          dateStr: dateStr,
          fontBold: fontBold,
          fontRegular: fontRegular,
        ),
        footer: (context) => _buildPdfFooter(
          context: context,
          fontRegular: fontRegular,
        ),
        build: (context) => [
          pw.SizedBox(height: 12),

          // Group Info & Preparer Banner
          _buildInfoBanner(
            fontBold: fontBold,
            fontRegular: fontRegular,
            items: [
              _InfoItem('اسم المجموعة:', report.group.name),
              _InfoItem('نوع المجموعة:', _translateGroupType(report.group.type)),
              _InfoItem('عدد الأعضاء:', '${report.members.length} أعضاء'),
              _InfoItem('المحاسب المسؤول:', userName),
            ],
          ),

          pw.SizedBox(height: 16),

          // Financial Summary KPI Cards
          pw.Text(
            'الملخص المالي للمجموعة',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 14,
              color: _textPrimary,
            ),
          ),
          pw.SizedBox(height: 8),

          pw.Row(
            children: [
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'إجمالي المصروفات',
                  value: Formatters.formatCurrency(report.totalExpensesAmount,
                      currencySymbol: currency),
                  bgColor: _bgLight,
                  textColor: _textPrimary,
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'لك في ذمة الأعضاء',
                  value: Formatters.formatCurrency(
                      report.debtSummary.totalOwedToUser,
                      currencySymbol: currency),
                  bgColor: _badgeGreenBg,
                  textColor: _incomeGreen,
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'عليك للآخرين',
                  value: Formatters.formatCurrency(
                      report.debtSummary.totalUserOwes,
                      currencySymbol: currency),
                  bgColor: _badgeRedBg,
                  textColor: _expenseRed,
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'صافي الموقف المالي',
                  value: Formatters.formatSignedCurrency(
                      report.debtSummary.netPosition,
                      currencySymbol: currency),
                  bgColor: report.owesUser
                      ? _badgeGreenBg
                      : (report.userOwes ? _badgeRedBg : _bgLight),
                  textColor: report.owesUser
                      ? _incomeGreen
                      : (report.userOwes ? _expenseRed : _textPrimary),
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          // Members Balance Table
          pw.Text(
            'أرصدة ومواقف أعضاء المجموعة',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 14,
              color: _textPrimary,
            ),
          ),
          pw.SizedBox(height: 8),

          _buildMembersTable(
            members: report.members,
            currency: currency,
            fontBold: fontBold,
            fontRegular: fontRegular,
          ),

          pw.SizedBox(height: 20),

          // Expenses Ledger
          pw.Text(
            'سجل فواتير ومصروفات المجموعة (${report.expenses.length} فواتير)',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 14,
              color: _textPrimary,
            ),
          ),
          pw.SizedBox(height: 8),

          if (report.expenses.isEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(
                color: _bgLight,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: _borderColor),
              ),
              child: pw.Text(
                'لا توجد مصروفات مسجلة لهذه المجموعة بعد',
                style: pw.TextStyle(font: fontRegular, color: _textMuted),
              ),
            )
          else
            _buildGroupExpensesTable(
              expenses: report.expenses,
              currency: currency,
              fontBold: fontBold,
              fontRegular: fontRegular,
            ),

          if (report.settlements.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            pw.Text(
              'سجل التسويات والمدفوعات (${report.settlements.length})',
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 14,
                color: _textPrimary,
              ),
            ),
            pw.SizedBox(height: 8),
            _buildSettlementsTable(
              settlements: report.settlements,
              currency: currency,
              fontBold: fontBold,
              fontRegular: fontRegular,
            ),
          ],

          pw.SizedBox(height: 24),
          _buildSignatureBox(fontBold: fontBold, fontRegular: fontRegular),
        ],
      ),
    );

    return pdf.save();
  }

  @override
  Future<Uint8List> generateMemberReportPdf(
    MemberAccountingReport report, {
    UserProfile? userProfile,
    pw.Font? regularFont,
    pw.Font? boldFont,
  }) async {
    final pdf = pw.Document();
    final fontRegular = regularFont ?? await _loadRegularFont();
    final fontBold = boldFont ?? await _loadBoldFont();

    final currency = userProfile?.currencySymbol ?? 'ر.س';
    final userName = userProfile?.fullName ?? 'أحمد الشمري';
    final dateStr = DateFormat('yyyy/MM/dd - hh:mm a', 'en_US')
        .format(report.generatedAt)
        .replaceAll('AM', 'صباحاً')
        .replaceAll('PM', 'مساءً');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        header: (context) => _buildPdfHeader(
          title: 'كشف حساب تفصيلي',
          subtitle: 'بين المستخدم والعضو: ${report.memberName}',
          dateStr: dateStr,
          fontBold: fontBold,
          fontRegular: fontRegular,
        ),
        footer: (context) => _buildPdfFooter(
          context: context,
          fontRegular: fontRegular,
        ),
        build: (context) => [
          pw.SizedBox(height: 12),

          // Member & Scope Info Banner
          _buildInfoBanner(
            fontBold: fontBold,
            fontRegular: fontRegular,
            items: [
              _InfoItem('اسم العضو:', report.memberName),
              _InfoItem('نطاق الكشف:', report.specificGroupName ?? 'جميع المجموعات المشتركة'),
              _InfoItem('الحساب المقابل:', userName),
              _InfoItem(
                'الموقف المحاسبي:',
                report.isBalanced
                    ? 'حساب متعادل بالكامل'
                    : (report.owesUser ? 'العضو يَدين لك' : 'أنت مدين للعضو'),
              ),
            ],
          ),

          pw.SizedBox(height: 16),

          // Financial Summary KPI Cards
          pw.Text(
            'ملخص الحساب المالي المتبادل',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 14,
              color: _textPrimary,
            ),
          ),
          pw.SizedBox(height: 8),

          pw.Row(
            children: [
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'إجمالي المدين (لك عليه)',
                  value: Formatters.formatCurrency(report.totalDebit,
                      currencySymbol: currency),
                  bgColor: _badgeGreenBg,
                  textColor: _incomeGreen,
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'إجمالي الدائن (له عليك)',
                  value: Formatters.formatCurrency(report.totalCredit,
                      currencySymbol: currency),
                  bgColor: _badgeRedBg,
                  textColor: _expenseRed,
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'إجمالي التسويات',
                  value: Formatters.formatCurrency(report.totalSettled,
                      currencySymbol: currency),
                  bgColor: _bgLight,
                  textColor: _textPrimary,
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'الرصيد الصافي النهائي',
                  value: Formatters.formatSignedCurrency(report.netBalance,
                      currencySymbol: currency),
                  bgColor: report.owesUser
                      ? _badgeGreenBg
                      : (report.userOwes ? _badgeRedBg : _bgLight),
                  textColor: report.owesUser
                      ? _incomeGreen
                      : (report.userOwes ? _expenseRed : _textPrimary),
                  fontBold: fontBold,
                  fontRegular: fontRegular,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          // Shared Groups Breakdown
          if (report.memberships.isNotEmpty) ...[
            pw.Text(
              'المجموعات المشتركة وأرصدتها',
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 14,
                color: _textPrimary,
              ),
            ),
            pw.SizedBox(height: 8),
            _buildMemberGroupsChips(
              memberships: report.memberships,
              currency: currency,
              fontBold: fontBold,
              fontRegular: fontRegular,
            ),
            pw.SizedBox(height: 20),
          ],

          // Detailed Ledger Table
          pw.Text(
            'دفتر الأستاذ وحركات الحساب (${report.ledgerEntries.length} حركات)',
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 14,
              color: _textPrimary,
            ),
          ),
          pw.SizedBox(height: 8),

          if (report.ledgerEntries.isEmpty)
            pw.Container(
              padding: const pw.EdgeInsets.all(16),
              alignment: pw.Alignment.center,
              decoration: pw.BoxDecoration(
                color: _bgLight,
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: _borderColor),
              ),
              child: pw.Text(
                'لا توجد حركات أو فواتير مشتركة مسجلة حتى الآن',
                style: pw.TextStyle(font: fontRegular, color: _textMuted),
              ),
            )
          else
            _buildMemberLedgerTable(
              entries: report.ledgerEntries,
              currency: currency,
              totalDebit: report.totalDebit,
              totalCredit: report.totalCredit,
              netBalance: report.netBalance,
              fontBold: fontBold,
              fontRegular: fontRegular,
            ),

          pw.SizedBox(height: 24),

          // Settlement statement box
          _buildSettlementNoticeBox(
            report: report,
            currency: currency,
            fontBold: fontBold,
            fontRegular: fontRegular,
          ),

          pw.SizedBox(height: 24),
          _buildSignatureBox(
            fontBold: fontBold,
            fontRegular: fontRegular,
            firstParty: userName,
            secondParty: report.memberName,
          ),
        ],
      ),
    );

    return pdf.save();
  }

  @override
  Future<void> previewOrPrintGroupReport(
    BuildContext context,
    GroupAccountingReport report, {
    UserProfile? userProfile,
  }) async {
    final pdfBytes = await generateGroupReportPdf(report, userProfile: userProfile);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'كشف_حساب_مجموعة_${report.group.name}.pdf',
    );
  }

  @override
  Future<void> previewOrPrintMemberReport(
    BuildContext context,
    MemberAccountingReport report, {
    UserProfile? userProfile,
  }) async {
    final pdfBytes = await generateMemberReportPdf(report, userProfile: userProfile);
    final scopeName = report.specificGroupName != null
        ? '_${report.specificGroupName}'
        : '';
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'كشف_حساب_${report.memberName}$scopeName.pdf',
    );
  }

  @override
  Future<void> shareGroupReportPdf(
    BuildContext context,
    GroupAccountingReport report, {
    UserProfile? userProfile,
  }) async {
    final pdfBytes = await generateGroupReportPdf(report, userProfile: userProfile);
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'تقرير_مجموعة_${report.group.name}.pdf',
    );
  }

  @override
  Future<void> shareMemberReportPdf(
    BuildContext context,
    MemberAccountingReport report, {
    UserProfile? userProfile,
  }) async {
    final pdfBytes = await generateMemberReportPdf(report, userProfile: userProfile);
    final scopeName = report.specificGroupName != null
        ? '_${report.specificGroupName}'
        : '';
    await Printing.sharePdf(
      bytes: pdfBytes,
      filename: 'تقرير_حساب_${report.memberName}$scopeName.pdf',
    );
  }

  // --- UI PDF Building Blocks ---

  pw.Widget _buildPdfHeader({
    required String title,
    required String subtitle,
    required String dateStr,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 12),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: _borderColor, width: 1.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                children: [
                  pw.Container(
                    width: 24,
                    height: 24,
                    decoration: pw.BoxDecoration(
                      color: _primaryEmerald,
                      borderRadius: pw.BorderRadius.circular(6),
                    ),
                    alignment: pw.Alignment.center,
                    child: pw.Text(
                      'ح',
                      style: pw.TextStyle(
                        font: fontBold,
                        color: _surfaceWhite,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Text(
                    'تطبيق حِسْبَتَك | HISBATAK',
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 15,
                      color: _primaryDark,
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'المنظومة المالية الذكية لتقسيم المصاريف وإدارة الديون',
                style: pw.TextStyle(
                  font: fontRegular,
                  fontSize: 8.5,
                  color: _textMuted,
                ),
              ),
            ],
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: pw.BoxDecoration(
                  color: _primaryDark,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Text(
                  title,
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 11,
                    color: _surfaceWhite,
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                subtitle,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 10,
                  color: _primaryDark,
                ),
              ),
              pw.Text(
                'تاريخ الاستخراج: $dateStr',
                style: pw.TextStyle(
                  font: fontRegular,
                  fontSize: 8,
                  color: _textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPdfFooter({
    required pw.Context context,
    required pw.Font fontRegular,
  }) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 12),
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _borderColor, width: 1)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'تم استخراج هذا التقرير المحاسبي تلقائياً عبر تطبيق حِسْبَتَك (Hisbatak)',
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 8,
              color: _textMuted,
            ),
          ),
          pw.Text(
            'صفحة ${context.pageNumber} من ${context.pagesCount}',
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 8,
              color: _textMuted,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildInfoBanner({
    required pw.Font fontBold,
    required pw.Font fontRegular,
    required List<_InfoItem> items,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: pw.BoxDecoration(
        color: _bgLight,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: items.map((item) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                item.label,
                style: pw.TextStyle(
                  font: fontRegular,
                  fontSize: 8.5,
                  color: _textMuted,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                item.value,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 10,
                  color: _textPrimary,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  pw.Widget _buildMetricCard({
    required String title,
    required String value,
    required PdfColor bgColor,
    required PdfColor textColor,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              font: fontRegular,
              fontSize: 8,
              color: _textMuted,
            ),
            maxLines: 1,
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              font: fontBold,
              fontSize: 11,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildMembersTable({
    required List<GroupMemberEntity> members,
    required String currency,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    final headers = ['م', 'اسم العضو', 'الموقف المالي', 'الرصيد الصافي', 'آخر نشاط'];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: List.generate(members.length, (index) {
        final m = members[index];
        final owes = m.owesUser;
        final userOwes = m.userOwes;

        final statusText = owes
            ? 'يَدين لك'
            : (userOwes ? 'أنت مدين له' : 'متعادل');

        final balanceText = m.isBalanced
            ? '0 $currency'
            : Formatters.formatSignedCurrency(m.balance, currencySymbol: currency);

        return [
          '${index + 1}',
          m.name,
          statusText,
          balanceText,
          m.lastActivity ?? m.note ?? '-',
        ];
      }),
      border: pw.TableBorder.all(color: _borderColor, width: 0.5),
      headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: _surfaceWhite),
      headerDecoration: pw.BoxDecoration(color: _secondarySlate),
      cellStyle: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: _textPrimary),
      cellAlignment: pw.Alignment.centerRight,
      headerAlignment: pw.Alignment.centerRight,
      rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
      oddRowDecoration: pw.BoxDecoration(color: _bgLight),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }

  pw.Widget _buildGroupExpensesTable({
    required List<GroupExpense> expenses,
    required String currency,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    final headers = ['التاريخ', 'بيان المصروف', 'الفئة', 'دُفع بواسطة', 'القيمة الإجمالية'];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: expenses.map((exp) {
        final date = DateFormat('yyyy/MM/dd', 'en_US').format(exp.dateTime);
        final payer = exp.payerId == 'user_me' ? 'أنت' : exp.payerName;
        final amount = Formatters.formatCurrency(exp.totalAmount, currencySymbol: currency);

        return [
          date,
          exp.title,
          exp.category,
          payer,
          amount,
        ];
      }).toList(),
      border: pw.TableBorder.all(color: _borderColor, width: 0.5),
      headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: _surfaceWhite),
      headerDecoration: pw.BoxDecoration(color: _secondarySlate),
      cellStyle: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: _textPrimary),
      cellAlignment: pw.Alignment.centerRight,
      headerAlignment: pw.Alignment.centerRight,
      rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
      oddRowDecoration: pw.BoxDecoration(color: _bgLight),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }

  pw.Widget _buildSettlementsTable({
    required List<GroupSettlementItem> settlements,
    required String currency,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    final headers = ['التاريخ', 'العضو', 'المبلغ المسدد', 'البيان'];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: settlements.map((stl) {
        final date = DateFormat('yyyy/MM/dd - hh:mm a', 'en_US')
            .format(stl.dateTime)
            .replaceAll('AM', 'ص')
            .replaceAll('PM', 'م');
        final amount = Formatters.formatCurrency(stl.amount.abs(), currencySymbol: currency);
        final desc = stl.amount > 0 ? 'سداد من العضو للمستخدم' : 'سداد من المستخدم للعضو';

        return [
          date,
          stl.memberName,
          amount,
          desc,
        ];
      }).toList(),
      border: pw.TableBorder.all(color: _borderColor, width: 0.5),
      headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: _surfaceWhite),
      headerDecoration: pw.BoxDecoration(color: _primaryDark),
      cellStyle: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: _textPrimary),
      cellAlignment: pw.Alignment.centerRight,
      headerAlignment: pw.Alignment.centerRight,
      rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
      oddRowDecoration: pw.BoxDecoration(color: _bgLight),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }

  pw.Widget _buildMemberGroupsChips({
    required List<MemberGroupMembership> memberships,
    required String currency,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    return pw.Wrap(
      spacing: 8,
      runSpacing: 8,
      children: memberships.map((m) {
        final isOwed = m.owesUser;
        final owes = m.userOwes;
        final balanceStr = m.isBalanced
            ? '0 $currency'
            : Formatters.formatSignedCurrency(m.balance, currencySymbol: currency);

        return pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: pw.BoxDecoration(
            color: _bgLight,
            borderRadius: pw.BorderRadius.circular(6),
            border: pw.Border.all(color: _borderColor),
          ),
          child: pw.Row(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              pw.Text(
                '${m.groupName}: ',
                style: pw.TextStyle(font: fontBold, fontSize: 9, color: _textPrimary),
              ),
              pw.Text(
                balanceStr,
                style: pw.TextStyle(
                  font: fontBold,
                  fontSize: 9,
                  color: isOwed ? _incomeGreen : (owes ? _expenseRed : _textMuted),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  pw.Widget _buildMemberLedgerTable({
    required List<MemberLedgerEntry> entries,
    required String currency,
    required double totalDebit,
    required double totalCredit,
    required double netBalance,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    final headers = [
      'التاريخ',
      'البيان والتفاصيل',
      'المجموعة',
      'مدين (+)',
      'دائن (-)',
      'الرصيد التراكمي',
    ];

    final dataRows = entries.map((e) {
      final date = DateFormat('yyyy/MM/dd', 'en_US').format(e.dateTime);
      final debitStr = e.debit > 0
          ? Formatters.formatCurrency(e.debit, currencySymbol: currency)
          : '-';
      final creditStr = e.credit > 0
          ? Formatters.formatCurrency(e.credit, currencySymbol: currency)
          : '-';
      final runBalanceStr =
          Formatters.formatSignedCurrency(e.runningBalance, currencySymbol: currency);

      return [
        date,
        e.title,
        e.groupName,
        debitStr,
        creditStr,
        runBalanceStr,
      ];
    }).toList();

    // Summary row
    final summaryRow = [
      'الإجمالي',
      'إجمالي الحركات المحاسبية',
      '-',
      Formatters.formatCurrency(totalDebit, currencySymbol: currency),
      Formatters.formatCurrency(totalCredit, currencySymbol: currency),
      Formatters.formatSignedCurrency(netBalance, currencySymbol: currency),
    ];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: [...dataRows, summaryRow],
      border: pw.TableBorder.all(color: _borderColor, width: 0.5),
      headerStyle: pw.TextStyle(font: fontBold, fontSize: 9, color: _surfaceWhite),
      headerDecoration: pw.BoxDecoration(color: _primaryDark),
      cellStyle: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: _textPrimary),
      cellAlignment: pw.Alignment.centerRight,
      headerAlignment: pw.Alignment.centerRight,
      rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
      oddRowDecoration: pw.BoxDecoration(color: _bgLight),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    );
  }

  pw.Widget _buildSettlementNoticeBox({
    required MemberAccountingReport report,
    required String currency,
    required pw.Font fontBold,
    required pw.Font fontRegular,
  }) {
    String message;
    PdfColor boxBg;
    PdfColor textColor;

    if (report.isBalanced) {
      message =
          'إفادة تسوية: الحساب بين الطرفين متعادل تماماً ولا توجد أي مبالغ مستحقة أو معلقة حتى تاريخ صدور هذا التقرير.';
      boxBg = _badgeNeutralBg;
      textColor = _textPrimary;
    } else if (report.owesUser) {
      message =
          'إفادة مديونية: العضو (${report.memberName}) يَدين للمستخدم بمبلغ إجمالي وقدره: ${Formatters.formatCurrency(report.netBalance, currencySymbol: currency)}.';
      boxBg = _badgeGreenBg;
      textColor = _incomeGreen;
    } else {
      message =
          'إفادة دائنية: المستخدم مدين للعضو (${report.memberName}) بمبلغ إجمالي وقدره: ${Formatters.formatCurrency(report.netBalance.abs(), currencySymbol: currency)}.';
      boxBg = _badgeRedBg;
      textColor = _expenseRed;
    }

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: boxBg,
        borderRadius: pw.BorderRadius.circular(8),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              message,
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 9.5,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSignatureBox({
    required pw.Font fontBold,
    required pw.Font fontRegular,
    String? firstParty,
    String? secondParty,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'توقيع الطرف الأول (${firstParty ?? 'المحاسب المسؤول'}):',
              style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: _textMuted),
            ),
            pw.SizedBox(height: 24),
            pw.Container(
              width: 140,
              decoration: pw.BoxDecoration(
                border: pw.Border(top: pw.BorderSide(color: _borderColor, width: 1)),
              ),
            ),
          ],
        ),
        if (secondParty != null)
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'توقيع الطرف الثاني ($secondParty):',
                style: pw.TextStyle(font: fontRegular, fontSize: 8.5, color: _textMuted),
              ),
              pw.SizedBox(height: 24),
              pw.Container(
                width: 140,
                decoration: pw.BoxDecoration(
                  border: pw.Border(top: pw.BorderSide(color: _borderColor, width: 1)),
                ),
              ),
            ],
          ),
      ],
    );
  }

  String _translateGroupType(String type) {
    switch (type) {
      case 'work':
        return 'عمل';
      case 'home':
        return 'سكن ومنزل';
      case 'trip':
        return 'رحلة وسفر';
      default:
        return 'أخرى';
    }
  }
}

class _InfoItem {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);
}
