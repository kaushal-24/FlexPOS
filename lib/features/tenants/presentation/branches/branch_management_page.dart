import 'package:flexpos/core/security/crud_permissions.dart';
import 'package:flexpos/core/widgets/app_panel.dart';
import 'package:flexpos/core/widgets/data_list_controls.dart';
import 'package:flexpos/core/widgets/data_page_skeleton.dart';
import 'package:flexpos/core/widgets/empty_state.dart';
import 'package:flexpos/features/tenants/data/tenant_repository.dart';
import 'package:flexpos/features/tenants/domain/business_workspace.dart';
import 'package:flexpos/features/tenants/presentation/tenant_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BranchManagementPage extends ConsumerStatefulWidget {
  const BranchManagementPage({super.key});

  @override
  ConsumerState<BranchManagementPage> createState() =>
      _BranchManagementPageState();
}

class _BranchManagementPageState extends ConsumerState<BranchManagementPage> {
  static const _allBusinessesValue = '__all__';

  String? _selectedBusinessFilter;
  String? _lastGlobalBusinessId;
  String _query = '';
  String _sort = 'name';
  int _page = 0;
  final Set<String> _selected = <String>{};

  Future<void> _openEditor(
    BuildContext context,
    List<BusinessWorkspace> workspaces,
    BusinessWorkspace initialWorkspace, [
    BusinessBranch? branch,
  ]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _BranchDialog(
        workspaces: workspaces,
        initialWorkspace: initialWorkspace,
        branch: branch,
      ),
    );
    if (saved == true) ref.invalidate(workspacesProvider);
  }

  Future<void> _deleteBranch(
    BuildContext context,
    BusinessBranch branch,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete branch?'),
        content: Text(
          'Delete “${branch.name}”? It will no longer be available for new operations.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ref
          .read(tenantRepositoryProvider)
          .updateBranch(
            branchId: branch.id,
            name: branch.name,
            code: branch.code,
            timezone: branch.timezone,
            isActive: false,
          );
      _selected.remove(branch.id);
      ref.invalidate(workspacesProvider);
    } on PostgrestException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete branch: ${error.message}')),
        );
      }
    }
  }

  String _resolveBusinessFilter(
    List<BusinessWorkspace> workspaces,
    String? globalBusinessId,
  ) {
    if (_lastGlobalBusinessId != globalBusinessId) {
      _lastGlobalBusinessId = globalBusinessId;
      if (globalBusinessId != null &&
          workspaces.any((w) => w.businessId == globalBusinessId)) {
        _selectedBusinessFilter = globalBusinessId;
      }
    }

    final current = _selectedBusinessFilter;
    if (current == _allBusinessesValue && workspaces.length > 1) {
      return _allBusinessesValue;
    }
    if (current != null && workspaces.any((w) => w.businessId == current)) {
      return current;
    }
    if (globalBusinessId != null &&
        workspaces.any((w) => w.businessId == globalBusinessId)) {
      return globalBusinessId;
    }
    return workspaces.first.businessId;
  }

  @override
  Widget build(BuildContext context) {
    final workspacesAsync = ref.watch(workspacesProvider);
    final globalBusinessId = ref.watch(selectedBusinessIdProvider);

    return workspacesAsync.when(
      loading: () => const DataPageSkeleton(sectionLabel: 'branches'),
      error: (error, _) => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Branches unavailable',
        message: error.toString(),
      ),
      data: (workspaces) {
        if (workspaces.isEmpty) {
          return EmptyState(
            icon: Icons.add_business_outlined,
            title: 'Create a business first',
            message: 'Every branch belongs to a business workspace.',
            action: FilledButton(
              onPressed: () => context.go('/onboarding'),
              child: const Text('Create business'),
            ),
          );
        }

        final activeFilter = _resolveBusinessFilter(
          workspaces,
          globalBusinessId,
        );
        final isAllBusinesses = activeFilter == _allBusinessesValue;
        final scopedWorkspaces = isAllBusinesses
            ? workspaces
            : workspaces
                  .where((w) => w.businessId == activeFilter)
                  .toList();
        final creatableWorkspaces = workspaces
            .where((w) => w.canCreate('branches'))
            .toList();
        final defaultEditorWorkspace = !isAllBusinesses
            ? scopedWorkspaces.first
            : (creatableWorkspaces.where(
                    (w) => w.businessId == globalBusinessId,
                  ).firstOrNull ??
                  creatableWorkspaces.firstOrNull ??
                  workspaces.first);

        final entries = <_BranchEntry>[
          for (final workspace in scopedWorkspaces)
            for (final branch in workspace.branches)
              _BranchEntry(workspace: workspace, branch: branch),
        ];

        final filtered = entries.where((entry) {
          if (_query.isEmpty) return true;
          final haystack =
              '${entry.workspace.businessName} ${entry.branch.name} ${entry.branch.code} ${entry.branch.timezone}'
                  .toLowerCase();
          return haystack.contains(_query);
        }).toList();

        filtered.sort((a, b) {
          final comparison = a.branch.name.toLowerCase().compareTo(
            b.branch.name.toLowerCase(),
          );
          if (comparison != 0) {
            return _sort == 'name_desc' ? -comparison : comparison;
          }
          return a.workspace.businessName.toLowerCase().compareTo(
            b.workspace.businessName.toLowerCase(),
          );
        });

        final pageCount = pageCountFor(filtered.length);
        final currentPage = _page >= pageCount ? pageCount - 1 : _page;
        final visible = pageItems(filtered, currentPage);
        final totalBranches = workspaces.fold<int>(
          0,
          (sum, workspace) => sum + workspace.branches.length,
        );
        final canCreateInScope = isAllBusinesses
            ? creatableWorkspaces.isNotEmpty
            : scopedWorkspaces.first.canCreate('branches');

        final subtitleText = isAllBusinesses
            ? 'All businesses (${workspaces.length}) • $totalBranches active branch(es)'
            : '${scopedWorkspaces.first.businessName} • ${scopedWorkspaces.first.branches.length} active branch(es)';

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Branches',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      subtitleText,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: DropdownButtonFormField<String>(
                        key: ValueKey('branches-business-$activeFilter'),
                        initialValue: activeFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Business',
                          prefixIcon: Icon(Icons.business_outlined),
                        ),
                        items: [
                          if (workspaces.length > 1)
                            DropdownMenuItem<String>(
                              value: _allBusinessesValue,
                              child: Text(
                                'All businesses ($totalBranches)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          for (final workspace in workspaces)
                            DropdownMenuItem<String>(
                              value: workspace.businessId,
                              child: Text(
                                '${workspace.businessName} (${workspace.branches.length})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            _selectedBusinessFilter = value;
                            _page = 0;
                            _selected.clear();
                          });
                        },
                      ),
                    ),
                    if (canCreateInScope)
                      FilledButton.icon(
                        onPressed: () => _openEditor(
                          context,
                          creatableWorkspaces.isEmpty
                              ? workspaces
                              : creatableWorkspaces,
                          defaultEditorWorkspace,
                        ),
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: const Text('Add branch'),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            DataListControls(
              query: _query,
              onSearchChanged: (value) => setState(() {
                _query = value.trim().toLowerCase();
                _page = 0;
              }),
              searchLabel: 'Search business, branch name, code, or timezone',
              sortValue: _sort,
              sortOptions: const [
                DataListSortOption('name', 'Name A–Z'),
                DataListSortOption('name_desc', 'Name Z–A'),
              ],
              onSortChanged: (value) => setState(() {
                _sort = value;
                _page = 0;
              }),
              page: currentPage,
              pageCount: pageCount,
              totalCount: filtered.length,
              onPageChanged: (value) => setState(() => _page = value),
              selectedCount: _selected.length,
              allSelected:
                  visible.isNotEmpty &&
                  visible.every((entry) => _selected.contains(entry.branch.id)),
              onSelectAll: visible.isEmpty
                  ? null
                  : (value) => setState(() {
                      if (value ?? false) {
                        _selected.addAll(visible.map((entry) => entry.branch.id));
                      } else {
                        _selected.removeAll(
                          visible.map((entry) => entry.branch.id),
                        );
                      }
                    }),
              onClearSelection: () => setState(_selected.clear),
              bulkActions: [
                FilledButton.tonalIcon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: entries
                            .where((entry) => _selected.contains(entry.branch.id))
                            .map(
                              (entry) =>
                                  '${entry.workspace.businessName}\t${entry.branch.name}\t${entry.branch.code}',
                            )
                            .join('\n'),
                      ),
                    );
                    setState(_selected.clear);
                  },
                  icon: const Icon(Icons.copy_all_rounded),
                  label: const Text('Copy branches'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (visible.isEmpty)
              const EmptyState(
                icon: Icons.store_mall_directory_outlined,
                title: 'No branches match',
                message: 'Try another business filter or search query.',
              )
            else
              for (final entry in visible) ...[
                Builder(
                  builder: (context) {
                    final workspace = entry.workspace;
                    final branch = entry.branch;
                    final canUpdate = workspace.canUpdate('branches');
                    final canDelete = workspace.canDelete('branches');
                    final canManage = canUpdate || canDelete;

                    return AppPanel(
                      onTap: canUpdate
                          ? () => _openEditor(
                              context,
                              workspaces,
                              workspace,
                              branch,
                            )
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Checkbox(
                                value: _selected.contains(branch.id),
                                onChanged: (value) => setState(() {
                                  if (value ?? false) {
                                    _selected.add(branch.id);
                                  } else {
                                    _selected.remove(branch.id);
                                  }
                                }),
                              ),
                              const CircleAvatar(
                                child: Icon(Icons.store_outlined),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      branch.name,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${workspace.businessName} • ${branch.code} • ${branch.timezone}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (canManage) ...[
                            const Divider(height: 20),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (canUpdate)
                                  OutlinedButton.icon(
                                    onPressed: () => _openEditor(
                                      context,
                                      workspaces,
                                      workspace,
                                      branch,
                                    ),
                                    icon: const Icon(Icons.edit_outlined),
                                    label: const Text('Edit branch'),
                                  ),
                                if (canDelete)
                                  TextButton.icon(
                                    onPressed: () =>
                                        _deleteBranch(context, branch),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                    ),
                                    label: const Text('Delete'),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
              ],
          ],
        );
      },
    );
  }
}

class _BranchEntry {
  const _BranchEntry({required this.workspace, required this.branch});

  final BusinessWorkspace workspace;
  final BusinessBranch branch;
}

class _BranchDialog extends ConsumerStatefulWidget {
  const _BranchDialog({
    required this.workspaces,
    required this.initialWorkspace,
    this.branch,
  });

  final List<BusinessWorkspace> workspaces;
  final BusinessWorkspace initialWorkspace;
  final BusinessBranch? branch;

  @override
  ConsumerState<_BranchDialog> createState() => _BranchDialogState();
}

class _BranchDialogState extends ConsumerState<_BranchDialog> {
  late final TextEditingController _name;
  late final TextEditingController _code;
  late String _selectedBusinessId;
  late String _timezone;
  bool _active = true;
  bool _saving = false;

  BusinessWorkspace get _selectedWorkspace =>
      widget.workspaces
          .where((w) => w.businessId == _selectedBusinessId)
          .firstOrNull ??
      widget.initialWorkspace;

  @override
  void initState() {
    super.initState();
    _selectedBusinessId = widget.initialWorkspace.businessId;
    _name = TextEditingController(text: widget.branch?.name);
    _code = TextEditingController(text: widget.branch?.code);
    _timezone = widget.branch?.timezone ?? widget.initialWorkspace.timezone;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2) return _error('Enter a branch name.');
    if (!RegExp(r'^[A-Za-z0-9-]{1,16}$').hasMatch(_code.text.trim())) {
      return _error('Use 1–16 letters, numbers, or hyphens for the code.');
    }
    setState(() => _saving = true);
    try {
      final repository = ref.read(tenantRepositoryProvider);
      final targetWorkspace = _selectedWorkspace;
      if (widget.branch == null) {
        await repository.createBranch(
          businessId: targetWorkspace.businessId,
          name: _name.text,
          code: _code.text,
          timezone: _timezone,
          countryCode: targetWorkspace.countryCode ?? 'IN',
        );
      } else {
        await repository.updateBranch(
          branchId: widget.branch!.id,
          name: _name.text,
          code: _code.text,
          timezone: _timezone,
          isActive: _active,
        );
      }
      if (mounted) Navigator.pop(context, true);
    } on PostgrestException catch (error) {
      if (mounted) _error(error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _error(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final isCreating = widget.branch == null;
    final canPickBusiness = isCreating && widget.workspaces.length > 1;
    final timezoneOptions = <String>{
      'Asia/Kolkata',
      'UTC',
      'Asia/Dubai',
      _timezone,
    }.toList();
    return AlertDialog(
      title: Text(isCreating ? 'Add branch' : 'Edit branch'),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (canPickBusiness) ...[
              DropdownButtonFormField<String>(
                initialValue: _selectedBusinessId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Business',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                items: [
                  for (final workspace in widget.workspaces)
                    DropdownMenuItem<String>(
                      value: workspace.businessId,
                      child: Text(
                        workspace.businessName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedBusinessId = value;
                    final nextTz = _selectedWorkspace.timezone;
                    if (nextTz == 'Asia/Kolkata' ||
                        nextTz == 'UTC' ||
                        nextTz == 'Asia/Dubai') {
                      _timezone = nextTz;
                    }
                  });
                },
              ),
              const SizedBox(height: 14),
            ] else ...[
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Business',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                child: Text(
                  _selectedWorkspace.businessName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Branch name'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _code,
              decoration: const InputDecoration(labelText: 'Branch code'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _timezone,
              decoration: const InputDecoration(labelText: 'Timezone'),
              items: [
                for (final tz in timezoneOptions)
                  DropdownMenuItem(
                    value: tz,
                    child: Text(
                      tz == 'Asia/Kolkata' ? 'Asia/Kolkata (IST)' : tz,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _timezone = value!),
            ),
            if (widget.branch != null)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _active,
                title: const Text('Branch active'),
                onChanged: (value) => setState(() => _active = value),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save branch'),
        ),
      ],
    );
  }
}
