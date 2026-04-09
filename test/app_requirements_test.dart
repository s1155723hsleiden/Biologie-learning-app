import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uxade_med1/services/room_service.dart';
import 'package:uxade_med1/services/leaderboard_service.dart';
import 'package:uxade_med1/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Requirement 1: Room gebaseerde gameplay & QR Codes', () {
    late FakeFirebaseFirestore fakeFirestore;
    late MockFirebaseAuth fakeAuth;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      fakeAuth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'test123'),
      );
    });

    test('Room code moet 6 karakters zijn', () async {
      final roomService = RoomService(
        firestore: fakeFirestore,
        auth: fakeAuth,
      );

      final roomId = await roomService.createRoom();

      expect(roomId.length, 6);
    });

    test('Join moet falen bij verlopen room', () async {
      final roomId = 'OLD123';
      final now = DateTime.now();

      await fakeFirestore.collection('rooms').doc(roomId).set({
        'expiresAt': Timestamp.fromDate(
          now.subtract(const Duration(hours: 3)),
        ),
        'status': 'active',
      });

      final roomService = RoomService(
        firestore: fakeFirestore,
        auth: fakeAuth,
      );

      expect(
            () => roomService.joinRoom(roomId, 'User'),
        throwsException,
      );
    });
  });



  group('UX & Accessibility', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets('Login error bij lege naam', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(find.text('Vul een gebruikersnaam in'), findsOneWidget);
    });

    testWidgets('TextField heeft hint', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      final decoration =
          tester.widget<TextField>(textField).decoration;

      expect(decoration?.hintText, isNotNull);
    });
  });
}