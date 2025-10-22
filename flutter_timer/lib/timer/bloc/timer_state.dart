part of 'timer_bloc.dart';

sealed class TimerState extends Equatable {
  const TimerState(this.duration, {required this.initialDuration, this.laps = const <int>[]});
  final int duration;
  final int initialDuration;
  final List<int> laps;

  @override
  List<Object> get props => [duration, initialDuration, laps];
}

final class TimerInitial extends TimerState {
  const TimerInitial(int duration) : super(duration, initialDuration: duration, laps: const []);

  @override
  String toString() => 'TimerInitial { duration: $duration }';
}

final class TimerRunPause extends TimerState {
  const TimerRunPause(super.duration, {required super.initialDuration, required super.laps});

  @override
  String toString() => 'TimerRunPause { duration: $duration }';
}

final class TimerRunInProgress extends TimerState {
  const TimerRunInProgress(super.duration, {required super.initialDuration, required super.laps});

  @override
  String toString() => 'TimerRunInProgress { duration: $duration }';
}

final class TimerRunComplete extends TimerState {
  const TimerRunComplete() : super(0, initialDuration: 0, laps: const []);
}