import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisbatak_app/core/services/pdf_accounting_service.dart';
import 'package:hisbatak_app/domain/entities/accounting_report_entity.dart';
import 'package:hisbatak_app/domain/entities/expense_split_entity.dart';
import 'package:hisbatak_app/domain/entities/group_entity.dart';
import 'package:hisbatak_app/domain/entities/user_profile.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PdfAccountingService pdfService;

  setUp(() {
    pdfService = PdfAccountingService();
  });

  group('Accounting Report Domain Entities Tests', () {
    test('GroupAccountingReport calculates balances and status correctly', () {
      final group = GroupEntity(
        id: 'grp_1',
        name: 'رحلة أبها',
        type: 'trip',
        iconName: 'routing',
        memberCount: 3,
        createdAt: DateTime(2026, 10, 1),
      );

      final members = [
        const GroupMemberEntity(
          id: 'mbr_1',
          groupId: 'grp_1',
          name: 'محمد العتيبي',
          balance: 150.0,
        ),
        const GroupMemberEntity(
          id: 'mbr_2',
          groupId: 'grp_1',
          name: 'سارة أحمد',
          balance: -50.0,
        ),
      ];

      const debtSummary = DebtSummary(
        totalOwedToUser: 150.0,
        personsOwingUser: 1,
        totalUserOwes: 50.0,
        personsUserOwes: 1,
        netPosition: 100.0,
      );

      final report = GroupAccountingReport(
        group: group,
        members: members,
        expenses: const [],
        settlements: const [],
        debtSummary: debtSummary,
        totalExpensesAmount: 1200.0,
        totalExpensesCount: 4,
        userPaidTotal: 800.0,
        othersPaidTotal: 400.0,
        generatedAt: DateTime.now(),
      );

      expect(report.owesUser, isTrue);
      expect(report.userOwes, isFalse);
      expect(report.isBalanced, isFalse);
      expect(report.totalExpensesAmount, 1200.0);
    });

    test('MemberAccountingReport tracks running balance and settlements correctly', () {
      final now = DateTime.now();

      final ledgerEntries = [
        MemberLedgerEntry(
          id: 'exp_1',
          dateTime: now.subtract(const Duration(days: 2)),
          title: 'عشاء شامي',
          category: 'مطاعم',
          groupName: 'سكن الشباب',
          payerName: 'أنت',
          isUserPayer: true,
          totalExpenseAmount: 200.0,
          memberShare: 100.0,
          debit: 100.0,
          credit: 0.0,
          runningBalance: 100.0,
          isSettlement: false,
        ),
        MemberLedgerEntry(
          id: 'exp_2',
          dateTime: now.subtract(const Duration(days: 1)),
          title: 'مقاضي السوبرماركت',
          category: 'بقالة',
          groupName: 'سكن الشباب',
          payerName: 'خالد السالم',
          isUserPayer: false,
          totalExpenseAmount: 80.0,
          memberShare: 40.0,
          debit: 0.0,
          credit: 40.0,
          runningBalance: 60.0,
          isSettlement: false,
        ),
        MemberLedgerEntry(
          id: 'stl_1',
          dateTime: now,
          title: 'تسوية حساب مالي',
          category: 'تسوية',
          groupName: 'سكن الشباب',
          payerName: 'خالد السالم',
          isUserPayer: false,
          totalExpenseAmount: 60.0,
          memberShare: 60.0,
          debit: 0.0,
          credit: 60.0,
          runningBalance: 0.0,
          isSettlement: true,
        ),
      ];

      final report = MemberAccountingReport(
        memberName: 'خالد السالم',
        specificGroupName: 'سكن الشباب',
        memberships: const [
          MemberGroupMembership(
            memberId: 'mbr_khalid',
            groupId: 'grp_youth',
            groupName: 'سكن الشباب',
            groupType: 'home',
            groupIcon: 'home',
            balance: 0.0,
          )
        ],
        ledgerEntries: ledgerEntries,
        totalDebit: 100.0,
        totalCredit: 100.0,
        totalSettled: 60.0,
        netBalance: 0.0,
        generatedAt: now,
      );

      expect(report.isBalanced, isTrue);
      expect(report.owesUser, isFalse);
      expect(report.userOwes, isFalse);
      expect(report.ledgerEntries.length, 3);
      expect(report.ledgerEntries.last.runningBalance, 0.0);
    });
  });

  group('PdfAccountingService PDF Generation Tests', () {
    const userProfile = UserProfile(
      id: 'user_me',
      fullName: 'أحمد الشمري',
      email: 'ahmed@example.com',
      currencyCode: 'SAR',
      currencySymbol: 'ر.س',
      monthlyBudgetLimit: 5000.0,
      currentAvailable: 3500.0,
      biometricEnabled: false,
      isDarkMode: false,
      isConfigured: true,
    );

    test('generateGroupReportPdf returns valid PDF binary data', () async {
      final group = GroupEntity(
        id: 'grp_test',
        name: 'رحلة أبها',
        type: 'trip',
        iconName: 'routing',
        memberCount: 2,
        createdAt: DateTime(2026, 10, 1),
      );

      final members = [
        const GroupMemberEntity(
          id: 'mbr_1',
          groupId: 'grp_test',
          name: 'سعد العلي',
          balance: 240.0,
          lastActivity: 'اليوم',
        ),
      ];

      final expenses = [
        GroupExpense(
          id: 'exp_1',
          groupId: 'grp_test',
          title: 'تأجير سيارة',
          totalAmount: 480.0,
          payerId: 'user_me',
          payerName: 'أنت',
          category: 'نقل ومواصلات',
          splitMethod: SplitMethod.equal,
          splits: const [
            ParticipantSplit(
              memberId: 'user_me',
              memberName: 'أنت',
              amount: 240.0,
              percentage: 50.0,
              isPayer: true,
            ),
            ParticipantSplit(
              memberId: 'mbr_1',
              memberName: 'سعد العلي',
              amount: 240.0,
              percentage: 50.0,
              isPayer: false,
            ),
          ],
          dateTime: DateTime.now(),
        ),
      ];

      final report = GroupAccountingReport(
        group: group,
        members: members,
        expenses: expenses,
        settlements: const [],
        debtSummary: const DebtSummary(
          totalOwedToUser: 240.0,
          personsOwingUser: 1,
          totalUserOwes: 0.0,
          personsUserOwes: 0,
          netPosition: 240.0,
        ),
        totalExpensesAmount: 480.0,
        totalExpensesCount: 1,
        userPaidTotal: 480.0,
        othersPaidTotal: 0.0,
        generatedAt: DateTime.now(),
      );

      final pdfBytes = await pdfService.generateGroupReportPdf(
        report,
        userProfile: userProfile,
      );

      expect(pdfBytes, isNotNull);
      expect(pdfBytes.length, greaterThan(100));
      // PDF documents always start with "%PDF-" in ASCII
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, equals('%PDF-'));
    });

    test('generateMemberReportPdf returns valid PDF binary data', () async {
      final now = DateTime.now();
      final report = MemberAccountingReport(
        memberName: 'سعد العلي',
        specificGroupName: 'رحلة أبها',
        memberships: const [
          MemberGroupMembership(
            memberId: 'mbr_1',
            groupId: 'grp_test',
            groupName: 'رحلة أبها',
            groupType: 'trip',
            groupIcon: 'routing',
            balance: 240.0,
          )
        ],
        ledgerEntries: [
          MemberLedgerEntry(
            id: 'exp_1',
            dateTime: now,
            title: 'تأجير سيارة',
            category: 'نقل ومواصلات',
            groupName: 'رحلة أبها',
            payerName: 'أنت',
            isUserPayer: true,
            totalExpenseAmount: 480.0,
            memberShare: 240.0,
            debit: 240.0,
            credit: 0.0,
            runningBalance: 240.0,
            isSettlement: false,
          ),
        ],
        totalDebit: 240.0,
        totalCredit: 0.0,
        totalSettled: 0.0,
        netBalance: 240.0,
        generatedAt: now,
      );

      final pdfBytes = await pdfService.generateMemberReportPdf(
        report,
        userProfile: userProfile,
      );

      expect(pdfBytes, isNotNull);
      expect(pdfBytes.length, greaterThan(100));
      final header = ascii.decode(pdfBytes.sublist(0, 5));
      expect(header, equals('%PDF-'));
    });
  });
}

