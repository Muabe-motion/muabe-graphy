part of './collector_manager.dart';

abstract class Collector<T extends Role> {
  final List<T> _collections = [];
  List<T> toList() => _collections;

  void _add(T value) {
    _collections.add(value);
  }
}
