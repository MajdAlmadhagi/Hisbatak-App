import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/di/injection_container.dart';
import '../../core/services/pdf_accounting_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/accounting_report_entity.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/i_profile_repository.dart';
import '../../domain/usecases/groups/group_usecases.dart';
import 'custom_bottom_sheet.dart';
import 'hisbatak_loader.dart';

enum AccountingReportType { group, member }

/// [AccountingExportBottomSheet] provides a bottom sheet interface for exporting and printing
/// accounting PDF reports for groups and members.
///
/// SOLID Principles:
/// - Single Responsibility Principle (SRP): Coordinates user preview and triggering of accounting reports.
/// - Dependency Inversion Principle (DIP): Injects use cases and PDF service via GetIt service locator.
class AccountingExportBottomSheet extends StatefulWidget {
  final AccountingReportType reportType;
  final String? groupId;
  final String? groupName;
  final String? memberName;
  final String? initialSpecificGroupId;
  final List<MemberGroupMembership>? memberships;

  const AccountingExportBottomSheet.forGroup({
    super.key,
    required String this.groupId,
    required String this.groupName,
  })  : reportType = AccountingReportType.group,
        memberName = null,
        initialSpecificGroupId = null,
        memberships = null;

  const AccountingExportBottomSheet.forMember({
    super.key,
    required String this.memberName,
    this.initialSpecificGroupId,
    this.memberships,
  })  : reportType = AccountingReportType.member,
        groupId = null,
        groupName = null;

  /// Convenience method to show the sheet
  static Future<void> showForGroup(
    BuildContext context, {
    required String groupId,
    required String groupName,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AccountingExportBottomSheet.forGroup(
        groupId: groupId,
        groupName: groupName,
      ),
    );
  }

  /// Convenience method to show the sheet for member
  static Future<void> showForMember(
    BuildContext context, {
    required String memberName,
    String? initialSpecificGroupId,
    List<MemberGroupMembership>? memberships,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AccountingExportBottomSheet.forMember(
        memberName: memberName,
        initialSpecificGroupId: initialSpecificGroupId,
        memberships: memberships,
      ),
    );
  }

  @override
  State<AccountingExportBottomSheet> createState() =>
      _AccountingExportBottomSheetState();
}

