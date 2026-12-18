import 'package:complain_management/Api/api.dart';
import 'package:complain_management/constants/constant.dart';
import 'package:complain_management/model/ward_model.dart';
import 'package:complain_management/repository/complaints_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class WardState extends Equatable {}

class WardInitial extends WardState {
  @override
  List<Object?> get props => [];
}

class WardFetchProgress extends WardState {
  @override
  List<Object?> get props => [];
}

class WardFetchSuccess extends WardState {
  WardFetchSuccess({required this.wards, required this.total, this.isLoading = false, this.isError = false});

  final List<WardModel> wards;
  final int total;
  final bool isLoading;
  final bool isError;

  WardFetchSuccess copyWith({List<WardModel>? wards, int? total, bool? isLoading, bool? isError}) {
    return WardFetchSuccess(wards: wards ?? this.wards, total: total ?? this.total, isLoading: isLoading ?? this.isLoading, isError: isError ?? this.isError);
  }

  @override
  List<Object?> get props => [wards];
}

class WardFetchFailure extends WardState {
  WardFetchFailure({required this.errorMessage});

  final String errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class WardCubit extends Cubit<WardState> {
  WardCubit() : super(WardInitial());

  final ComplaintsRepository _repository = ComplaintsRepository();

  Future<void> fetchWards() async {
    emit(WardFetchProgress());
    try {
      final result = await _repository.fetchWards(limit: apiCallLimit);
      if (!isClosed) {
        emit(WardFetchSuccess(wards: result.wards, total: result.total));
      }
    } on ApiException catch (e) {
      emit(WardFetchFailure(errorMessage: e.errorMessageKey));
    }
  }

  bool hasMore() {
    if (state is WardFetchSuccess) {
      final currentState = state as WardFetchSuccess;
      return currentState.total > currentState.wards.length;
    }

    return false;
  }

  Future<void> loadMoreWards() async {
    if (state is! WardFetchSuccess) return;

    final currentState = state as WardFetchSuccess;

    if (currentState.isLoading) return;

    emit(currentState.copyWith(isLoading: true));

    try {
      final result = await _repository.fetchWards(limit: apiCallLimit, offset: currentState.wards.length);

      final updatedWards = List<WardModel>.from(currentState.wards)..addAll(result.wards);

      emit(currentState.copyWith(wards: updatedWards, total: result.total, isLoading: false, isError: false));
    } on ApiException {
      emit(currentState.copyWith(isLoading: false, isError: true));
    }
  }

  List<Room> getRoomsByWardId(int wardId) {
    if (state is! WardFetchSuccess || wardId == 0) {
      return [];
    }

    final wards = (state as WardFetchSuccess).wards;

    final index = wards.indexWhere((w) => w.id == wardId);

    if (index == -1) {
      return [];
    }

    return wards[index].rooms;
  }

  WardModel? getWardById(int wardId) {
    if (state is! WardFetchSuccess || wardId == 0) {
      return null;
    }

    final wards = (state as WardFetchSuccess).wards;

    return wards.firstWhere((w) => w.id == wardId);
  }
}
