/// Interface implémentée par toute entité capable de se décrire
/// sous forme de texte lisible pour l'affichage en CLI.
abstract class Describable {
  String describe();
}

/// Interface implémentée par toute entité capable de se sérialiser
/// en une structure compatible JSON (Map).
abstract class JsonSerializable {
  Map<String, dynamic> toJson();
}
