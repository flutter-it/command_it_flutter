import 'package:command_it_flutter/command_it_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _CustomException implements Exception {
  final String message;

  _CustomException(this.message);

  @override
  String toString() => message;
}

void main() {
  group('CommandBuilder', () {
    testWidgets('renders initial value, whileRunning, and final data', (
      WidgetTester tester,
    ) async {
      final testCommand = Command.createAsyncNoParam<String>(() async {
        await Future<void>.delayed(const Duration(seconds: 2));
        return 'New Value';
      }, initialValue: 'Initial Value');
      addTearDown(testCommand.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CommandBuilder<void, String>(
                command: testCommand,
                onData: (context, value, _) => Text(value),
                whileRunning: (_, _, _) => const Text('Is Executing'),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Text), findsOneWidget);
      expect(find.widgetWithText(Center, 'Initial Value'), findsOneWidget);
      testCommand();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.widgetWithText(Center, 'Initial Value'), findsNothing);
      expect(find.widgetWithText(Center, 'Is Executing'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.widgetWithText(Center, 'Is Executing'), findsNothing);
      expect(find.widgetWithText(Center, 'New Value'), findsOneWidget);
    });

    testWidgets('renders onError when command throws', (
      WidgetTester tester,
    ) async {
      final testCommand = Command.createAsyncNoParam<String>(() async {
        await Future<void>.delayed(const Duration(seconds: 2));
        throw _CustomException('Exception From Command');
      }, initialValue: 'Initial Value')..errors.listen((error, _) {});
      addTearDown(testCommand.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: CommandBuilder<void, String>(
                command: testCommand,
                onData: (context, value, _) => Text(value),
                whileRunning: (_, _, _) => const Text('Is Executing'),
                onError: (_, error, _, _) {
                  if (error is _CustomException) {
                    return Text(error.message);
                  }
                  return const Text('Unknown Exception Occurred');
                },
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Text), findsOneWidget);
      expect(find.widgetWithText(Center, 'Initial Value'), findsOneWidget);
      testCommand();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.widgetWithText(Center, 'Initial Value'), findsNothing);
      expect(find.widgetWithText(Center, 'Is Executing'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.widgetWithText(Center, 'Is Executing'), findsNothing);
      expect(
        find.widgetWithText(Center, 'Exception From Command'),
        findsOneWidget,
      );
    });

    testWidgets('renders onSuccess for void commands', (
      WidgetTester tester,
    ) async {
      final testCommand = Command.createAsyncNoParamNoResult(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      addTearDown(testCommand.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommandBuilder<void, void>(
              command: testCommand,
              onSuccess: (context, _) => const Text('Success!'),
            ),
          ),
        ),
      );

      testCommand.run();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Success!'), findsOneWidget);
    });

    testWidgets('does not execute when runCommandOnFirstBuild is false', (
      WidgetTester tester,
    ) async {
      var executionCount = 0;
      final testCommand = Command.createAsyncNoParamNoResult(() async {
        executionCount++;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      addTearDown(testCommand.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CommandBuilder<void, void>(
              command: testCommand,
              // ignore: avoid_redundant_argument_values
              runCommandOnFirstBuild: false,
              onSuccess: (context, _) => const Text('Success!'),
              whileRunning: (context, _, _) => const Text('Loading'),
            ),
          ),
        ),
      );

      await tester.pump();

      expect(executionCount, 0);
      expect(find.text('Loading'), findsNothing);
    });

    testWidgets(
      'executes once when runCommandOnFirstBuild is true (no param)',
      (WidgetTester tester) async {
        var executionCount = 0;
        final testCommand = Command.createAsyncNoParamNoResult(() async {
          executionCount++;
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        addTearDown(testCommand.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CommandBuilder<void, void>(
                command: testCommand,
                runCommandOnFirstBuild: true,
                onSuccess: (context, _) => const Text('Success!'),
                whileRunning: (context, _, _) => const Text('Loading'),
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 10));
        expect(executionCount, 1);
        expect(find.text('Loading'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Success!'), findsOneWidget);
        expect(executionCount, 1);
      },
    );

    testWidgets(
      'executes once with initialParam when runCommandOnFirstBuild is true',
      (WidgetTester tester) async {
        String? receivedParam;
        final testCommand = Command.createAsync<String, String>((param) async {
          receivedParam = param;
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return 'Result: $param';
        }, initialValue: '');
        addTearDown(testCommand.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CommandBuilder<String, String>(
                command: testCommand,
                runCommandOnFirstBuild: true,
                initialParam: 'test-param',
                onData: (context, data, _) => Text(data),
                whileRunning: (context, _, _) => const Text('Loading'),
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 10));
        expect(receivedParam, 'test-param');
        expect(find.text('Loading'), findsOneWidget);

        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Result: test-param'), findsOneWidget);
      },
    );
  });

  group('CommandResult.toWidget', () {
    testWidgets('renders data, whileRunning, and error states', (
      WidgetTester tester,
    ) async {
      var shouldThrow = false;
      final testCommand = Command.createAsyncNoParam<String>(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (shouldThrow) {
          throw _CustomException('Boom');
        }
        return 'Loaded';
      }, initialValue: 'Initial')..errors.listen((_, _) {});
      addTearDown(testCommand.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<CommandResult<void, String>>(
              valueListenable: testCommand.results,
              builder: (context, result, _) {
                return result.toWidget(
                  onData: (value, _) => Text(value),
                  whileRunning: (_, _) => const Text('Running'),
                  onError: (error, _, _) => Text('$error'),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('Initial'), findsOneWidget);

      testCommand.run();
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.text('Running'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Loaded'), findsOneWidget);

      shouldThrow = true;
      testCommand.run();
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Boom'), findsOneWidget);
    });
  });

  group('Flutter widget callback patterns', () {
    testWidgets('works with FloatingActionButton, TextButton, ElevatedButton', (
      WidgetTester tester,
    ) async {
      var pressCount = 0;
      final command = Command.createSyncNoParamNoResult(() {
        pressCount++;
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                FloatingActionButton(
                  onPressed: command.run,
                  child: const Icon(Icons.add),
                ),
                TextButton(
                  onPressed: () => command(),
                  child: const Text('Press'),
                ),
                ElevatedButton(
                  onPressed: () => command.run(),
                  child: const Text('Run'),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      expect(pressCount, 1);

      await tester.tap(find.byType(TextButton));
      await tester.pump();
      expect(pressCount, 2);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(pressCount, 3);

      command.dispose();
      await tester.pumpAndSettle();
    });
  });
}
