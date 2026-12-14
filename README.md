<img align="left" src="https://github.com/flutter-it/command_it_flutter/blob/main/command_it.png?raw=true" alt="command_it_flutter logo" width="150" style="margin-left: -10px;"/>

<div align="right">
  <a href="https://www.buymeacoffee.com/escamoteur"><img src="https://cdn.buymeacoffee.com/buttons/default-orange.png" alt="Buy Me A Coffee" height="28" width="120"/></a>
  <br/>
  <a href="https://github.com/sponsors/escamoteur"><img src="https://img.shields.io/badge/Sponsor-❤-ff69b4?style=for-the-badge" alt="Sponsor" height="28" width="120"/></a>
</div>

<br clear="both"/>

# command_it_flutter

Flutter widgets and extensions for [`command_it`](https://pub.dev/packages/command_it) (`CommandBuilder` and `CommandResult.toWidget()`).

`command_it` 10.0.0+ is a pure-Dart package built on `package:listen` and `listen_it`. Use `command_it_flutter` when you want Flutter's `CommandBuilder` widget or `CommandResult.toWidget()` extension (or use [`flutter_it`](https://pub.dev/packages/flutter_it), which re-exports the whole suite).

> **Flutter requirement:** Requires **Flutter 3.50+** (where `package:flutter/foundation.dart` re-exports the official pure-Dart `package:listen`).

## Installation

```yaml
dependencies:
  command_it_flutter: ^1.0.0
```

`command_it_flutter` re-exports `package:command_it/command_it.dart`, so a single import gives you both `Command` and `CommandBuilder` / `CommandResult.toWidget()`:

```dart
import 'package:command_it_flutter/command_it_flutter.dart';
```
