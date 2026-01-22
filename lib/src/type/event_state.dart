enum EventState {
  idle,
  start,
  progress,
  end,
}

class EventStateInfo {
  final EventState state;
  double? sourcePriority;

  EventStateInfo({required this.state});

  @override
  bool operator ==(covariant EventStateInfo other) {
    return state == other.state;
  }
}
