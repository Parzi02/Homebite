import 'package:flutter/material.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  static NavigationService get instance => _instance;

  NavigationService._internal();

  final ValueNotifier<int> selectedIndexNotifier = ValueNotifier(0);

  void setIndex(int index) {
    selectedIndexNotifier.value = index;
  }
}
