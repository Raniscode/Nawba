import 'package:flutter/foundation.dart';

class AppState extends ChangeNotifier {
  int tabIndex = 0; // 0 clinics, 1 my ticket, 2 history

  void setTab(int i) {
    tabIndex = i;
    notifyListeners();
  }
}
