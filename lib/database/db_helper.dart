import 'package:hive_flutter/hive_flutter.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._internal();
  late Box _productsBox;

  DBHelper._internal() {
    _productsBox = Hive.box('products');
  }

  // Obtenir tous les produits
  List<Map<String, dynamic>> getProducts() {
    return _productsBox.values.cast<Map>().toList();
  }

  // Ajouter un produit
  void addProduct(String name, double price, int quantity) {
    _productsBox.add({
      'name': name,
      'price': price,
      'quantity': quantity,
    });
  }

  // Supprimer un produit par index
  void deleteProduct(int index) {
    _productsBox.deleteAt(index);
  }

  // Modifier un produit
  void updateProduct(int index, String name, double price, int quantity) {
    _productsBox.putAt(index, {
      'name': name,
      'price': price,
      'quantity': quantity,
    });
  }

  // Nombre de produits
  int count() {
    return _productsBox.length;
  }
}
