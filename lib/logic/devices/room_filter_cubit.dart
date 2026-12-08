import 'package:flutter_bloc/flutter_bloc.dart';

// Вибрана кімната у фільтрі головного екрана.
class RoomFilterCubit extends Cubit<String> {
  RoomFilterCubit() : super(allRooms);

  static const String allRooms = 'Усі';

  void select(String room) => emit(room);
}
