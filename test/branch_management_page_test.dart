import 'package:flexpos/core/providers/core_providers.dart';
import 'package:flexpos/features/tenants/data/tenant_repository.dart';
import 'package:flexpos/features/tenants/domain/business_workspace.dart';
import 'package:flexpos/features/tenants/presentation/branches/branch_management_page.dart';
import 'package:flexpos/features/tenants/presentation/tenant_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeTenantRepository extends TenantRepository {
  _FakeTenantRepository(super.client);

  String? createdBusinessId;
  String? createdBranchName;

  @override
  Future<void> createBranch({
    required String businessId,
    required String name,
    required String code,
    required String timezone,
    required String countryCode,
  }) async {
    createdBusinessId = businessId;
    createdBranchName = name.trim();
  }
}

BusinessWorkspace _workspace({
  required String id,
  required String name,
  required List<BusinessBranch> branches,
}) => BusinessWorkspace(
  businessId: id,
  businessName: name,
  businessType: 'retail',
  currencyCode: 'INR',
  timezone: 'Asia/Kolkata',
  countryCode: 'IN',
  membershipId: 'm-$id',
  roleId: 'r-$id',
  roleName: 'Owner',
  permissionCodes: const {'branches.read', 'branches.create', 'branches.update'},
  branches: branches,
  hasAllBranchAccess: true,
);

void main() {
  testWidgets('switches which business branches are shown and adds to chosen business', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'selected_business_id': 'biz-1'});
    final preferences = await SharedPreferences.getInstance();
    final client = SupabaseClient(
      'https://example.supabase.co',
      'sb_publishable_test',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(() async => client.auth.dispose());

    final repository = _FakeTenantRepository(client);
    final workspaces = [
      _workspace(
        id: 'biz-1',
        name: 'FlexPOS Retail',
        branches: const [
          BusinessBranch(
            id: 'br-1',
            businessId: 'biz-1',
            name: 'Koramangala Flagship',
            code: 'KOR',
            timezone: 'Asia/Kolkata',
          ),
        ],
      ),
      _workspace(
        id: 'biz-2',
        name: 'FlexPOS Cafe',
        branches: const [
          BusinessBranch(
            id: 'br-2',
            businessId: 'biz-2',
            name: 'Pune Roastery',
            code: 'PUN',
            timezone: 'Asia/Kolkata',
          ),
        ],
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          tenantRepositoryProvider.overrideWithValue(repository),
          workspacesProvider.overrideWith((ref) async => workspaces),
        ],
        child: const MaterialApp(home: Scaffold(body: BranchManagementPage())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Koramangala Flagship'), findsOneWidget);
    expect(find.text('Pune Roastery'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('branches-business-biz-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FlexPOS Cafe (1)').last);
    await tester.pumpAndSettle();

    expect(find.text('Pune Roastery'), findsOneWidget);
    expect(find.text('Koramangala Flagship'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('branches-business-biz-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All businesses (2)').last);
    await tester.pumpAndSettle();

    expect(find.text('Koramangala Flagship'), findsOneWidget);
    expect(find.text('Pune Roastery'), findsOneWidget);

    await tester.tap(find.text('Add branch'));
    await tester.pumpAndSettle();

    final dialogFinder = find.byType(AlertDialog);
    expect(dialogFinder, findsOneWidget);

    await tester.tap(
      find
          .descendant(
            of: dialogFinder,
            matching: find.byType(DropdownButtonFormField<String>),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('FlexPOS Cafe').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.descendant(of: dialogFinder, matching: find.byType(TextField)).at(0),
      'Baner Express',
    );
    await tester.enterText(
      find.descendant(of: dialogFinder, matching: find.byType(TextField)).at(1),
      'BAN',
    );
    await tester.tap(find.text('Save branch'));
    await tester.pumpAndSettle();

    expect(repository.createdBusinessId, 'biz-2');
    expect(repository.createdBranchName, 'Baner Express');
  });
}
