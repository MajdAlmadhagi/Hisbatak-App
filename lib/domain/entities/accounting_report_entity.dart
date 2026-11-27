import 'package:equatable/equatable.dart';
import 'expense_split_entity.dart';
import 'group_entity.dart';

/// [MemberLedgerEntry] represents a single transaction or settlement in an account statement.
///
/// In financial accounting:
/// - [debit]: The member owes this amount to the user (زيادة في ذمة العضو لصالح المستخدم).
/// - [credit]: The user owes this amount to the member, or the member settled their debt (نقص في ذمة العضو لصالح المستخدم).
/// - [runningBalance]: The cumulative net balance between user and member after this transaction.
class MemberLedgerEntry extends Equatable {
  final String id;
  final DateTime dateTime;
  final String title;
  final String category;
  final String groupName;
  final String? payerName;
  final bool isUserPayer;
  final double totalExpenseAmount;
  final double memberShare;
  final double debit;
  final double credit;
  final double runningBalance;
  final bool isSettlement;
  final String? note;

  const MemberLedgerEntry({
    required this.id,
    required this.dateTime,
    required this.title,
    required this.category,
    required this.groupName,
    this.payerName,
    required this.isUserPayer,
    required this.totalExpenseAmount,
    required this.memberShare,
    required this.debit,
    required this.credit,
    required this.runningBalance,
    required this.isSettlement,
    this.note,
  });

  @override
  List<Object?> get props => [
        id,
        dateTime,
        title,
        category,
        groupName,
        payerName,
        isUserPayer,
        totalExpenseAmount,
        memberShare,
        debit,
        credit,
        runningBalance,
        isSettlement,
        note,
      ];
}

/// [GroupSettlementItem] represents a settlement payment within a group.
class GroupSettlementItem extends Equatable {
  final String id;
  final String groupId;
  final String memberId;
  final String memberName;
  final double amount;
  final DateTime dateTime;

  const GroupSettlementItem({
    required this.id,
    required this.groupId,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.dateTime,
  });

  @override
  List<Object?> get props => [id, groupId, memberId, memberName, amount, dateTime];
}

/// [GroupAccountingReport] represents the complete financial status and statement for a group(between user and specific group).
class GroupAccountingReport extends Equatable {
  final GroupEntity group;
  final List<GroupMemberEntity> members;
  final List<GroupExpense> expenses;
  final List<GroupSettlementItem> settlements;
  final DebtSummary debtSummary;
  final double totalExpensesAmount;
  final int totalExpensesCount;
  final double userPaidTotal;
  final double othersPaidTotal;
  final DateTime generatedAt;

  const GroupAccountingReport({
    required this.group,
    required this.members,
    required this.expenses,
    required this.settlements,
    required this.debtSummary,
    required this.totalExpensesAmount,
    required this.totalExpensesCount,
    required this.userPaidTotal,
    required this.othersPaidTotal,
    required this.generatedAt,
  });

  bool get owesUser => debtSummary.netPosition > 0.01;
  bool get userOwes => debtSummary.netPosition < -0.01;
  bool get isBalanced => !owesUser && !userOwes;

  @override
  List<Object?> get props => [
        group,
        members,
        expenses,
        settlements,
        debtSummary,
        totalExpensesAmount,
        totalExpensesCount,
        userPaidTotal,
        othersPaidTotal,
        generatedAt,
      ];
}

/// [MemberAccountingReport] represents the statement of account between the user and a specific member.
class MemberAccountingReport extends Equatable {
  final String memberName;
  final String? avatarUrl;
  final String? specificGroupName; // null if across all shared groups
  final List<MemberGroupMembership> memberships;
  final List<MemberLedgerEntry> ledgerEntries;
  final double totalDebit; // إجمالي ما يَدين به العضو للمستخدم
  final double totalCredit; // إجمالي ما يَدين به المستخدم للعضو + التسويات المستلمة
  final double totalSettled; // إجمالي التسويات المنجزة
  final double netBalance; // > 0: member owes user, < 0: user owes member
  final DateTime generatedAt;

  const MemberAccountingReport({
    required this.memberName,
    this.avatarUrl,
    this.specificGroupName,
    required this.memberships,
    required this.ledgerEntries,
    required this.totalDebit,
    required this.totalCredit,
    required this.totalSettled,
    required this.netBalance,
    required this.generatedAt,
  });

  bool get owesUser => netBalance > 0.01;
  bool get userOwes => netBalance < -0.01;
  bool get isBalanced => !owesUser && !userOwes;

  @override
  List<Object?> get props => [
        memberName,
        avatarUrl,
        specificGroupName,
        memberships,
        ledgerEntries,
        totalDebit,
        totalCredit,
        totalSettled,
        netBalance,
        generatedAt,
      ];
}

