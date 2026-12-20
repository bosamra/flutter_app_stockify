import 'package:flutter/foundation.dart';

class HomeController extends ChangeNotifier {
  int _selectedTabIndex = 0;

  int get selectedTabIndex => _selectedTabIndex;

  void selectTab(int index) {
    if (index < 0 || index > 5) {
      throw RangeError.range(index, 0, 5, 'index');
    }
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }
}
