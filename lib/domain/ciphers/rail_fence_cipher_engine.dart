import 'dart:math' as math;
import 'package:characters/characters.dart';
import '../../core/alphabets/character_domain.dart';
import '../../core/alphabets/predefined_domains.dart';
import '../entities/brute_force_candidate.dart';
import '../entities/char_trace_step.dart';
import '../entities/cipher_process_result.dart';
import '../entities/rail_fence_matrix.dart';
import 'cipher_engine.dart';

/// Grapheme-safe Rail Fence (Zig-Zag Transposition) Cipher engine.
class RailFenceCipherEngine extends CipherEngine {
  static const int defaultRails = 3;
  static const int maxCrackRails = 20;
  static const int defaultFallbackModulus = 36;

  const RailFenceCipherEngine();

  @override
  String get id => 'rail_fence_transposition';

  @override
  String get name => 'Rail Fence Cipher';

  @override
  String get description =>
      'Zig-Zag Transposition across K rails (0 -> K-1 -> 0), read row-by-row';

  /// Returns `true` for whitespace graphemes anchored when `preserveSpaces` is ON.
  /// Includes `'\r\n'` because `package:characters` treats CRLF as one grapheme cluster.
  static bool isAnchoredWhitespace(String grapheme) {
    return grapheme == ' ' ||
        grapheme == '\n' ||
        grapheme == '\r' ||
        grapheme == '\r\n' ||
        grapheme == '\t';
  }

  /// Counts graphemes that participate in Rail Fence transposition.
  static int countTransposableGraphemes(
    String inputText, {
    required bool preserveSpaces,
  }) {
    if (inputText.isEmpty) return 0;
    int count = 0;
    for (final String grapheme in inputText.characters) {
      if (preserveSpaces && isAnchoredWhitespace(grapheme)) {
        continue;
      }
      count++;
    }
    return count;
  }

  @override
  List<CharacterDomain> detectDomains(
    String inputText, {
    required bool preserveSpaces,
  }) {
    if (inputText.isEmpty) return const [];

    final Set<String> seenIds = <String>{};
    final List<CharacterDomain> detected = <CharacterDomain>[];

    for (final String grapheme in inputText.characters) {
      final CharacterDomain? domain = PredefinedDomains.resolveDomain(
        grapheme,
        preserveSpaces: preserveSpaces,
      );
      if (domain != null && seenIds.add(domain.id)) {
        detected.add(domain);
      }
    }

    return List<CharacterDomain>.unmodifiable(detected);
  }

  @override
  int calculateMaxModulus(List<CharacterDomain> detectedDomains) {
    if (detectedDomains.isEmpty) {
      return defaultFallbackModulus;
    }
    return detectedDomains.map((d) => d.modulus).reduce(math.max);
  }

  @override
  CipherProcessResult encrypt(
    String inputText, {
    required int key,
    required bool preserveSpaces,
  }) {
    return _process(
      inputText: inputText,
      key: key,
      isEncrypt: true,
      preserveSpaces: preserveSpaces,
    );
  }

  @override
  CipherProcessResult decrypt(
    String inputText, {
    required int key,
    required bool preserveSpaces,
  }) {
    return _process(
      inputText: inputText,
      key: key,
      isEncrypt: false,
      preserveSpaces: preserveSpaces,
    );
  }

  @override
  List<BruteForceCandidate> crack(
    String inputText, {
    required bool preserveSpaces,
  }) {
    if (inputText.isEmpty) return const [];

    final int transposableLength = countTransposableGraphemes(
      inputText,
      preserveSpaces: preserveSpaces,
    );
    final int maxRail = math.min(transposableLength - 1, maxCrackRails);
    if (maxRail < 2) {
      return const [];
    }

    final List<BruteForceCandidate> candidates = <BruteForceCandidate>[];
    for (int k = 2; k <= maxRail; k++) {
      final CipherProcessResult result = decrypt(
        inputText,
        key: k,
        preserveSpaces: preserveSpaces,
      );
      candidates.add(
        BruteForceCandidate(
          key: k,
          decryptedText: result.outputText,
          traceSteps: result.traceSteps,
        ),
      );
    }

    return List<BruteForceCandidate>.unmodifiable(candidates);
  }

