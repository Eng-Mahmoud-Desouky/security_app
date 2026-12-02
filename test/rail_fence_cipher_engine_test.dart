import 'package:characters/characters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security_app/domain/ciphers/rail_fence_cipher_engine.dart';
import 'package:security_app/domain/entities/brute_force_candidate.dart';
import 'package:security_app/domain/entities/cipher_process_result.dart';
import 'package:security_app/domain/entities/rail_fence_matrix.dart';

void main() {
  const RailFenceCipherEngine engine = RailFenceCipherEngine();

  group('RailFenceCipherEngine - Classic & Preserve Spaces', () {
    test('encrypts and decrypts standard English paper example (K=3)', () {
      final CipherProcessResult encrypted = engine.encrypt(
        'WEAREDISCOVERED',
        key: 3,
        preserveSpaces: true,
      );
      expect(encrypted.validationMessage, isNull);
      expect(encrypted.outputText, 'WECRERDSOEEAIVD');

      final CipherProcessResult decrypted = engine.decrypt(
        encrypted.outputText,
        key: 3,
        preserveSpaces: true,
      );
      expect(decrypted.validationMessage, isNull);
      expect(decrypted.outputText, 'WEAREDISCOVERED');
    });

    test('anchors spaces when preserveSpaces is true and includes them when false',
        () {
      const String input = 'WE ARE DISCOVERED';

      final CipherProcessResult anchoredEnc = engine.encrypt(
        input,
        key: 3,
        preserveSpaces: true,
      );
      expect(anchoredEnc.validationMessage, isNull);
      // Transposable text is 'WEAREDISCOVERED' -> 'WECRERDSOEEAIVD'
      // Spaces stay anchored at indices 2 and 6.
      expect(anchoredEnc.outputText, 'WE CRE RDSOEEAIVD');
      expect(anchoredEnc.traceSteps[2].isBypassed, isTrue);
      expect(anchoredEnc.traceSteps[2].domainLabel, 'SPACE (Bypassed)');
      expect(anchoredEnc.traceSteps[6].isBypassed, isTrue);
      expect(
        anchoredEnc.railFenceMatrix?.anchoredWhitespaceIndices,
        <int>[2, 6],
      );

      final CipherProcessResult anchoredDec = engine.decrypt(
        anchoredEnc.outputText,
        key: 3,
        preserveSpaces: true,
      );
      expect(anchoredDec.outputText, input);

      final CipherProcessResult includedEnc = engine.encrypt(
        input,
        key: 3,
        preserveSpaces: false,
      );
      expect(includedEnc.validationMessage, isNull);
      expect(includedEnc.outputText, isNot(anchoredEnc.outputText));
      expect(includedEnc.traceSteps.any((s) => s.isBypassed), isFalse);
      expect(includedEnc.railFenceMatrix?.columnCount, input.characters.length);
      expect(includedEnc.railFenceMatrix?.anchoredWhitespaceIndices, isEmpty);

      final CipherProcessResult includedDec = engine.decrypt(
        includedEnc.outputText,
        key: 3,
        preserveSpaces: false,
      );
      expect(includedDec.outputText, input);
    });
  });

  group('RailFenceCipherEngine - Multiline Whitespace Handling', () {
    test('anchors space, LF, CR, CRLF, and tab when preserveSpaces is true', () {
      const String multiline = 'AB CD\nEF\tGH\r\nIJ\rKL';

      final CipherProcessResult enc = engine.encrypt(
        multiline,
        key: 3,
        preserveSpaces: true,
      );
      expect(enc.validationMessage, isNull);
      expect(enc.railFenceMatrix?.columnCount, 12);
      expect(
        enc.railFenceMatrix?.anchoredWhitespaceIndices,
        <int>[2, 5, 8, 11, 14],
      );
      expect(enc.traceSteps[2].domainLabel, 'SPACE (Bypassed)');
      expect(enc.traceSteps[5].domainLabel, 'NEWLINE (Bypassed)');
      expect(enc.traceSteps[8].domainLabel, 'TAB (Bypassed)');
      expect(enc.traceSteps[11].domainLabel, 'NEWLINE (Bypassed)');
      expect(enc.traceSteps[14].domainLabel, 'NEWLINE (Bypassed)');

      final CipherProcessResult dec = engine.decrypt(
        enc.outputText,
        key: 3,
        preserveSpaces: true,
      );
      expect(dec.outputText, multiline);
    });

    test('transposes whitespace graphemes when preserveSpaces is false', () {
      const String multiline = 'A B\nC\tD\r\nE';

      final CipherProcessResult enc = engine.encrypt(
        multiline,
        key: 3,
        preserveSpaces: false,
      );
      expect(enc.validationMessage, isNull);
      expect(enc.traceSteps.any((s) => s.isBypassed), isFalse);
      expect(enc.railFenceMatrix?.anchoredWhitespaceIndices, isEmpty);
      expect(
        enc.railFenceMatrix?.columnCount,
        multiline.characters.length,
      );

      final CipherProcessResult dec = engine.decrypt(
        enc.outputText,
        key: 3,
        preserveSpaces: false,
      );
      expect(dec.outputText, multiline);
    });
  });

  group('RailFenceCipherEngine - Grapheme-Safe Unicode & Round-Trips', () {
    test('preserves Arabic, diacritics, mixed RTL/LTR, and multi-codepoint emojis',
        () {
      const List<String> samples = <String>[
        'مرحبا بالعالم',
        'مَرْحَبًا بِكُمْ',
        'Hello مرحبا 2026',
        '❤️🛡️🔥🚀✨🎉',
        'A❤️ B🛡️ C🎉!',
      ];

      for (final String sample in samples) {
        for (final bool preserveSpaces in <bool>[true, false]) {
          final int transposableLen =
              RailFenceCipherEngine.countTransposableGraphemes(
            sample,
            preserveSpaces: preserveSpaces,
          );
          for (final int k in <int>[2, 3, 4, 5, 6]) {
            if (k >= transposableLen) continue;
            final CipherProcessResult enc = engine.encrypt(
              sample,
              key: k,
              preserveSpaces: preserveSpaces,
            );
            expect(enc.validationMessage, isNull);
            expect(
              enc.outputText.characters.toList()..sort(),
              equals(sample.characters.toList()..sort()),
              reason: 'Grapheme set must stay intact for "$sample" (K=$k)',
            );

            final CipherProcessResult dec = engine.decrypt(
              enc.outputText,
              key: k,
              preserveSpaces: preserveSpaces,
            );
            expect(dec.validationMessage, isNull);
            expect(
              dec.outputText,
              sample,
              reason:
                  'Round-trip mismatch for "$sample" (K=$k, preserve=$preserveSpaces)',
            );
          }
        }
      }
    });
  });

  group('RailFenceCipherEngine - Edge Cases & Validation', () {
    test('handles empty string cleanly', () {
      final CipherProcessResult enc = engine.encrypt(
        '',
        key: 3,
        preserveSpaces: true,
      );
      expect(enc.outputText, isEmpty);
      expect(enc.traceSteps, isEmpty);
      expect(enc.validationMessage, isNull);
      expect(enc.railFenceMatrix, isNull);
    });

    test('handles K < 2 without throwing and returns input unchanged', () {
      for (final int invalidKey in <int>[1, 0, -3]) {
        final CipherProcessResult res = engine.encrypt(
          'HELLO',
          key: invalidKey,
          preserveSpaces: true,
        );
        expect(res.outputText, 'HELLO');
        expect(res.validationMessage, isNotNull);
        expect(res.railFenceMatrix, isNull);
        expect(res.traceSteps.length, 5);
        expect(res.traceSteps.every((s) => s.isBypassed), isTrue);
      }
    });

    test('handles single char, all whitespace, and K >= L gracefully', () {
      final CipherProcessResult single = engine.encrypt(
        'A',
        key: 3,
        preserveSpaces: true,
      );
      expect(single.outputText, 'A');
      expect(single.validationMessage, isNotNull);
      expect(single.railFenceMatrix, isNull);

      final CipherProcessResult onlyWs = engine.encrypt(
        ' \n\t ',
        key: 3,
        preserveSpaces: true,
      );
      expect(onlyWs.outputText, ' \n\t ');
      expect(onlyWs.validationMessage, isNotNull);
      expect(onlyWs.railFenceMatrix, isNull);
      expect(onlyWs.traceSteps.every((s) => s.isBypassed), isTrue);

      final CipherProcessResult equalLen = engine.encrypt(
        'HELLO',
        key: 5,
        preserveSpaces: true,
      );
      expect(equalLen.outputText, 'HELLO');
      expect(equalLen.validationMessage, isNotNull);
      expect(equalLen.railFenceMatrix, isNull);

      final CipherProcessResult twoChars = engine.encrypt(
        'AB',
        key: 2,
        preserveSpaces: true,
      );
      expect(twoChars.outputText, 'AB');
      expect(twoChars.validationMessage, isNotNull);

      // Boundary valid case: K = 2, L = 3
      final CipherProcessResult boundaryValid = engine.encrypt(
        'ABC',
        key: 2,
        preserveSpaces: true,
      );
      expect(boundaryValid.validationMessage, isNull);
      expect(boundaryValid.outputText, 'ACB');
      expect(
        engine
            .decrypt(boundaryValid.outputText, key: 2, preserveSpaces: true)
            .outputText,
        'ABC',
      );
    });
  });

  group('RailFenceCipherEngine - Trace & Matrix Structure', () {
    test('populates exact trace formulas and RailFenceMatrix coordinates', () {
      final CipherProcessResult enc = engine.encrypt(
        'HELLO',
        key: 3,
        preserveSpaces: true,
      );
      // H(0)->R0->Out0, E(1)->R1->Out2, L(2)->R2->Out4, L(3)->R1->Out3, O(4)->R0->Out1
      expect(enc.outputText, 'HOELL');
      expect(enc.traceSteps[0].domainLabel, 'Rail 0 (K=3)');
      expect(enc.traceSteps[0].originalIndex, 0);
      expect(enc.traceSteps[0].newIndex, 0);
      expect(enc.traceSteps[0].formula, 'Col 0 -> Rail 0 -> Out 0');
      expect(enc.traceSteps[2].formula, 'Col 2 -> Rail 2 -> Out 4');

      final RailFenceMatrix? matrix = enc.railFenceMatrix;
      expect(matrix, isNotNull);
      expect(matrix!.railCount, 3);
      expect(matrix.columnCount, 5);
      expect(matrix.isEncrypt, isTrue);
      expect(matrix.cells[0], const RailFenceCell(rail: 0, column: 0, grapheme: 'H', cipherOrder: 0));
      expect(matrix.cells[1], const RailFenceCell(rail: 1, column: 1, grapheme: 'E', cipherOrder: 2));
      expect(matrix.cells[2], const RailFenceCell(rail: 2, column: 2, grapheme: 'L', cipherOrder: 4));
      expect(matrix.cells[3], const RailFenceCell(rail: 1, column: 3, grapheme: 'L', cipherOrder: 3));
      expect(matrix.cells[4], const RailFenceCell(rail: 0, column: 4, grapheme: 'O', cipherOrder: 1));

      final CipherProcessResult dec = engine.decrypt(
        'HOELL',
        key: 3,
        preserveSpaces: true,
      );
      expect(dec.outputText, 'HELLO');
      expect(dec.traceSteps[1].inputChar, 'O');
      expect(dec.traceSteps[1].formula, 'In 1 -> Rail 0 -> Col 4');
      expect(dec.railFenceMatrix?.isEncrypt, isFalse);
      expect(dec.railFenceMatrix?.cells[4].grapheme, 'O');
    });
  });

  group('RailFenceCipherEngine - Crack Mode', () {
    test('generates candidates K in [2 .. min(L - 1, 20)] and recovers plaintext',
        () {
      const String plain = 'ATTACKATDAWN';
      final String cipher =
          engine.encrypt(plain, key: 4, preserveSpaces: true).outputText;

      final List<BruteForceCandidate> candidates = engine.crack(
        cipher,
        preserveSpaces: true,
      );
      // L = 12 -> K = 2 .. 11 (10 candidates)
      expect(candidates.length, 10);
      expect(candidates.first.key, 2);
      expect(candidates.last.key, 11);

      final BruteForceCandidate match =
          candidates.firstWhere((c) => c.key == 4);
      expect(match.decryptedText, plain);
      expect(match.traceSteps.length, plain.length);
    });

    test('caps candidates at K = 20 for long inputs and handles L <= 2', () {
      final List<BruteForceCandidate> capped = engine.crack(
        'ABCDEFGHIJKLMNOPQRSTUVWXYZ1234',
        preserveSpaces: true,
      );
      expect(capped.length, 19); // K = 2..20
      expect(capped.first.key, 2);
      expect(capped.last.key, 20);

      expect(engine.crack('', preserveSpaces: true), isEmpty);
      expect(engine.crack('A', preserveSpaces: true), isEmpty);
      expect(engine.crack('AB', preserveSpaces: true), isEmpty);
      expect(engine.crack('A B', preserveSpaces: true), isEmpty);
    });
  });
}
