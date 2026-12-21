# SAMS Mobile

Flutter / Dart student and faculty application. The current app is a starter application; attendance and facial verification have not yet been implemented.

## Selected attendance design

- Student login with account credentials on any supported phone. No mandatory student-device binding.
- Supervised initial enrollment using the front camera, a liveness check and a reference facial embedding stored encrypted in PostgreSQL.
- Live 1:1 face comparison and liveness check before scanning a signed dynamic QR code.
- QR refresh: 3 seconds. Scan deadline: 10 seconds after successful facial verification; use a monotonic elapsed-time measurement on the app, with server checks where possible.
- Online: backend validates evidence, authorization, session and uniqueness before confirming attendance.
- Offline: pre-provision valid account authorization, a protected reference embedding, required models and QR verification keys; keep encrypted attendance records pending until backend reconciliation.
- No extra classroom hardware is required. Campus gate barcode entry remains separate. Face verification is probabilistic, and live QR relay remains a residual risk.

## Dependency migration (run on the development machine)

The existing `pubspec.yaml` and `pubspec.lock` are deliberately unchanged until dependency resolution can be tested with the project's Flutter SDK.

From `frontend-mobile`:

```powershell
flutter pub remove local_auth
flutter pub add camera google_mlkit_face_detection flutter_litert
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Check the resolved package constraints, Android SDK requirements and (if targeting iOS) deployment target, Xcode and native resource setup. Commit both `pubspec.yaml` and the generated `pubspec.lock` only after successful resolution. Do not hand-edit the lockfile. If resolution fails, inspect the package compatibility before changing SDK or dependency versions.

Keep existing QR, API, secure-storage, SQLite, connectivity and cryptography packages. Android camera and internet permission declarations and the iOS camera purpose string have been prepared. Request camera access only when needed; do not request microphone access for facial verification (set audio capture off). Test on a physical device and handle permission denial.

## Facial verification implementation still required

1. Choose licensed, compatible face embedding and anti-spoofing models; bundle offline-capable models and validate inference on representative phones. ML Kit face detection is not face recognition.
2. Build supervised enrollment, versioned encrypted references and authorized reference provisioning with expiry and account isolation. Do not store embeddings or real student images in source control.
3. Implement capture quality checks, alignment, 1:1 similarity and liveness checks (including randomized challenges where appropriate). Select thresholds through genuine/impostor and presentation-attack testing, not arbitrary defaults.
4. Keep face verification and QR scanning separate from account login. Release the face camera before initializing the QR scanner.
5. Implement an evidence protocol for online and offline submissions; a success flag or locally signed match score alone does not prove that the face matcher ran correctly on a student-controlled phone. Invalid or unverifiable records must not become confirmed.
6. Add server enrollment/verification endpoints, database migration, sync reconciliation, retry and duplicate tests. Provide an audited exception procedure for students who cannot complete automated verification.

The model selection, dependencies, matching accuracy, liveness resistance and offline evidence protocol are not yet validated. No raw fingerprint access or biometric-bound student device key is needed for the selected workflow.

## References for package setup

- https://pub.dev/packages/camera
- https://pub.dev/packages/google_mlkit_face_detection
- https://pub.dev/packages/flutter_litert
