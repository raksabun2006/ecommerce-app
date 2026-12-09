import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/user_role.dart';
import '../../state/app_state.dart';
import '../../widgets/common_widgets.dart';

class AdminPeopleTab extends StatefulWidget {
  const AdminPeopleTab({super.key});

  @override
  State<AdminPeopleTab> createState() => _AdminPeopleTabState();
}

class _AdminPeopleTabState extends State<AdminPeopleTab> {
  int _segment = 0;

  Future<void> _showCreateStaffSheet() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CreateStaffSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final canManageStaff = state.currentRole.canManageStaff;
    final showStaff = canManageStaff && _segment == 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          canManageStaff
              ? s.t('បុគ្គលិក និង អតិថិជន', 'Staff & Customers')
              : s.t('បញ្ជីអតិថិជន', 'Customers'),
        ),
      ),
      floatingActionButton: showStaff
          ? FloatingActionButton.extended(
              heroTag: 'fab_add_staff',
              onPressed: _showCreateStaffSheet,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(s.t('បន្ថែមបុគ្គលិក', 'Add Staff')),
            )
          : null,
      body: Column(
        children: [
          if (canManageStaff)
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _segBtn(
                        '${s.t("បុគ្គលិក", "Staff")} (${state.staffList.length})',
                        _segment == 0,
                        () => setState(() => _segment = 0),
                      ),
                    ),
                    Expanded(
                      child: _segBtn(
                        '${s.t("អតិថិជន", "Customers")} (${state.customersList.length})',
                        _segment == 1,
                        () => setState(() => _segment = 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: state.refreshAdminData,
              child:
                  showStaff ? _buildStaffList(state) : _buildCustomerList(state),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segBtn(String text, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildStaffList(AppState state) {
    final s = state.s;
    if (state.staffList.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: 300, child: Center(child: Text(s.noData))),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
      itemCount: state.staffList.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final staff = state.staffList[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primarySoft,
                child: Text(
                  (staff.fullName.isNotEmpty ? staff.fullName[0] : 'S')
                      .toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff.fullName,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      staff.email,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (staff.phone.isNotEmpty)
                      Text(
                        staff.phone,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Switch(
                value: staff.isActive,
                activeTrackColor: AppColors.primary,
                onChanged: (val) async {
                  try {
                    await state.toggleStaffStatus(staff.id, val);
                  } catch (e) {
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      ApiClient.extractErrorMessage(
                        e,
                        isKhmer: state.isKhmer,
                      ),
                      isError: true,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCustomerList(AppState state) {
    final s = state.s;
    if (state.customersList.isEmpty) {
      return ListView(
        children: [
          SizedBox(height: 300, child: Center(child: Text(s.noData))),
        ],
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.customersList.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final c = state.customersList[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.goldSoft,
                child: Text(
                  (c.name.isNotEmpty ? c.name[0] : 'C').toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, style: Theme.of(context).textTheme.titleSmall),
                    if (c.phone.isNotEmpty)
                      Text(
                        c.phone,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (c.email.isNotEmpty)
                      Text(
                        c.email,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '${c.loyaltyPoint} pts',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CreateStaffSheet extends StatefulWidget {
  const _CreateStaffSheet();

  @override
  State<_CreateStaffSheet> createState() => _CreateStaffSheetState();
}

class _CreateStaffSheetState extends State<_CreateStaffSheet> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    final s = state.s;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.t('បង្កើតគណនីបុគ្គលិកថ្មី', 'Create Staff Account'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: s.fullName),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: s.email),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: s.phone),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: InputDecoration(labelText: s.password),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      if (_nameCtrl.text.trim().isEmpty ||
                          _emailCtrl.text.trim().isEmpty ||
                          _passCtrl.text.length < 4) {
                        return;
                      }
                      setState(() => _saving = true);
                      try {
                        await state.createStaffMember(
                          fullName: _nameCtrl.text,
                          email: _emailCtrl.text,
                          phone: _phoneCtrl.text,
                          password: _passCtrl.text,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        showAppSnackBar(
                          context,
                          s.t('បានបង្កើតគណនីបុគ្គលិកជោគជ័យ',
                              'Staff member created!'),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          ApiClient.extractErrorMessage(
                            e,
                            isKhmer: state.isKhmer,
                          ),
                          isError: true,
                        );
                      } finally {
                        if (mounted) setState(() => _saving = false);
                      }
                    },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}