class _AccountingExportBottomSheetState
    extends State<AccountingExportBottomSheet> {
  late final GetGroupAccountingReportUseCase _getGroupReportUseCase;
  late final GetMemberAccountingReportUseCase _getMemberReportUseCase;
  late final IPdfAccountingService _pdfService;
  late final IProfileRepository _profileRepository;

  bool _isLoading = true;
  bool _isExporting = false;
  String? _errorMessage;

  GroupAccountingReport? _groupReport;
  MemberAccountingReport? _memberReport;
  UserProfile? _userProfile;

  String? _selectedMemberGroupId;

  @override
  void initState() {
    super.initState();
    _getGroupReportUseCase = sl<GetGroupAccountingReportUseCase>();
    _getMemberReportUseCase = sl<GetMemberAccountingReportUseCase>();
    _pdfService = sl<IPdfAccountingService>();
    _profileRepository = sl<IProfileRepository>();

    _selectedMemberGroupId = widget.initialSpecificGroupId;
    _fetchReportData();
  }

  Future<void> _fetchReportData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _userProfile = await _profileRepository.getUserProfile();

      if (widget.reportType == AccountingReportType.group) {
        final report = await _getGroupReportUseCase(widget.groupId!);
        if (mounted) {
          setState(() {
            _groupReport = report;
            _isLoading = false;
          });
        }
      } else {
        final report = await _getMemberReportUseCase(
          memberName: widget.memberName!,
          groupId: _selectedMemberGroupId,
        );
        if (mounted) {
          setState(() {
            _memberReport = report;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handlePreviewOrPrint() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      if (widget.reportType == AccountingReportType.group &&
          _groupReport != null) {
        await _pdfService.previewOrPrintGroupReport(
          context,
          _groupReport!,
          userProfile: _userProfile,
        );
      } else if (widget.reportType == AccountingReportType.member &&
          _memberReport != null) {
        await _pdfService.previewOrPrintMemberReport(
          context,
          _memberReport!,
          userProfile: _userProfile,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر إنشاء التقرير: $e'),
            backgroundColor: AppColors.expense,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _handleSharePdf() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);

    try {
      if (widget.reportType == AccountingReportType.group &&
          _groupReport != null) {
        await _pdfService.shareGroupReportPdf(
          context,
          _groupReport!,
          userProfile: _userProfile,
        );
      } else if (widget.reportType == AccountingReportType.member &&
          _memberReport != null) {
        await _pdfService.shareMemberReportPdf(
          context,
          _memberReport!,
          userProfile: _userProfile,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر مشاركة التقرير: $e'),
            backgroundColor: AppColors.expense,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final isGroup = widget.reportType == AccountingReportType.group;
    final title = isGroup
        ? 'تصدير تقرير المجموعة'
        : 'كشف حساب العضو (${widget.memberName})';
    final subtitle = isGroup
        ? widget.groupName ?? 'تقرير محاسبي معتمد'
        : 'كشف حساب مالي تفصيلي وموقف التسوية';

    return CustomBottomSheet(
      title: title,
      subtitle: subtitle,
      icon: Iconsax.document_download,
      iconColor: isDark ? AppColors.mintContainer : AppColors.primary,
      iconBackgroundColor: isDark
          ? AppColors.emerald.withValues(alpha: 0.2)
          : AppColors.mintFixed,
      footer: _buildFooter(context),
      child: _isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: HisbatakLoader()),
            )
          : _errorMessage != null
              ? _buildErrorView()
              : _buildReportPreviewContent(context),
    );
  }

  Widget _buildErrorView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Icon(Iconsax.warning_2, color: AppColors.expense, size: 40),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'حدث خطأ أثناء إعداد التقرير',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: context.appTextPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _fetchReportData,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('إعادة المحاولة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportPreviewContent(BuildContext context) {
    if (widget.reportType == AccountingReportType.group) {
      return _buildGroupPreview(context);
    } else {
      return _buildMemberPreview(context);
    }
  }

  Widget _buildGroupPreview(BuildContext context) {
    final report = _groupReport!;
    final currency = _userProfile?.currencySymbol ?? 'ر.س';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary Cards Grid
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'إجمالي المصروفات',
                value: Formatters.formatCurrency(report.totalExpensesAmount,
                    currencySymbol: currency),
                icon: Iconsax.receipt_item,
                color: context.appTextPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                title: 'صافي الموقف',
                value: Formatters.formatSignedCurrency(
                    report.debtSummary.netPosition,
                    currencySymbol: currency),
                icon: Iconsax.wallet_3,
                color: report.owesUser
                    ? AppColors.income
                    : (report.userOwes ? AppColors.expense : context.appTextSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Quick Stats Row
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.appSurfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.appBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatPill('الأعضاء', '${report.members.length} عضو'),
              _buildStatPill('الفواتير', '${report.totalExpensesCount} فاتورة'),
              _buildStatPill('التسويات', '${report.settlements.length} تسوية'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Text(
          'ما يحتويه تقرير PDF:',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: context.appTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        _buildFeatureRow(Iconsax.profile_2user, 'جدول أرصدة الأعضاء وحالة مديونية كل عضو'),
        _buildFeatureRow(Iconsax.note_text, 'كشف تفصيلي بكافة مصروفات وفواتير المجموعة وطريقة التوزيع'),
        _buildFeatureRow(Iconsax.money_change, 'سجل التسويات والمدفوعات البينية المسجلة'),
        _buildFeatureRow(Iconsax.verify, 'تقرير منسق وموقع جاهز للطباعة والمشاركة الرسمية'),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildMemberPreview(BuildContext context) {
    final report = _memberReport!;
    final currency = _userProfile?.currencySymbol ?? 'ر.س';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Scope Selector if member has multiple groups
        if (widget.memberships != null && widget.memberships!.length > 1) ...[
          Text(
            'نطاق الكشف:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: context.appTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildScopeChip(
                  label: 'جميع المجموعات',
                  isSelected: _selectedMemberGroupId == null,
                  onTap: () {
                    if (_selectedMemberGroupId != null) {
                      setState(() => _selectedMemberGroupId = null);
                      _fetchReportData();
                    }
                  },
                ),
                ...widget.memberships!.map((m) {
                  final isSelected = _selectedMemberGroupId == m.groupId;
                  return _buildScopeChip(
                    label: m.groupName,
                    isSelected: isSelected,
                    onTap: () {
                      if (_selectedMemberGroupId != m.groupId) {
                        setState(() => _selectedMemberGroupId = m.groupId);
                        _fetchReportData();
                      }
                    },
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Metric Tiles
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                title: 'إجمالي المدين (لك)',
                value: Formatters.formatCurrency(report.totalDebit,
                    currencySymbol: currency),
                icon: Iconsax.arrow_down,
                color: AppColors.income,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildMetricTile(
                title: 'إجمالي الدائن (عليك)',
                value: Formatters.formatCurrency(report.totalCredit,
                    currencySymbol: currency),
                icon: Iconsax.arrow_up_3,
                color: AppColors.expense,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: report.owesUser
                ? (context.isDarkMode
                    ? AppColors.emerald.withValues(alpha: 0.18)
                    : AppColors.mintFixed)
                : (report.userOwes
                    ? (context.isDarkMode
                        ? AppColors.expense.withValues(alpha: 0.18)
                        : const Color(0xFFFFE4E6))
                    : context.appSurfaceVariant),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: report.owesUser
                  ? AppColors.emerald.withValues(alpha: 0.4)
                  : (report.userOwes
                      ? AppColors.expense.withValues(alpha: 0.4)
                      : context.appBorder),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'الرصيد الصافي النهائي:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: context.appTextPrimary,
                ),
              ),
              Text(
                report.isBalanced
                    ? '0 $currency (متعادل)'
                    : Formatters.formatSignedCurrency(report.netBalance,
                        currencySymbol: currency),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: report.owesUser
                      ? AppColors.income
                      : (report.userOwes ? AppColors.expense : context.appTextPrimary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Text(
          'محتويات كشف الحساب (PDF):',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: context.appTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        _buildFeatureRow(
          Iconsax.receipt_2,
          'دفتر أستاذ كامل بالحركات والمدين والدائن والرصيد التراكمي (${report.ledgerEntries.length} حركات)',
        ),
        _buildFeatureRow(
          Iconsax.money_change,
          'إجمالي المبالغ المسددة (${Formatters.formatCurrency(report.totalSettled, currencySymbol: currency)})',
        ),
        _buildFeatureRow(
          Iconsax.verify,
          'إفادة مديونية / تسوية رسمية مع خانة توقيع الطرفين',
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.appCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.appBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: context.appTextSecondary),
              const SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: context.appTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: context.appTextSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: context.appTextPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildScopeChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final isDark = context.isDarkMode;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.emerald : AppColors.primary)
              : context.appSurfaceVariant,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.emerald : AppColors.primary)
                : context.appBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : context.appTextPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppColors.income),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                color: context.appTextSecondary,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final isDark = context.isDarkMode;
    return Row(
      children: [
        // Print / Preview Button
        Expanded(
          flex: 3,
          child: ElevatedButton.icon(
            onPressed: (_isLoading || _errorMessage != null || _isExporting)
                ? null
                : _handlePreviewOrPrint,
            icon: _isExporting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Iconsax.printer, size: 18),
            label: Text(
              _isExporting ? 'جاري التجهيز...' : 'معاينة وطباعة (PDF)',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppColors.emerald : AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Share Button
        Expanded(
          flex: 2,
          child: OutlinedButton.icon(
            onPressed: (_isLoading || _errorMessage != null || _isExporting)
                ? null
                : _handleSharePdf,
            icon: const Icon(Iconsax.share, size: 16),
            label: const Text(
              'مشاركة',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.appTextPrimary,
              side: BorderSide(color: context.appBorder),
              backgroundColor: context.appSurfaceVariant,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