  static String _bypassedDomainLabel(String grapheme) {
    if (grapheme == ' ') return 'SPACE (Bypassed)';
    if (grapheme == '\n' || grapheme == '\r' || grapheme == '\r\n') {
      return 'NEWLINE (Bypassed)';
    }
    if (grapheme == '\t') return 'TAB (Bypassed)';
    return 'Bypassed';
  }

  CipherProcessResult _process({
    required String inputText,
    required int key,
    required bool isEncrypt,
    required bool preserveSpaces,
  }) {
    if (inputText.isEmpty) {
      return const CipherProcessResult.empty();
    }

    final List<String> graphemes = inputText.characters.toList(growable: false);
    final List<int> anchoredWhitespaceIndices = <int>[];
    final List<int> transposableOrigIndices = <int>[];
    final List<String> transposableChars = <String>[];

    for (int i = 0; i < graphemes.length; i++) {
      final String grapheme = graphemes[i];
      if (preserveSpaces && isAnchoredWhitespace(grapheme)) {
        anchoredWhitespaceIndices.add(i);
      } else {
        transposableOrigIndices.add(i);
        transposableChars.add(grapheme);
      }
    }

    final List<CharacterDomain> detectedDomains = detectDomains(
      inputText,
      preserveSpaces: preserveSpaces,
    );
    final int length = transposableChars.length;

    if (key < 2 || key >= length) {
      final String validationMessage;
      final String formulaReason;
      if (key < 2) {
        validationMessage =
            'Invalid Rail Count (K = $key): Rail Fence requires at least 2 rails (K >= 2). Input returned unchanged.';
        formulaReason = 'Bypassed (Invalid Rail Count K=$key)';
      } else if (length < 2) {
        validationMessage =
            'Insufficient Transposable Characters (L = $length): Enter at least 2 non-bypassed graphemes for Rail Fence transposition. Input returned unchanged.';
        formulaReason = 'Bypassed (Insufficient Length L=$length)';
      } else {
        validationMessage =
            'Invalid Rail Count (K = $key): Rails K must be less than the transposable length (L = $length). Choose K between 2 and ${length - 1}. Input returned unchanged.';
        formulaReason = 'Bypassed (K=$key >= L=$length)';
      }

      final List<CharTraceStep> bypassedSteps = List<CharTraceStep>.generate(
        graphemes.length,
        (int index) {
          final String g = graphemes[index];
          final bool isWs = preserveSpaces && isAnchoredWhitespace(g);
          return CharTraceStep(
            stepIndex: index + 1,
            inputChar: g,
            domainLabel: isWs ? _bypassedDomainLabel(g) : 'Bypassed',
            originalIndex: null,
            formula: formulaReason,
            newIndex: null,
            outputChar: g,
            isBypassed: true,
          );
        },
        growable: false,
      );

      return CipherProcessResult(
        outputText: inputText,
        traceSteps: List<CharTraceStep>.unmodifiable(bypassedSteps),
        detectedDomains: detectedDomains,
        validationMessage: validationMessage,
        railFenceMatrix: null,
      );
    }

    // Build shared zig-zag wave coordinates for length L and K rails.
    final List<int> railForCol = List<int>.filled(length, 0);
    final List<List<int>> railCols = List<List<int>>.generate(
      key,
      (_) => <int>[],
      growable: false,
    );

    int currentRail = 0;
    int direction = 1;
    for (int col = 0; col < length; col++) {
      railForCol[col] = currentRail;
      railCols[currentRail].add(col);
      if (currentRail == 0) {
        direction = 1;
      } else if (currentRail == key - 1) {
        direction = -1;
      }
      currentRail += direction;
    }

    final List<int> cipherPosForCol = List<int>.filled(length, 0);
    final List<String> transposedResult = List<String>.filled(length, '');
    final List<int> colForCipherPos = List<int>.filled(length, 0);

    if (isEncrypt) {
      int outCursor = 0;
      for (int r = 0; r < key; r++) {
        for (final int col in railCols[r]) {
          cipherPosForCol[col] = outCursor;
          colForCipherPos[outCursor] = col;
          transposedResult[outCursor] = transposableChars[col];
          outCursor++;
        }
      }
    } else {
      int cipherCursor = 0;
      for (int r = 0; r < key; r++) {
        for (final int col in railCols[r]) {
          transposedResult[col] = transposableChars[cipherCursor];
          cipherPosForCol[col] = cipherCursor;
          colForCipherPos[cipherCursor] = col;
          cipherCursor++;
        }
      }
    }

    final List<String> finalOutputChars = List<String>.from(graphemes);
    for (int i = 0; i < length; i++) {
      finalOutputChars[transposableOrigIndices[i]] = transposedResult[i];
    }

    final List<CharTraceStep> traceSteps = <CharTraceStep>[];
    int transposableCursor = 0;

    for (int origIdx = 0; origIdx < graphemes.length; origIdx++) {
      final String grapheme = graphemes[origIdx];
      if (preserveSpaces && isAnchoredWhitespace(grapheme)) {
        traceSteps.add(
          CharTraceStep(
            stepIndex: origIdx + 1,
            inputChar: grapheme,
            domainLabel: _bypassedDomainLabel(grapheme),
            originalIndex: null,
            formula: 'Anchored at pos $origIdx (Toggle ON)',
            newIndex: null,
            outputChar: grapheme,
            isBypassed: true,
          ),
        );
        continue;
      }

      if (isEncrypt) {
        final int col = transposableCursor;
        final int r = railForCol[col];
        final int outIdx = cipherPosForCol[col];
        traceSteps.add(
          CharTraceStep(
            stepIndex: origIdx + 1,
            inputChar: grapheme,
            domainLabel: 'Rail $r (K=$key)',
            originalIndex: col,
            formula: 'Col $col -> Rail $r -> Out $outIdx',
            newIndex: outIdx,
            outputChar: grapheme,
            isBypassed: false,
          ),
        );
      } else {
        final int inIdx = transposableCursor;
        final int col = colForCipherPos[inIdx];
        final int r = railForCol[col];
        traceSteps.add(
          CharTraceStep(
            stepIndex: origIdx + 1,
            inputChar: grapheme,
            domainLabel: 'Rail $r (K=$key)',
            originalIndex: inIdx,
            formula: 'In $inIdx -> Rail $r -> Col $col',
            newIndex: col,
            outputChar: grapheme,
            isBypassed: false,
          ),
        );
      }

      transposableCursor++;
    }

    final List<RailFenceCell> matrixCells = List<RailFenceCell>.generate(
      length,
      (int col) => RailFenceCell(
        rail: railForCol[col],
        column: col,
        grapheme: isEncrypt ? transposableChars[col] : transposedResult[col],
        cipherOrder: cipherPosForCol[col],
      ),
      growable: false,
    );

    final RailFenceMatrix matrix = RailFenceMatrix(
      railCount: key,
      columnCount: length,
      isEncrypt: isEncrypt,
      cells: List<RailFenceCell>.unmodifiable(matrixCells),
      anchoredWhitespaceIndices: List<int>.unmodifiable(
        anchoredWhitespaceIndices,
      ),
    );

    return CipherProcessResult(
      outputText: finalOutputChars.join(),
      traceSteps: List<CharTraceStep>.unmodifiable(traceSteps),
      detectedDomains: detectedDomains,
      railFenceMatrix: matrix,
    );
  }

  @override
  List<Object?> get props => [id];
}
