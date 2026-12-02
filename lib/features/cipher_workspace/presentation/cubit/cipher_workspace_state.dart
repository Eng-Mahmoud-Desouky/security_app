import 'package:equatable/equatable.dart';
import '../../../../core/alphabets/character_domain.dart';
import '../../../../domain/ciphers/cipher_engine.dart';
import '../../../../domain/entities/brute_force_candidate.dart';
import '../../../../domain/entities/char_trace_step.dart';
import '../../../../domain/entities/cipher_process_result.dart';

/// Supported cipher algorithms in the workspace.
enum CipherType {
  caesar,
  vigenere,
  railFence,
}

/// Operation modes supported by the workspace.
enum CipherOperationMode {
  encrypt,
  decrypt,
  crack,
}

/// Output view tabs for switching between Result/Crack view and Paper-Trace table
/// without using nested unbounded TabBarViews.
enum WorkspaceOutputTab {
  resultOrCrack,
  paperTrace,
}

/// Immutable state for the Cipher Workspace screen.
class CipherWorkspaceState extends Equatable {
  final CipherType cipherType;
  final String inputText;
  final int key;
  final int railFenceKey;
  final String vigenereKey;
  final int transposableLength;
  final CipherOperationMode operationMode;
  final bool preserveSpaces;
  final CipherEngine activeEngine;
  final CipherProcessResult processResult;
  final List<BruteForceCandidate> bruteForceCandidates;
  final List<CharacterDomain> detectedDomains;
  final int maxDetectedModulus;
  final int? inspectedCrackKey;
  final WorkspaceOutputTab activeOutputTab;

  const CipherWorkspaceState({
    this.cipherType = CipherType.caesar,
    required this.inputText,
    required this.key,
    this.railFenceKey = 3,
    this.vigenereKey = 'KEY',
    this.transposableLength = 0,
    required this.operationMode,
    required this.preserveSpaces,
    required this.activeEngine,
    required this.processResult,
    required this.bruteForceCandidates,
    required this.detectedDomains,
    required this.maxDetectedModulus,
    this.inspectedCrackKey,
    this.activeOutputTab = WorkspaceOutputTab.resultOrCrack,
  });

  /// Returns the trace steps currently active for the Paper-Trace table.
  /// In Crack mode, returns the trace steps for [inspectedCrackKey] (or the first candidate).
  List<CharTraceStep> get activeTraceSteps {
    if (operationMode == CipherOperationMode.crack) {
      if (bruteForceCandidates.isEmpty) return const [];
      final int? targetKey = inspectedCrackKey;
      if (targetKey != null) {
        for (final candidate in bruteForceCandidates) {
          if (candidate.key == targetKey) {
            return candidate.traceSteps;
          }
        }
      }
      return bruteForceCandidates.first.traceSteps;
    }
    return processResult.traceSteps;
  }

  /// Returns the effective key currently being traced in the Paper-Trace table.
  int get effectiveTraceKey {
    if (operationMode == CipherOperationMode.crack) {
      if (inspectedCrackKey != null) {
        return inspectedCrackKey!;
      }
      if (bruteForceCandidates.isNotEmpty) {
        return bruteForceCandidates.first.key;
      }
      return cipherType == CipherType.railFence ? 2 : 1;
    }
    return cipherType == CipherType.railFence ? railFenceKey : key;
  }

  @override
  List<Object?> get props => [
        cipherType,
        inputText,
        key,
        railFenceKey,
        vigenereKey,
        transposableLength,
        operationMode,
        preserveSpaces,
        activeEngine,
        processResult,
        bruteForceCandidates,
        detectedDomains,
        maxDetectedModulus,
        inspectedCrackKey,
        activeOutputTab,
      ];
}
