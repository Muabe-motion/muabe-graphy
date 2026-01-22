import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class SoundEventTo extends TypedSign {
  SoundEventTo({
    required super.detector,
    required super.actionID,
  });

  @playerExport
  SoundEventToDouble get toDouble => SoundEventToDouble(
        RawSign(
          detector: detector,
          actionID: actionID,
        ),
        actionID: actionID,
      );
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class SoundEventToDouble extends WithTranslator<double> {
  SoundEventToDouble(super.sign, {required super.actionID});

  @PlayerExport(returnType: double)
  RawSign<Detector, double> get value => sign
    ..translator = SoundToDoubleTranslator(
      actionID: actionID,
    );
}
