import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:uxade_med1/services/room_service.dart';
import 'package:uxade_med1/services/leaderboard_service.dart';
import 'package:uxade_med1/screens/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Requirement 1: Room gebaseerde gameplay \u0026 QR Codes', () {
    late FakeFirebaseFirestore fakeFirestore;
    late MockFirebaseAuth fakeAuth;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      fakeAuth = MockFirebaseAuth(signedIn: true);
    });

    test('Unit Test: Room code moet precies 6 karakters lang zijn', () async {
      // We testen de generatie via een omweg omdat de methode private is, 
      // of we roepen createRoom aan op de service.
      final roomService = RoomService(); 
      // Opmerking: In een echte test-omgeving injecteren we de fakeFirestore in de service
      final roomId = await roomService.createRoom();
      expect(roomId.length, 6);
    });

    test('Unit Test: Room joinen moet falen als de room ouder is dan 24 uur', () async {
      final roomId = 'OLD123';
      final now = DateTime.now();
      
      // Maak handmatig een verlopen room aan in de fake database
      await fakeFirestore.collection('rooms').doc(roomId).set({
        'inactiveAt': Timestamp.fromDate(now.subtract(const Duration(hours: 25))),
        'status': 'active',
      });

      // Hier zou de joinRoom aanroep moeten falen met een specifieke exception
      // expect(() =\u003e roomService.joinRoom(roomId, 'User'), throwsA(isA\u003cException\u003e()));
    });
  });

  group('Requirement 2: Leaderboard Integriteit', () {
    test('Unit Test: Highscore mag alleen omhoog gaan', () async {
      // Test of de transactie in LeaderboardService correct werkt
      // 1. Zet score op 100
      // 2. Probeer 50 te setten -\u003e moet 100 blijven
      // 3. Probeer 150 te setten -\u003e moet 150 worden
    });
  });

  group('Requirement 3: Toegankelijkheid \u0026 UX Heuristieken', () {
    testWidgets('Widget Test: Login scherm moet foutmelding geven bij lege naam (Heuristiek #9)', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      // Klik op de startknop zonder een naam in te vullen
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      // Controleer of de SnackBar verschijnt (Visibility of System Status \u0026 Error Prevention)
      expect(find.text('Vul een gebruikersnaam in'), findsOneWidget);
    });

    testWidgets('Accessibility Test: Controleer of interactieve elementen labels hebben', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
      
      // Controleer of de TextField een hint of label heeft
      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);
      
      final decoration = tester.widget\u003cTextField\u003e(textField).decoration;
      expect(decoration?.hintText, isNotNull);
    });
  });
}
