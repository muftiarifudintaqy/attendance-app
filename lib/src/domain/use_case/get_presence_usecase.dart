import 'package:checkin/src/domain/repositories/firebase_repository.dart';

import '../entities/presence_entity.dart';

class GetPresenceUsecase {
  final FirebaseRepository repository;

  GetPresenceUsecase({required this.repository});

  Stream<List<PresenceEntity>> call() {
    return repository.getCurrentUserPresences();
  }
}