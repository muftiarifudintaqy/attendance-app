import 'package:checkin/src/domain/entities/user_entity.dart';
import 'package:checkin/src/domain/repositories/firebase_repository.dart';

class GetCurrentUserUsecase {
  final FirebaseRepository repository;

  GetCurrentUserUsecase({required this.repository});

  Future<UserEntity> call() async {
    return repository.getCurrentUser();
  }
}