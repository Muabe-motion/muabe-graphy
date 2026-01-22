import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class AccelerometerEventTo extends TypedSign {
  AccelerometerEventTo({
    required super.actionID,
    required super.detector,
  });

  @playerExport
  AccelerometerEventToDouble get toDouble => AccelerometerEventToDouble(
        RawSign(
          detector: detector,
          actionID: actionID,
        ),
        actionID: actionID,
      );
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class AccelerometerEventToDouble extends WithTranslator<double> {
  AccelerometerEventToDouble(super.sign, {required super.actionID});
  @PlayerExport(returnType: double)
  RawSign<Detector, double> get getX => sign
    ..translator = AccelerometerXToDoubleTranslator(
      actionID: actionID,
    );
}
