import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('products'); // Box pour les produits
  runApp(SuperetteApp());
}

class SuperetteApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Superette Hive',
      theme: ThemeData(primarySwatch: Colors.green),
      home: ProductsPage(),
    );
  }
}

/// --- PAGE PRODUITS ---
class ProductsPage extends StatefulWidget {
  @override
  _ProductsPageState createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final Box productsBox = Hive.box('products');
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

  String timeString = '';

  @override
  void initState() {
    super.initState();
    updateTime();
    Timer.periodic(Duration(seconds: 1), (_) => updateTime());
  }

  void updateTime() {
    final now = DateTime.now();
    setState(() {
      timeString =
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
    });
  }

  void addProduct() {
    final String name = nameController.text.trim();
    final double? price = double.tryParse(priceController.text);
    final int? quantity = int.tryParse(quantityController.text);

    if (name.isEmpty || price == null || quantity == null) return;

    productsBox.add({'name': name, 'price': price, 'quantity': quantity});
    nameController.clear();
    priceController.clear();
    quantityController.clear();
    setState(() {});
  }

  void deleteProduct(int index) {
    productsBox.deleteAt(index);
    setState(() {});
  }

  void editProduct(int index) {
    final product = Map<String, dynamic>.from(productsBox.getAt(index));
    nameController.text = product['name'];
    priceController.text = product['price'].toString();
    quantityController.text = product['quantity'].toString();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Modifier le produit", style: TextStyle(color: Colors.green[700])),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: 'Nom')),
            TextField(controller: priceController, decoration: InputDecoration(labelText: 'Prix'), keyboardType: TextInputType.number),
            TextField(controller: quantityController, decoration: InputDecoration(labelText: 'Quantité'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
            onPressed: () {
              final String name = nameController.text.trim();
              final double? price = double.tryParse(priceController.text);
              final int? quantity = int.tryParse(quantityController.text);

              if (name.isNotEmpty && price != null && quantity != null) {
                productsBox.putAt(index, {'name': name, 'price': price, 'quantity': quantity});
                setState(() {});
              }
              nameController.clear();
              priceController.clear();
              quantityController.clear();
              Navigator.pop(context);
            },
            child: Text("Modifier"),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Annuler")),
        ],
      ),
    );
  }

  double getTotalStock() {
    double total = 0;
    for (var p in productsBox.values) {
      final product = Map<String, dynamic>.from(p);
      total += product['price'] * product['quantity'];
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Superette Hive"),
        backgroundColor: Colors.green[700],
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Text(timeString, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(controller: nameController, decoration: InputDecoration(labelText: "Nom du produit")),
                TextField(controller: priceController, decoration: InputDecoration(labelText: "Prix"), keyboardType: TextInputType.number),
                TextField(controller: quantityController, decoration: InputDecoration(labelText: "Quantité"), keyboardType: TextInputType.number),
                SizedBox(height: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  onPressed: addProduct,
                  icon: Icon(Icons.add),
                  label: Text("Ajouter produit"),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => VentePage()));
                  },
                  child: Text("Passer à la vente"),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text("Valeur totale stock: ${getTotalStock().toStringAsFixed(2)} \$", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent, fontSize: 16)),
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child: productsBox.isEmpty
                ? Center(child: Text("Aucun produit"))
                : ListView.builder(
                    itemCount: productsBox.length,
                    itemBuilder: (context, index) {
                      final product = Map<String, dynamic>.from(productsBox.getAt(index));
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        color: Colors.green[50],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(product['name'], style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text("Prix: ${product['price']} | Qté: ${product['quantity']}"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => editProduct(index)),
                              IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => deleteProduct(index)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// --- FENÊTRE VENTE ---
class VentePage extends StatefulWidget {
  @override
  _VentePageState createState() => _VentePageState();
}

class _VentePageState extends State<VentePage> {
  final Box productsBox = Hive.box('products');
  final List<Map<String, dynamic>> panier = [];

  double get totalPanier {
    double total = 0;
    for (var item in panier) {
      total += item['price'] * item['quantity'];
    }
    return total;
  }

  void addToPanier(int productIndex) {
    final product = Map<String, dynamic>.from(productsBox.getAt(productIndex));
    final TextEditingController qtyController = TextEditingController(text: "1");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Quantité à vendre"),
        content: TextField(
          controller: qtyController,
          decoration: InputDecoration(labelText: "Quantité"),
          keyboardType: TextInputType.number,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              final int? qty = int.tryParse(qtyController.text);
              if (qty != null && qty > 0 && qty <= product['quantity']) {
                setState(() {
                  panier.add({
                    'name': product['name'],
                    'price': product['price'],
                    'quantity': qty,
                    'stockIndex': productIndex,
                  });
                });
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Quantité invalide !")));
              }
            },
            child: Text("Ajouter"),
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: Text("Annuler")),
        ],
      ),
    );
  }

  void removeFromPanier(int index) {
    setState(() {
      panier.removeAt(index);
    });
  }

 void validerVente() {
  // 🔹 COPIE PROFONDE du panier
  final List<Map<String, dynamic>> panierCopie =
      panier.map((e) => Map<String, dynamic>.from(e)).toList();

  final double totalCopie = totalPanier;

  // 🔹 Mise à jour du stock
  for (var item in panier) {
    final int index = item['stockIndex'];
    final product = Map<String, dynamic>.from(productsBox.getAt(index));
    product['quantity'] -= item['quantity'];
    productsBox.putAt(index, product);
  }

  // 🔹 Navigation vers l’étiquette AVANT clear
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => EtiquettePage(
        panier: panierCopie,
        total: totalCopie,
      ),
    ),
  );

  // 🔹 Vider le panier APRÈS
  setState(() {
    panier.clear();
  });
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Vente client"), backgroundColor: Colors.green[700]),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Text("Sélectionnez les produits pour le client", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text("Produits disponibles", style: TextStyle(fontWeight: FontWeight.bold)),
                      Expanded(
                        child: ListView.builder(
                          itemCount: productsBox.length,
                          itemBuilder: (context, index) {
                            final product = Map<String, dynamic>.from(productsBox.getAt(index));
                            return Card(
                              margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              color: Colors.green[50],
                              child: ListTile(
                                title: Text(product['name']),
                                subtitle: Text("Prix: ${product['price']} | Qté: ${product['quantity']}"),
                                trailing: IconButton(icon: Icon(Icons.add_shopping_cart, color: Colors.orange), onPressed: () => addToPanier(index)),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                VerticalDivider(),
                Expanded(
                  child: Column(
                    children: [
                      Text("Panier du client", style: TextStyle(fontWeight: FontWeight.bold)),
                      Expanded(
                        child: ListView.builder(
                          itemCount: panier.length,
                          itemBuilder: (context, index) {
                            final item = panier[index];
                            return Card(
                              margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              color: Colors.blue[50],
                              child: ListTile(
                                title: Text(item['name']),
                                subtitle: Text("Prix: ${item['price']} | Qté: ${item['quantity']}"),
                                trailing: IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => removeFromPanier(index)),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text("Total: ${totalPanier.toStringAsFixed(2)} \$", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      ElevatedButton(
                        onPressed: panier.isEmpty ? null : validerVente,
                        child: Text("Valider la vente"),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, minimumSize: Size(double.infinity, 50)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// --- FENÊTRE ÉTIQUETTE ---
class EtiquettePage extends StatelessWidget {
  final List<Map<String, dynamic>> panier;
  final double total;

  EtiquettePage({required this.panier, required this.total});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Étiquette de vente"), backgroundColor: Colors.orange),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Superette - Ticket de vente", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: panier.length,
                itemBuilder: (context, index) {
                  final item = panier[index];
                  return ListTile(
                    title: Text("${item['name']}"),
                    subtitle: Text("Qté: ${item['quantity']} x ${item['price']}"),
                    trailing: Text("${(item['quantity'] * item['price']).toStringAsFixed(2)} \$"),
                  );
                },
              ),
            ),
            Divider(),
            Align(
              alignment: Alignment.centerRight,
              child: Text("Total: ${total.toStringAsFixed(2)} \$", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Prêt à imprimer !")));
              },
              icon: Icon(Icons.print),
              label: Text("Imprimer l’étiquette"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}
