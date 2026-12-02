# Multi-Domain Caesar, Vigenère & Rail Fence Cipher Engine - SRS & Reference Spec

## 1. Core Functional Requirements
| ID | Requirement | Mathematical / Logic Rule | Purpose |
| :--- | :--- | :--- | :--- |
| **FR-01** | **Multi-Domain Alphabet Routing** | Per-character routing across 10 mutually exclusive character matrices ($N_D$). | Deterministic paper verification & multi-language support. |
| **FR-02** | **Caesar Encryption** | $C = ((P + K) \bmod N_D + N_D) \bmod N_D$ | Shift character index forward within its own domain $D$. |
| **FR-03** | **Caesar Decryption** | $P = ((C - K) \bmod N_D + N_D) \bmod N_D$ | Restore original character index handling negative shifts safely. |
| **FR-04** | **Smart Brute-Force (Crack)** | **Caesar:** Iterate $K \in [1 \dots \max(N_{\text{detected}}) - 1]$. **Rail Fence:** Iterate $K \in [2 \dots \min(L - 1, 20)]$ where $L$ is transposable grapheme count (returns empty for $L \le 2$). Disabled in Vigenère mode. | Crack ciphertext without knowing key $K$ for Caesar and Rail Fence. |
| **FR-05** | **Mathematical Trace Inspector** | Display per-grapheme table. **Caesar:** `(P ± K) mod N = C`. **Vigenère:** `[keyChar=K] (P ± K) mod N = C`. **Rail Fence:** `Col i -> Rail r -> Out j` (encrypt) / `In i -> Rail r -> Col j` (decrypt) + explicit LTR Visual Zig-Zag Matrix. Visible whitespace symbols (`␣`, `↵`, `⇥`) render unambiguously. | 100% instant match with manual paper solution. |
| **FR-06** | **Vigenère Polyalphabetic Routing & Key Stream** | Parse keyword via `keyword.characters` into valid `VigenereKeyToken` entries (grapheme, domain, index $K_i$). Ignore spaces (when `preserveSpaces` is ON) and unknown chars; if cleaned keyword is empty, return input unchanged with `validationMessage`. Maintain independent `keyStep` pointer incremented **only** after a valid character encryption/decryption (bypassed spaces/unknowns do not advance `keyStep`). | Multi-domain keyword alignment without losing sync on bypassed characters. |
| **FR-07** | **Vigenère Encryption & Decryption** | Using `keyToken = keyTokens[keyStep % keyTokens.length]` (index $K$ in key character's domain): Encrypt $C = ((P + K) \bmod N_D + N_D) \bmod N_D$; Decrypt $P_{\text{orig}} = ((C - K) \bmod N_D + N_D) \bmod N_D$. Output symbol is resolved in the **input character's domain $D$**. | Polyalphabetic shifting while strictly preserving input case and domain. |
| **FR-08** | **Rail Fence Transposition & Validation** | Segment input via `input.characters`. When `preserveSpaces` is ON, anchor all whitespace graphemes (`' '`, `'\n'`, `'\r'`, `'\r\n'`, `'\t'`) at original indices and mark bypassed; when OFF, include whitespace in the zig-zag matrix. If input is empty -> return empty output; if $K < 2$ or $K \ge L$ -> return input unchanged with actionable `validationMessage` (no unhandled exceptions). **Encrypt:** write transposable graphemes along rails $0 \to K-1 \to 0$ and read row-by-row. **Decrypt:** compute exact rail lengths/columns for $(L, K)$, fill rails sequentially, and read along the zig-zag path. | Grapheme-safe zig-zag transposition across arbitrary scripts & emojis. |
| **FR-09** | **Visual Zig-Zag Rail Matrix** | Render an explicit `TextDirection.ltr`, horizontally scrollable $K \times L$ grid highlighting each occupied rail cell (`grapheme` + cipher order `#n`) and anchored whitespace indices footer. | Instant visual verification against manual paper rail diagrams, including RTL inputs. |

## 2. Mutually Exclusive Character Domain Matrices (Strict Indexing 0 to N-1)
- **DOM_AR (N = 36):** `ابتثجحخدذرزسشصضطظعغفقكلمنهويأإآؤئءةى`
- **DOM_EN_UPPER (N = 26):** `ABCDEFGHIJKLMNOPQRSTUVWXYZ`
- **DOM_EN_LOWER (N = 26):** `abcdefghijklmnopqrstuvwxyz`
- **DOM_ES_EXT (N = 7):** `áéíóúüñ`
- **DOM_RU (N = 33):** `абвгдеёжзийклмнопрстуфхцчшщъыьэюя`
- **DOM_GR (N = 24):** `αβγδεζηθικλμνξοπρστυφχψω`
- **DOM_HE (N = 22):** `אבגדהוזחטיכלמנסעפצקרשת`
- **DOM_NUM (N = 10):** `0123456789`
- **DOM_SYM (N = 32):** ` !@#$%^&*()-_=+[]{}|;:'",.<>/?`~` *(Note: Index 0 is space `' '`)*
- **DOM_EMOJI (N = 20):** `😀😂😎😍🤔😭😡🥳👍👎❤️🔥✨🎉🚀💻🔒🔑🛡️⚡`

### Printed Index Reference Lookup (0 to N-1)
- **DOM_AR (36):** `0:ا | 1:ب | 2:ت | 3:ث | 4:ج | 5:ح | 6:خ | 7:د | 8:ذ | 9:ر | 10:ز | 11:س | 12:ش | 13:ص | 14:ض | 15:ط | 16:ظ | 17:ع | 18:غ | 19:ف | 20:ق | 21:ك | 22:ل | 23:م | 24:ن | 25:ه | 26:و | 27:ي | 28:أ | 29:إ | 30:آ | 31:ؤ | 32:ئ | 33:ء | 34:ة | 35:ى`
- **DOM_EN_UPPER (26):** `0:A | 1:B | 2:C | 3:D | 4:E | 5:F | 6:G | 7:H | 8:I | 9:J | 10:K | 11:L | 12:M | 13:N | 14:O | 15:P | 16:Q | 17:R | 18:S | 19:T | 20:U | 21:V | 22:W | 23:X | 24:Y | 25:Z`
- **DOM_EN_LOWER (26):** `0:a | 1:b | 2:c | 3:d | 4:e | 5:f | 6:g | 7:h | 8:i | 9:j | 10:k | 11:l | 12:m | 13:n | 14:o | 15:p | 16:q | 17:r | 18:s | 19:t | 20:u | 21:v | 22:w | 23:x | 24:y | 25:z`
- **DOM_ES_EXT (7):** `0:á | 1:é | 2:í | 3:ó | 4:ú | 5:ü | 6:ñ`
- **DOM_RU (33):** `0:а | 1:б | 2:в | 3:г | 4:д | 5:е | 6:ё | 7:ж | 8:з | 9:и | 10:й | 11:к | 12:л | 13:м | 14:н | 15:о | 16:п | 17:р | 18:с | 19:т | 20:у | 21:ф | 22:х | 23:ц | 24:ч | 25:ш | 26:щ | 27:ъ | 28:ы | 29:ь | 30:э | 31:ю | 32:я`
- **DOM_GR (24):** `0:α | 1:β | 2:γ | 3:δ | 4:ε | 5:ζ | 6:η | 7:θ | 8:ι | 9:κ | 10:λ | 11:μ | 12:ν | 13:ξ | 14:ο | 15:π | 16:ρ | 17:σ | 18:τ | 19:υ | 20:φ | 21:χ | 22:ψ | 23:ω`
- **DOM_HE (22):** `0:א | 1:ב | 2:ג | 3:ד | 4:ה | 5:ו | 6:ז | 7:ח | 8:ט | 9:י | 10:כ | 11:ל | 12:מ | 13:נ | 14:ס | 15:ע | 16:פ | 17:צ | 18:ק | 19:ר | 20:ש | 21:ת`
- **DOM_NUM (10):** `0:0 | 1:1 | 2:2 | 3:3 | 4:4 | 5:5 | 6:6 | 7:7 | 8:8 | 9:9`
- **DOM_SYM (32):** `0:' ' | 1:! | 2:@ | 3:# | 4:$ | 5:% | 6:^ | 7:& | 8:* | 9:( | 10:) | 11:- | 12:_ | 13:= | 14:+ | 15:[ | 16:] | 17:{ | 18:} | 19:| | 20:; | 21:: | 22:' | 23:" | 24:, | 25:. | 26:< | 27:> | 28:/ | 29:? | 30:` | 31:~`
- **DOM_EMOJI (20):** `0:😀 | 1:😂 | 2:😎 | 3:😍 | 4:🤔 | 5:😭 | 6:😡 | 7:🥳 | 8:👍 | 9:👎 | 10:❤️ | 11:🔥 | 12:✨ | 13:🎉 | 14:🚀 | 15:💻 | 16:🔒 | 17:🔑 | 18:🛡️ | 19:⚡`

## 3. User Stories & Acceptance Criteria
- **US-01 (User Input & Controls):**
  1. Top Cipher Algorithm Selector (`SegmentedButton<CipherType>`): `Caesar` | `Vigenère` | `Rail Fence`.
  2. Multiline TextField supporting RTL/LTR mixed text with Copy, Paste, and Clear buttons.
  3. Controlled In-App Emoji Grid Picker (5x4 Modal Bottom Sheet or Popover triggered by an icon inside the input or keyword TextField) displaying the exact 20 emojis from `DOM_EMOJI` with their index `0..19` underneath to prevent OS keyboard UTF-16 variation selector mismatches.
  4. Segmented Operation Selector: `Encrypt` | `Decrypt` | `Crack (Brute-Force)`. Selecting `Vigenère` while in `Crack (Brute-Force)` mode automatically switches the operation mode to `Encrypt` and disables the `Crack (Brute-Force)` segment. `Crack (Brute-Force)` remains enabled for both `Caesar` and `Rail Fence`.
  5. Dynamic Key Control:
     - **Caesar mode:** Integer Key Input (`K`) with `+` / `-` stepper buttons (hidden in `Crack` mode).
     - **Vigenère mode:** Polyalphabetic Keyword `TextField` (default `'KEY'`) supporting multi-domain characters and `EmojiGridSheet` insertion, Clear button, live `Key Stream` token badges (`[grapheme=index]`), and an empty/invalid keyword validation alert when no valid domain characters remain.
     - **Rail Fence mode:** Integer Key Stepper (`Rails (K)`, default `3`, independent from Caesar `key`) with `+` / `-` buttons (hidden in `Crack` mode) and non-throwing validation banner when $K < 2$ or $K \ge L$.
  6. Toggle Switch: `"Preserve Spaces & Unknowns"` (Default: ON -> in Caesar/Vigenère, `' '` and unknown chars bypass shifting; in Rail Fence, whitespace graphemes `' '`, `'\n'`, `'\r'`, `'\r\n'`, `'\t'` remain anchored at original indices while all other graphemes transpose. OFF -> Caesar/Vigenère route `' '` to `DOM_SYM` index 0; Rail Fence includes whitespace graphemes directly in the zig-zag matrix).
- **US-02 (Grapheme-Aware Per-Character Routing):**
  1. MUST iterate over input text using Flutter's `characters` package (`input.characters` and `keyword.characters`) so multi-byte emojis (like `❤️` or `🛡️`) and Arabic combining marks remain single atomic graphemes.
  2. Each grapheme is matched against the predefined `CharacterDomain` list (Stored as explicit `List<String>` per domain, NOT raw String indexing).
- **US-03 (Smart Multi-Domain & Rail Fence Brute-Force):**
  1. **Caesar:** Detect active domains in the input text and display them as UI Badges (e.g., `AR (36)`, `EN_UPPER (26)`). Determine max bound $M = \max(N_{\text{detected}})$ (fallback to 36 if none detected) and generate candidate decryptions for $K \in [1 \dots M-1]$.
  2. **Rail Fence:** Compute transposable length $L$ and generate candidate decryptions for $K \in [2 \dots \min(L - 1, 20)]$. Handle $L \le 2$ gracefully with an empty candidate list and helpful guidance.
- **US-04 (Interactive Paper-Trace Inspector & Visual Zig-Zag Matrix):**
  1. A dedicated tab showing a clean data table of every character transformation: `Char`, `Domain (N)`, `Index P`, `Formula`, `New Index C`, `Result` (adapted in Rail Fence mode to `#`, `Char`, `Rail (K)`, `In Pos`, `Mapping Formula`, `Out Pos`, `Result`).
  2. In Vigenère mode, the `Formula` column explicitly records the matched key grapheme and its index (e.g., `[K=10] (7 + 10) mod 26 = 17`), while bypassed spaces/unknowns are flagged as bypassed rows without advancing `keyStep`.
  3. In Rail Fence mode, render an explicit LTR, horizontally scrollable `RailFenceMatrixWidget` above the trace table displaying rails `R0..R(K-1)`, columns `0..L-1`, cipher read order `#n`, anchored whitespace footer, and visible whitespace indicators (`␣`, `↵`, `⇥`) matching `TraceTableWidget`.

## 4. Clean Architecture & Extensibility Structure
- `lib/core/alphabets/`: `CharacterDomain` entity and `PredefinedDomains` registry.
- `lib/domain/entities/`: `CharTraceStep`, `CipherProcessResult` (with optional `validationMessage` and nullable `railFenceMatrix`), `RailFenceMatrix` / `RailFenceCell`, and `BruteForceCandidate`.
- `lib/domain/ciphers/`: Abstract `CipherEngine` interface (Strategy Pattern for weekly new ciphers), `CaesarCipherEngine`, `VigenereCipherEngine` (with `VigenereKeyToken`), and `RailFenceCipherEngine`.
- `lib/features/cipher_workspace/presentation/`: `CipherWorkspaceCubit` & `CipherWorkspaceState` (via `flutter_bloc` & `equatable`, tracking `CipherType` (`caesar`, `vigenere`, `railFence`), `key`, `railFenceKey`, `vigenereKey`, and `transposableLength`), Main Workspace Screen, Control Bar Widget, Output Section Widget, Visual Zig-Zag Matrix Widget, Controlled Emoji Grid Sheet, Trace Table Widget, and Brute-Force Results List.