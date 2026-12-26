# EXTREME vendored source notice

The vendored `Sources/EXTREME` snapshot originated from https://github.com/dev-rootkit/build_2026012024_7373684901 at source tree `b8cebd3102b7fbadf1a632c6ed59ec16f1b497fe`.

Subsequent facade files are synchronized from these upstream revisions:
- `Core/EXTREMEClient.swift`: `a2f7bf101d189750924a14300f3b2f2db361a98f`
- `Core/EXTREMEConversationRegistry.swift`: `407d3a175ed27458611f662571659884bb0d1f51`
- `KeyManagement/KeyState.swift`: `0ae6644d8184d2f603700eb54467bfef33e00ce5`
- `Pairing/ScopedConversationSession.swift`: `c07949e7707e2ba43baaf2098239a9dbd1753f12`
- `Cryptography/ProtectedTextMessageService.swift`: `b3665589f39f89435991cae9378bd54abbb71464`
- `Cryptography/EncryptionAlgorithmPreferenceStore.swift`: `6d7d0e2ef19c58c2f712e4bb9ccb8772ae3754f4`
- `KeyManagement/KeyManager.swift`: `5e0be6937fa82abe81766fef8e4b272761e60d0b`
- `KeyManagement/KeyExportService.swift`: `f990be42e11126cad1e4afbb224aeef39c1a22f9`
- `KeyManagement/KeyExportService.swift`: upstream v2 authenticated backup/import implementation and pairing-ID validation (`c530ca96c07c77fde4a9e48b415fee77775d9894`), vendored in fork commits `a6934a19fd4d9f5ee2e51db8db65dbe9459b17ce`, `01d5c49dd72198927d0a753822d069c8d29445ce`, and `463bdeee0db1aed3286f706dc69b2bc31ca24c19`.
- `Core/EXTREMEClient.swift`: upstream authenticated import/export API (`9dee816484552c64c4fa60208ab9ceac0e67687e`), adapted to preserve fork-local outgoing APIs in fork commit `7223c56bc7803623efaf91f30dc77dda1072f70f`.

Fork-local additions on `extreme/integration` (not represented by an upstream revision):
- `Core/EXTREMEClient.swift`: adds the `EXTREMECE1:` reversible Custom Encoding transport API (fork commit `51dfd7199ae7f1682d62cfa5b05857b0a20498e7`), a unified `prepareOutgoingText` API for CE, E, and E+CE modes (fork commit `ab34b15c4d152c429faa8aef89da6026c65eef89`), and serializes message encryption/decryption with pairing and key-state mutations (fork commit `aa2406b2aaafefcb6509aaf0b3fd5a1470091d2c`).
- `Core/EXTREMEConversationRegistry.swift`: resolves CE envelopes without requiring a cryptographic pairing (fork commit `f6dc34154187a46ed5da41ddf1af1ae3041bd9cd`).
- `ChatMessageTextBubbleContentNode/ChatMessageTextBubbleContentNode.swift`: resolves protected display text from the immutable stored Telegram message text, preventing derived captions or update strings from bypassing the EXTREME envelope check (fork commit `d69d76a8e9e38b106e137a9922d505a1ea629653`).
- `TelegramUI/ChatControllerNode.swift`: adds `.extremekey` document selection, password entry, authenticated import, destination-chat rebinding, and automatic opening/registration of the restored conversation (fork commits `75c1982245b675acd5e16c7c6112c7bf26683d37`, `84a4200108acdacac64d49e964ce3fd11ec55a32`, and `1bd420299edc9288fa5fc4b110067fd01184e98c`).

- `TelegramUI/ChatControllerNode.swift`: presents QR codes for pairing invitations and responses, scans both payload types with AVFoundation, and serializes camera-session start/stop operations on a dedicated queue (fork commits `8af26a6a`, `0b5cd697`, `4b172765`, `6b1a01f3`, `a3882d11427f5d96d3c7de5dd552b62a50a96676`, and `cf2ba07a3228f30995a56955c8379fead320558b`).
- `TelegramUI/ChatControllerNode.swift`: rejects empty or oversized `.extremekey` imports before reading file contents, applies complete iOS file protection to temporary exported key files before writing backup bytes, uses unique temporary filenames, and removes the export after sharing (fork commits `508b13ea3cc835e0e1945fd703f6f727febb3f54` and `66f13342cff03bdb564149ef9077c53124e2c17`).

The upstream source repository currently has no standalone LICENSE file. This notice records provenance and does not grant or change licensing terms. Preserve it when updating this copy. The surrounding Telegram iOS project retains its own licensing and attribution requirements.
