# SiX IoT Flutter Cross-Channel UI Module

A highly scalable, multi-tenant UI companion module engineered with **Flutter** for cross-platform IoT hardware dashboarding. This module implements a decoupled **Micro-Frontend / Plugin Architecture** designed to be seamlessly injected into native Android or iOS host applications (such as the `six-iot-sdk-android` ecosystem). 

By abstracting UI modules into a pluggable structure, enterprise apps can dynamically load specialized control channels for distinct IoT device families on the fly.

> [!TIP]
> This user interface module is designed to work seamlessly alongside the [six-iot-sdk-android](https://github.com/Simple-intelligent-X/six-iot-sdk-android) companion framework. 

---

## Key Features

*   **Pluggable UI Architecture:** Implements a strict modular plugin design pattern, permitting individual device control dashboards to be dynamically added or updated without rebuilding the core host application.
*   **Bi-directional Bridge:** Robust asynchronous hardware state synchronization driven via native binary platform serialization layers.
*   **Native Multi-Localization:** Built-in runtime switching supporting localized multi-language layouts (English `en` / Chinese `zh`).
*   **Fail-Safe Interceptions:** Embedded 20-second interface timeout guardrails to automatically flag network command drops or offline transit faults cleanly to end users.

---

## Prerequisites & Requirements

Before embedding or compiling the plugin infrastructure, verify that your workstation satisfies the following requirements:
*   **Flutter SDK:** Ensure your local runtime matches the boundaries defined within the `environment` parameter block inside `pubspec.yaml`.
*   **Host Ecosystem:** A native Android (Gradle-based) or iOS (CocoaPods/Runner-based) application to serve as the runtime target shell.

---

## Quick Start (Isolated Local Evaluation)

To inspect layout aesthetics, simulate state modifications, or perform pipeline testing in standalone execution mode:

```bash
# 1. Fetch package lock definitions and build tools
flutter pub get

# 2. Spin up the Flutter local rendering loop on a target emulator or connected physical handset
flutter run
```

---

## Host Integration Notes (Platform Channel Contract)

This package is structurally flagged as a standard **Flutter Module** (configured under the `module` declaration inside `pubspec.yaml`). To wire up the pluggable asset engine into an external native target application, follow the formal [Flutter Add-to-App Integration Documentation](https://flutter.dev/docs/development/add-to-app).

### Binary Method Serialization Model
The interface communicates with native host shells via an asynchronous binary channel named exactly:
**`com.six.iot/device_control`**

#### Inbound Handshaking (Native Host ➔ Flutter Plugin)
Your native app orchestration layer must invoke these remote operations to feed runtime properties to the rendering viewport:

*   **`setInitialData`**
    *   **Payload Dictionary:** `{ "name": String, "guid": String, "on": int (0|1), "language": String ("en"|"zh") }`
    *   **Behavior:** Injects initial state attributes, identifies structural device target routing coordinates, and handles instant internationalization rendering configurations.
*   **`updateLightState`**
    *   **Payload Dictionary:** `{ "isOn": bool }`
    *   **Behavior:** Instructs the Flutter layout engine to reset local state machines, update toggled visibility, and terminate active loading/busy interaction blocks.

#### Outbound Telemetry Routing (Flutter Plugin ➔ Native Host)
The plugin drops these triggers down to the underlying platform shell to execute structural IoT cloud state transformations:

*   **`toggleLight`**
    *   **Payload Dictionary:** `{ "newState": bool, "deviceGuid": String }`
    *   **Behavior:** Requests the native wrapper to route an out-of-band execution transaction via the target cloud infrastructure broker. A strict **20-second edge-timer** runs inside the Flutter layout to present an immediate timeout warning state if the underlying native driver fails to reply.

---

## Internationalization & Globalization

The interface layer includes an inline translation mapping system (`_localizedStrings` defined inside `lib/light_control_page.dart`) supporting English (`en`) and Simplified Chinese (`zh`). The enveloping native runtime can hot-swap the layout language dynamically during initialization via the `setInitialData` payload string hook.

---

## Testing & Dependencies

### Verification Testing
Execute the widget test harness to validate state changes and visual layouts under simulated channel payloads:
```bash
flutter test
```

### Notable Dependencies
*   `connectivity_plus` — Used natively within the lifecycle pipeline to intercept local Wi-Fi or Cellular network dropouts before invoking remote platform execution layers.

---

## Contributing & Extension Roadmap

To extend this micro-scaffold into deeper IoT device control logic:
1.  **Add Domain Keys:** Append necessary semantic translation parameters directly inside the localized translation map tracking structures.
2.  **Scale the Matrix:** Register additional method payloads on the native host layer (Kotlin/Swift) to expand past simplistic on/off control flags into brightness, color formatting, or scheduled timing matrices.

---

## License

This repository is distributed under the open-source **Apache-2.0 License**. Review the accompanying `LICENSE` file within the repository root directory for comprehensive copyright compliance details.