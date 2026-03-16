import '../database/idiom_dao.dart';
import '../models/idiom.dart';

class IdiomRepository {
  final IdiomDao _dao;

  IdiomRepository(this._dao);

  Future<List<Idiom>> findByCharacter(String character) {
    return _dao.findByCharacter(character);
  }

  Future<Idiom?> getById(int id) {
    return _dao.getById(id);
  }

  Future<List<Idiom>> getAll() {
    return _dao.getAll();
  }
}
