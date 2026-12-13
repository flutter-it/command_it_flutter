import 'package:command_it_flutter/command_it_flutter.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: CounterPage()));
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  int _counter = 0;

  late final Command<void, String> incrementCommand =
      Command.createAsyncNoParam<String>(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        _counter++;
        return 'Count: $_counter';
      }, initialValue: 'Count: 0');

  @override
  void dispose() {
    incrementCommand.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('command_it_flutter example')),
      body: Center(
        child: CommandBuilder<void, String>(
          command: incrementCommand,
          whileRunning: (context, _, _) => const CircularProgressIndicator(),
          onData: (context, value, _) => Text(value),
          onError: (context, error, _, _) => Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: incrementCommand.run,
        child: const Icon(Icons.add),
      ),
    );
  }
}
