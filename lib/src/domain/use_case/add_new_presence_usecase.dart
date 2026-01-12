import 'package:checkin/src/domain/entities/presence_entity.dart';
import 'package:checkin/src/domain/repositories/firebase_repository.dart';

class AddNewPresenceUseCase {
  final FirebaseRepository repository;

  AddNewPresenceUseCase({required this.repository});

  Future<void> call(PresenceEntity presence) async {
    return repository.addNewPresence(presence);
  }
}