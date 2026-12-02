import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_app/core/alphabets/predefined_domains.dart';
import 'package:security_app/domain/ciphers/caesar_cipher_engine.dart';
import 'package:security_app/domain/ciphers/vigenere_cipher_engine.dart';
import 'package:security_app/features/cipher_workspace/presentation/widgets/rail_fence_matrix_widget.dart';
import 'package:security_app/main.dart';

void main() {
  test('All 10 predefined domains match exact SRS modulus N', () {
    expect(PredefinedDomains.domAr.modulus, 36);
    expect(PredefinedDomains.domEnUpper.modulus, 26);
    expect(PredefinedDomains.domEnLower.modulus, 26);
    expect(PredefinedDomains.domEsExt.modulus, 7);
    expect(PredefinedDomains.domRu.modulus, 33);
    expect(PredefinedDomains.domGr.modulus, 24);
    expect(PredefinedDomains.domHe.modulus, 22);
    expect(PredefinedDomains.domNum.modulus, 10);
    expect(PredefinedDomains.domSym.modulus, 32);
    expect(PredefinedDomains.domEmoji.modulus, 20);
  });

  test('CaesarCipherEngine handles multi-codepoint emojis & space toggle', () {
    const engine = CaesarCipherEngine();

    // Index 10 is ❤️, Index 18 is 🛡️ in DOM_EMOJI (N=20)
    final encryptedEmoji = engine.encrypt('❤️🛡️', key: 3, preserveSpaces: true);
    // (10 + 3) mod 20 = 13 (🎉), (18 + 3) mod 20 = 1 (😂)
    expect(encryptedEmoji.outputText, '🎉😂');
    expect(encryptedEmoji.traceSteps.first.formula, '(10 + 3) mod 20 = 13');

    // Space preserved when preserveSpaces is true
    final preservedSpace = engine.encrypt('A B', key: 1, preserveSpaces: true);
    expect(preservedSpace.outputText, 'B C');

    // Space routed to DOM_SYM index 0 when preserveSpaces is false: (0 + 3) mod 32 = 3 ('#')
    final shiftedSpace = engine.encrypt(' ', key: 3, preserveSpaces: false);
    expect(shiftedSpace.outputText, '#');
  });

  test('VigenereCipherEngine encrypts, decrypts, and traces accurately', () {
    const engine = VigenereCipherEngine();

    final encrypted = engine.encryptWithKeyword(
      'Hello World',
      keyword: 'KEY',
      preserveSpaces: true,
    );
    expect(encrypted.validationMessage, isNull);
    expect(encrypted.outputText, 'Rijvs Uyvjn');
    expect(encrypted.traceSteps[0].formula, '[K=10] (7 + 10) mod 26 = 17');
    expect(encrypted.traceSteps[1].formula, '[E=4] (4 + 4) mod 26 = 8');
    expect(encrypted.traceSteps[5].isBypassed, isTrue);
    expect(encrypted.traceSteps[5].inputChar, ' ');
    // Space must NOT increment keyStep, so 'W' uses 'Y' (k=24)
    expect(encrypted.traceSteps[6].formula, '[Y=24] (22 + 24) mod 26 = 20');

    final decrypted = engine.decryptWithKeyword(
      'Rijvs Uyvjn',
      keyword: 'KEY',
      preserveSpaces: true,
    );
    expect(decrypted.validationMessage, isNull);
    expect(decrypted.outputText, 'Hello World');
    expect(decrypted.traceSteps[0].formula, '[K=10] (17 - 10) mod 26 = 7');
  });

  test('VigenereCipherEngine ignores keyword spaces/unknowns and supports emojis',
      () {
    const engine = VigenereCipherEngine();

    // Keyword ' K ❤️ ' -> cleaned tokens: K(10), ❤️(10)
    final encrypted = engine.encryptWithKeyword(
      'A 🛡️',
      keyword: ' K ❤️ ',
      preserveSpaces: true,
    );
    expect(encrypted.outputText, 'K 👍');
    expect(encrypted.traceSteps[0].formula, '[K=10] (0 + 10) mod 26 = 10');
    expect(encrypted.traceSteps[1].isBypassed, isTrue);
    expect(encrypted.traceSteps[2].formula, '[❤️=10] (18 + 10) mod 20 = 8');

    final decrypted = engine.decryptWithKeyword(
      encrypted.outputText,
      keyword: ' K ❤️ ',
      preserveSpaces: true,
    );
    expect(decrypted.outputText, 'A 🛡️');

    // Empty/whitespace keyword returns input unchanged with validation message
    final emptyKeyResult = engine.encryptWithKeyword(
      'Hello',
      keyword: '   ',
      preserveSpaces: true,
    );
    expect(emptyKeyResult.outputText, 'Hello');
    expect(
      emptyKeyResult.validationMessage,
      VigenereCipherEngine.emptyKeywordValidationMessage,
    );
    expect(emptyKeyResult.traceSteps.every((step) => step.isBypassed), isTrue);
  });

  testWidgets('CryptoVault Studio renders dark workspace without layout errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MultiDomainCipherApp());
    expect(find.text('CryptoVault Studio'), findsOneWidget);
    expect(find.text('INPUT BUFFER'), findsOneWidget);
    expect(find.text('OUTPUT STREAM'), findsOneWidget);

    final BuildContext scaffoldContext = tester.element(find.byType(Scaffold));
    expect(Theme.of(scaffoldContext).brightness, Brightness.dark);

    final Finder navBar = find.byType(NavigationBar);
    expect(navBar, findsOneWidget);
    expect(
      find.descendant(of: navBar, matching: find.text('Caesar')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Vigenère')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Rail Fence')),
      findsOneWidget,
    );
  });

  testWidgets(
      'Switching to Vigenere disables Crack mode and switches Crack to Encrypt',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MultiDomainCipherApp());

    // Enter Crack mode in Caesar
    await tester.tap(find.widgetWithText(ChoiceChip, 'Crack'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Smart Brute-Force Bound'), findsOneWidget);

    // Switch to Vigenere Cipher via bottom NavigationBar
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Vigenère'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Multi-Domain Vigenère Cipher'), findsOneWidget);
    expect(find.text('Polyalphabetic Keyword'), findsOneWidget);
    expect(find.text('Key Stream:'), findsOneWidget);
    expect(find.textContaining('Smart Brute-Force Bound'), findsNothing);
    expect(find.text('PLAINTEXT'), findsOneWidget);

    // Verify Crack ChoiceChip is disabled in Vigenere mode
    final ChoiceChip crackChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Crack'),
    );
    expect(crackChip.onSelected, isNull);

    // Tapping disabled Crack chip keeps Encrypt mode active
    await tester.tap(find.widgetWithText(ChoiceChip, 'Crack'));
    await tester.pumpAndSettle();
    expect(find.text('PLAINTEXT'), findsOneWidget);
    expect(find.textContaining('Smart Brute-Force Bound'), findsNothing);
  });

  testWidgets(
      'Rail Fence supports independent key, Crack mode, and LTR Visual Matrix',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MultiDomainCipherApp());

    // Change Caesar key to 5
    await tester.tap(find.byTooltip('Increment Key (K + 1)'));
    await tester.tap(find.byTooltip('Increment Key (K + 1)'));
    await tester.pumpAndSettle();

    // Switch to Rail Fence via bottom NavigationBar
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Rail Fence'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rail Fence Cipher'), findsOneWidget);
    expect(find.text('Rails (K)'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    // Increment Rail Fence key to 4, then switch back to Caesar and confirm key 5 persists
    await tester.tap(find.byTooltip('Increment Rails (K + 1)'));
    await tester.pumpAndSettle();
    expect(find.text('4'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Caesar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('5'), findsOneWidget);

    // Return to Rail Fence, decrement back to 3, enter multiline text, and turn OFF Preserve Spaces
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Rail Fence'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Decrement Rails (K - 1)'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('input_buffer_field')),
      'A B\nC\tD',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Preserve Spaces & Unknowns'));
    await tester.tap(find.text('Preserve Spaces & Unknowns'));
    await tester.pumpAndSettle();

    // Switch to Trace & Matrix tab and verify RailFenceMatrixWidget + LTR + visible whitespace symbols
    await tester.ensureVisible(find.textContaining('Trace & Matrix'));
    await tester.tap(find.textContaining('Trace & Matrix'));
    await tester.pumpAndSettle();

    final matrixFinder = find.byType(RailFenceMatrixWidget);
    expect(matrixFinder, findsOneWidget);
    final Directionality matrixDirection = tester.widget<Directionality>(
      find
          .descendant(
            of: matrixFinder,
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(matrixDirection.textDirection, TextDirection.ltr);
    expect(find.text('␣'), findsWidgets);
    expect(find.text('↵'), findsWidgets);
    expect(find.text('⇥'), findsWidgets);

    // Test Crack mode in Rail Fence
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Crack'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Crack'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('Crack ('));
    await tester.tap(find.textContaining('Crack ('));
    await tester.pumpAndSettle();
    expect(find.text('Rails K = 2'), findsOneWidget);

    // Trace candidate K=2 opens Inspector with reconstructed matrix
    await tester.ensureVisible(find.text('Trace K=2'));
    await tester.tap(find.text('Trace K=2'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tracing Candidate Rails K = 2 (Zig-Zag Reconstruction)'),
      findsOneWidget,
    );
    expect(find.text('Visual Zig-Zag Matrix (Reconstructed)'), findsOneWidget);
  });

  testWidgets(
      'Mobile 360x800 layout renders all 3 ciphers with RTL/LTR text without overflow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MultiDomainCipherApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const Key('input_buffer_field')),
      'مرحبا Hello 123',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Test Crack + Inspector in Caesar on 360x800
    await tester.tap(find.widgetWithText(ChoiceChip, 'Crack'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final Finder inspectorTab = find.descendant(
      of: find.byType(TabBar),
      matching: find.textContaining('Inspector'),
    );
    await tester.ensureVisible(inspectorTab);
    await tester.tap(inspectorTab);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Switch to Vigenere on 360x800
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Vigenère'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Switch to Rail Fence + Trace & Matrix on 360x800
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Rail Fence'),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
