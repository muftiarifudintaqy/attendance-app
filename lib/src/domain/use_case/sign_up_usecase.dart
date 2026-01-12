import 'package:checkin/src/domain/entities/user_entity.dart';
import 'package:checkin/src/domain/repositories/firebase_repository.dart';

class SignUpUseCase {
  final FirebaseRepository repository;

  SignUpUseCase({required this.repository});

  Future<String> call(UserEntity user) async {
    return repository.signUp(user);
  }
}