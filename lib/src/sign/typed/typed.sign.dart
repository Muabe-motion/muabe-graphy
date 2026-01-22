import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';

/// TODO 이름 수정 - TypedSign??
abstract class TypedSign {
  final String actionID;
  final Detector detector;

  TypedSign({
    required this.detector,
    required this.actionID,
  });
}

abstract class WithTranslator<T> {
  final RawSign<Detector, T> sign;
  final String actionID;

  WithTranslator(
    this.sign, {
    required this.actionID,
  });
}
