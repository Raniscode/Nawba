import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../data/models/visit_record.dart';
import '../data/repositories/history_repo.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final HistoryRepo _repo = GetIt.I<HistoryRepo>();

  HistoryCubit() : super(const HistoryInitial());

  Future<void> loadHistory() async {
    emit(const HistoryLoading());
    try {
      final visits = await _repo.getHistory();
      emit(HistoryLoaded(visits));
    } catch (e) {
      emit(HistoryError(e.toString()));
    }
  }

  Future<void> addVisitRecord(VisitRecord record) async {
    try {
      await _repo.addVisit(record);
      final visits = await _repo.getHistory();
      emit(HistoryLoaded(visits));
    } catch (e) {
      emit(HistoryError(e.toString()));
    }
  }
}
