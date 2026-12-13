## [1.0.0] - 2026-12-12

* Initial release extracting `CommandBuilder` and `CommandResult.toWidget()` from `command_it` so `command_it` v10.0.0+ can ship as a pure-Dart package.
* Re-exports `package:command_it/command_it.dart`.
* Removed the deprecated `whileExecuting` parameter (use `whileRunning`).
* Requires Flutter 3.50+ (with `package:listen`).
