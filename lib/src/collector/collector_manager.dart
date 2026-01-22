import 'package:flutter/material.dart';
import 'package:gif/gif.dart' hide Autostart;
import 'package:graphy/graphy.dart';
import 'package:quark/muabe_quark.dart';

part './role_collector.dart';
part './collector.dart';

mixin CollectorManager<T extends Role, U extends Collector<T>> on Collector<T> {
  U addCollection(T value);
}
