import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart' hide Actions;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_timer/timer/bloc/timer_bloc.dart';

import '../widgets/actions_button.dart';
import '../widgets/background.dart';

class TimerView extends StatefulWidget {
  const TimerView({super.key});

  @override
  State<TimerView> createState() => _TimerViewState();
}

class _TimerViewState extends State<TimerView> {
  late final AudioPlayer _audioPlayer;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Timer')),      
      body: BlocListener<TimerBloc, TimerState>(
        listener: (context, state) async {
          if (state is TimerRunComplete) {
            await _audioPlayer.play(AssetSource('audio/notification.mp3'));
          }
        },
        child: Stack(
          children: [
            const Background(),
            SingleChildScrollView(
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 100.0),
                    child: Center(child: TimerText()),
                  ),
                  Actions(),
                  LapsList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

class TimerText extends StatelessWidget {
  const TimerText({super.key});

  Future<void> _showDurationDialog(BuildContext context, int currentDuration) async {
    final newDuration = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        final controller = TextEditingController(text: currentDuration.toString());
        return AlertDialog(
          title: const Text('Set Duration (seconds)'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Seconds',
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                final value = int.tryParse(controller.text);
                Navigator.of(dialogContext).pop(value);
              },
            ),
          ],
        );
      },
    );

    if (newDuration != null && newDuration > 0) {
      context.read<TimerBloc>().add(TimerDurationChanged(newDuration));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TimerBloc>().state;
    final duration = state.duration;
    final minutesStr = ((duration / 60) % 60).floor().toString().padLeft(2, '0');
    final secondsStr = (duration % 60).floor().toString().padLeft(2, '0');

    final progress = state.initialDuration > 0 ? duration / state.initialDuration : 1.0;

    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 10,
            backgroundColor: Colors.white.withAlpha(77),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
          Center(
            child: GestureDetector(
              onTap: () => state is TimerInitial ? _showDurationDialog(context, duration) : null,
              child: Text('$minutesStr:$secondsStr', style: Theme.of(context).textTheme.displayMedium?.copyWith(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class LapsList extends StatelessWidget {
  const LapsList({super.key});

  String _formatDuration(int duration) {
    final minutesStr = ((duration / 60) % 60).floor().toString().padLeft(2, '0');
    final secondsStr = (duration % 60).floor().toString().padLeft(2, '0');
    return '$minutesStr:$secondsStr';
  }

  @override
  Widget build(BuildContext context) {
    final laps = context.select((TimerBloc bloc) => bloc.state.laps);

    if (laps.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: laps.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Text('Lap ${index + 1}', style: const TextStyle(color: Colors.white)),
            trailing: Text(_formatDuration(laps[index]), style: const TextStyle(color: Colors.white, fontSize: 16)),
          );
        },
      ),
    );
  }
}