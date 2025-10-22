import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_timer/timer/bloc/timer_bloc.dart';

class Actions extends StatelessWidget {
  const Actions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      buildWhen: (prev, state) =>
          prev.runtimeType != state.runtimeType || prev.duration != state.duration,
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (state is TimerInitial) ...[
              _ActionButton(
                icon: Icons.play_arrow,
                onPressed: () => context
                    .read<TimerBloc>()
                    .add(TimerStarted(duration: state.duration)),
              ),
            ],
            if (state is TimerRunInProgress) ...[
              _ActionButton(
                icon: Icons.pause,
                onPressed: () => context.read<TimerBloc>().add(const TimerPaused()),
              ),
              _ActionButton(
                icon: Icons.flag,
                onPressed: () => context.read<TimerBloc>().add(const TimerLapPressed()),
              ),
              _ActionButton(
                icon: Icons.replay,
                onPressed: () => context.read<TimerBloc>().add(const TimerReset()),
              ),
            ],
            if (state is TimerRunPause) ...[
              _ActionButton(
                icon: Icons.play_arrow,
                onPressed: () => context.read<TimerBloc>().add(const TimerResumed()),
              ),
              _ActionButton(
                icon: Icons.replay,
                onPressed: () => context.read<TimerBloc>().add(const TimerReset()),
              ),
            ],
            if (state is TimerRunComplete) ...[
              _ActionButton(
                icon: Icons.replay,
                onPressed: () => context.read<TimerBloc>().add(const TimerReset()),
              ),
            ]
          ],
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({Key? key, required this.icon, required this.onPressed})
      : super(key: key);

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: const Color(0xFF2A416A),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        icon,
        color: Colors.white,
      ),
    );
  }
}