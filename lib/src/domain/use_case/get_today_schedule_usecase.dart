import 'package:checkin/src/domain/repositories/firebase_repository.dart';

class GetTodayScheduleUsecase {
  final FirebaseRepository repository;

  GetTodayScheduleUsecase({required this.repository});

  Future<List> call() async {
    return repository.getTodaySchedule();
  }
}