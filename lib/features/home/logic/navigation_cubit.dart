import 'package:flutter_bloc/flutter_bloc.dart';

/// Selected patient tab: 0 = Clinics, 1 = My Ticket, 2 = History.
class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0);

  void setTab(int index) {
    if (index < 0 || index > 2) return;
    emit(index);
  }
}
