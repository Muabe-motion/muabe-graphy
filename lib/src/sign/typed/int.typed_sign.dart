// ignore_for_file: unused_field

import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class IntTo extends TypedSign {
  IntTo({
    required super.detector,
    required super.actionID,
  });

  @playerExport
  IntToDouble get toDouble => IntToDouble(
        RawSign(
          detector: detector,
          actionID: actionID,
        ),
        actionID: actionID,
      );
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class IntToDouble extends WithTranslator<double> {
  IntToDouble(super.sign, {required super.actionID});

  @PlayerExport(returnType: double)
  RawSign<Detector, double> get value => sign
    ..translator = IntToDoubleTranslator(
      actionID: actionID,
    );
}
