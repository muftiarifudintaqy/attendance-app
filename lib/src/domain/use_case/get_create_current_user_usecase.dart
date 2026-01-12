import 'package:checkin/src/domain/entities/user_entity.dart';
import 'package:checkin/src/domain/repositories/firebase_repository.dart';

class GetCreateCurrentUseCase {
  final FirebaseRepository repository;

  GetCreateCurrentUseCase({required this.repository});

  Future<void> call(UserEntity user) async {
    return repository.getCreateCurrentUser(user);
  }
}