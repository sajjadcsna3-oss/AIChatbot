# Lumina AI iPhone app

Native SwiftUI implementation of the 15 Stitch screens in `StitchExports/`. The app supports chat history, coin photo capture, PDF import and OCR, document questions, text tools, voice input, export to PDF, settings, and StoreKit purchase UI. Images and icons are bundled in `AIChatbot/Assets.xcassets`.

## Open and build

Open `/Users/macmini/AIChatbot-iOS/AIChatbot.xcodeproj` in Xcode. This permanent alias points to this workspace. Xcode's Swift dependency parser fails when building directly through the workspace folder's `:` character, so use the alias path. The iOS target is `AIChatbot` and the deployment target is iOS 17.

The project uses Firebase iOS SDK 12.11.0 and the bundled `GoogleService-Info.plist` for project `ai-chatbot-ask-ai-bot`. The iOS target uses Apple development team `N8UCX7XSTV` with automatic signing and the App Attest capability.

## Firebase and AI deployment

The current Firebase project is on the **Spark** plan. Coin identification, AI chat, text tools, and AI PDF responses use Firebase AI Logic with the Gemini Developer API directly from the iOS app. These features do not require Cloud Functions or Blaze. Local PDF text extraction, OCR, extractive summary, history, and PDF export also work without it.

Realtime Database stores user data. It does not execute AI requests. The legacy `AIChat bot` node contains a paid API credential and must remain unreadable to mobile clients; its production read rule is `false`. Never switch that rule to `auth != null` or fetch the credential into the iOS app. Anonymous sign-in counts as authenticated access, so that rule would expose the credential to anyone who can install the app.

### AI setup status without Blaze

Firebase AI Logic is enabled with the no-cost Gemini Developer API, and the iOS app `com.Sajjad.project.AI-CHATBOT--Ask-AI-BOT` is registered with App Check using App Attest. The app uses `gemini-3.5-flash-lite` for chat and `gemini-4-hydrogen` for tools, coin analysis, and temporary chat fallback. Firebase remains on the Spark plan.

Physical iPhones and iPads use App Attest in both Debug and Release builds. Debug simulator builds use App Check debug tokens; each simulator installation must have its token registered in Firebase Console. The iPhone 17 Pro, iPad Pro 13-inch M4, and iPad Air 11-inch M3 simulator tokens were registered during development. Simulator registration does not restrict which physical device models can use the app. Signed physical-device and TestFlight verification remains required before release.

The scanner can describe an unseen coin side as an inference, but it cannot show a verified photo of that side. Firebase AI Logic image-generation models require billing.

The `functions/` folder is legacy code and is not used by the iOS target. It contains the old OpenAI Cloud Function path. Do not deploy it just to make the current app's AI features work. The coin scanner is an estimate-driven identifier, not a live collector price database.

## StoreKit

The Pro screen reads these product IDs from App Store Connect: `ai_chatbot_pro_monthly`, `ai_chatbot_pro_yearly`, and `ai_chatbot_pro_family`. Purchase and restore handlers are implemented. Products must be created in App Store Connect before plans appear. Server-side subscription entitlement enforcement is not implemented, so the screen should not be marketed as a working paid tier until that is added.

## Document, voice, and usage behavior

The shared iPhone/iPad chat composer supports file attachments and speech-to-text. Voice input appends to the existing draft, honors the Voice Input preference, and waits for final transcription when stopped. Recognition availability depends on device/language support. Physical microphone and permission flows still require device verification.

Documents are limited to 20 MB, 100 PDF pages, and 100,000 extracted characters. All readable text within these limits is passed to AI in labelled sections; oversized files are rejected with an explanation, never silently truncated. OCR runs on each image-only PDF page. Pages with no readable text are reported. Attachments persist with the chat and remain available for follow-up questions. PDF Q&A serializes requests, binds replies to their document, and supports retry without duplicate questions.

PDF exports paginate across paragraph boundaries. PDF-to-text conversion produces UTF-8 `.txt` files. Saved coin details are accessible from Coin → Saved Collection; original coin photos are not persisted.

AI TOKENS uses provider-reported total token metadata for successful responses, including the status check. It is not a billing statement. The earlier word-based count is not migrated into this metric. Tools Run persists completed tools separately from ordinary chat replies.

## Offline regression checks

With an Apple Silicon iOS simulator booted, run:

```sh
python3 scripts/verify_regressions.py SIMULATOR_UDID
```

This compiles the production PDF/document and PDF Q&A functions into a temporary harness, mocks the AI transport, and checks pagination, OCR, full-document handling, draft preservation, history compatibility, request serialization, stale responses, retries, and usage counters. It does not call Firebase or modify app conversations. Live backend, real microphone, physical App Attest, and purchases are separate integration checks.
