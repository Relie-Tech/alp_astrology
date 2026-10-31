import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alp_mobile_app/core/sync/cloud_sync_service.dart';
import 'package:alp_mobile_app/features/dashboard/presentation/widgets/alp_cloud_account_dialog.dart';

class _FakeCloudSyncService extends CloudSyncService {
  _FakeCloudSyncService() : super(null);

  bool fakeIsAuth = false;
  String fakeIdent = 'Not signed in';

  @override
  bool get isAuthenticated => fakeIsAuth;

  @override
  String get userIdentifier => fakeIdent;

  @override
  User? get currentUser => null;
}

void main() {
  testWidgets('AlpCloudAccountDialog renders luxury auth form when not authenticated', (tester) async {
    final fakeService = _FakeCloudSyncService();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AlpCloudAccountDialog.show(
                context: context,
                syncService: fakeService,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    // Open dialog
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Verify elements
    expect(find.text('Google கணக்கு & பேக்கப்'), findsOneWidget);
    expect(find.text('Gmail / Google மூலம் உள்நுழைக'), findsOneWidget);
    expect(find.text('அல்லது மின்னஞ்சல் மூலம்'), findsOneWidget);
    expect(find.text('உள்நுழைக'), findsWidgets);
    expect(find.text('புதிய கணக்கு'), findsOneWidget);

    // Switch to Register mode
    await tester.tap(find.text('புதிய கணக்கு'));
    await tester.pumpAndSettle();
    expect(find.text('ஜோதிடர் பெயர் (விருப்பத்திற்குரியது)'), findsOneWidget);
    expect(find.text('கணக்கு தொடங்குக'), findsOneWidget);
  });

  testWidgets('AlpCloudAccountDialog renders profile view when authenticated', (tester) async {
    final fakeService = _FakeCloudSyncService()
      ..fakeIsAuth = true
      ..fakeIdent = 'Guruji Astrologer';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => AlpCloudAccountDialog.show(
                context: context,
                syncService: fakeService,
              ),
              child: const Text('Open Profile'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Guruji Astrologer'), findsOneWidget);
    expect(find.text('இப்போதே ஒத்திசை'), findsOneWidget);
    expect(find.text('வெளியேறு'), findsOneWidget);
  });
}
