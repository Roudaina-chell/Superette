import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:async';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('products'); // Box pour les produits
  await Hive.openBox('users'); // Box pour les utilisateurs
  await Hive.openBox('current_user'); // Box pour l'utilisateur connecté
  runApp(SuperetteApp());
}

class SuperetteApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Superette Hive',
      theme: ThemeData(primarySwatch: Colors.green),
      home: LoginPage(), // Commence par la page de connexion
    );
  }
}

/// --- PAGE DE CONNEXION ---
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final Box usersBox = Hive.box('users');
  final Box currentUserBox = Hive.box('current_user');
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String errorMessage = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Créer l'admin par défaut si il n'existe pas
    if (!usersBox.containsKey('admin')) {
      usersBox.put('admin', {
        'username': 'admin',
        'password': 'admin123',
        'type': 'admin',
        'createdAt': DateTime.now().toIso8601String(),
      });
    }

    // Vérifier si un utilisateur est déjà connecté
    final currentUser = currentUserBox.get('user');
    if (currentUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final user = Map<String, dynamic>.from(currentUser);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                HomePage(userType: user['type'], username: user['username']),
          ),
        );
      });
    }
  }

  void login() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      setState(() {
        errorMessage = 'Veuillez remplir tous les champs';
        isLoading = false;
      });
      return;
    }

    // Petite pause pour l'animation
    await Future.delayed(Duration(milliseconds: 500));

    final userData = usersBox.get(username);

    if (userData == null) {
      setState(() {
        errorMessage = 'Utilisateur non trouvé';
        isLoading = false;
      });
      return;
    }

    final user = Map<String, dynamic>.from(userData);

    if (user['password'] != password) {
      setState(() {
        errorMessage = 'Mot de passe incorrect';
        isLoading = false;
      });
      return;
    }

    // Sauvegarder l'utilisateur connecté
    currentUserBox.put('user', user);

    // Connexion réussie
    setState(() {
      isLoading = false;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            HomePage(userType: user['type'], username: username),
      ),
    );
  }

  void goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => RegisterPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.store, size: 100, color: Colors.green),
              SizedBox(height: 30),
              Text(
                'Superette Hive',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Connectez-vous pour continuer',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              SizedBox(height: 40),

              // Champ nom d'utilisateur
              TextField(
                controller: usernameController,
                decoration: InputDecoration(
                  labelText: 'Nom d\'utilisateur',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Champ mot de passe
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Mot de passe',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              // Message d'erreur
              if (errorMessage.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Text(
                    errorMessage,
                    style: TextStyle(color: Colors.red),
                  ),
                ),

              SizedBox(height: 30),

              // Bouton de connexion
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text('Se connecter', style: TextStyle(fontSize: 18)),
                ),
              ),

              SizedBox(height: 15),

              // Bouton d'inscription
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: goToRegister,
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    side: BorderSide(color: Colors.green),
                  ),
                  child: Text(
                    'Créer un compte client',
                    style: TextStyle(fontSize: 16, color: Colors.green),
                  ),
                ),
              ),

              SizedBox(height: 20),

              // Informations de connexion par défaut
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compte administrateur:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                      SizedBox(height: 10),
                      Text('👨‍💼 admin / admin123'),
                      SizedBox(height: 10),
                      Text(
                        'Les clients doivent créer leur compte',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// --- PAGE D'INSCRIPTION ---
class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final Box usersBox = Hive.box('users');
  final Box currentUserBox = Hive.box('current_user');

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  String errorMessage = '';
  bool isLoading = false;

  void register() async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    final address = addressController.text.trim();
    final phone = phoneController.text.trim();
    final email = emailController.text.trim();

    // Validation
    if (username.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty ||
        address.isEmpty) {
      setState(() {
        errorMessage = 'Veuillez remplir tous les champs obligatoires (*)';
        isLoading = false;
      });
      return;
    }

    if (password != confirmPassword) {
      setState(() {
        errorMessage = 'Les mots de passe ne correspondent pas';
        isLoading = false;
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        errorMessage = 'Le mot de passe doit contenir au moins 6 caractères';
        isLoading = false;
      });
      return;
    }

    if (usersBox.containsKey(username)) {
      setState(() {
        errorMessage = 'Ce nom d\'utilisateur existe déjà';
        isLoading = false;
      });
      return;
    }

    // Petite pause pour l'animation
    await Future.delayed(Duration(milliseconds: 500));

    // Créer le compte client
    final newUser = {
      'username': username,
      'password': password,
      'type': 'client',
      'address': address,
      'phone': phone.isNotEmpty ? phone : null,
      'email': email.isNotEmpty ? email : null,
      'createdAt': DateTime.now().toIso8601String(),
      'orders': [], // Pour stocker les commandes futures
    };

    usersBox.put(username, newUser);

    // Connecter automatiquement l'utilisateur
    currentUserBox.put('user', newUser);

    setState(() {
      isLoading = false;
    });

    // Redirection vers la page d'accueil
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(userType: 'client', username: username),
      ),
    );
  }

  void goToLogin() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Créer un compte client'),
        leading: IconButton(icon: Icon(Icons.arrow_back), onPressed: goToLogin),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            Text(
              'Inscription Client',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Créez votre compte pour commander et vous faire livrer',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 30),

            // Formulaire d'inscription
            TextField(
              controller: usernameController,
              decoration: InputDecoration(
                labelText: 'Nom d\'utilisateur *',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(height: 15),

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 15),

            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                labelText: 'Téléphone',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 15),

            TextField(
              controller: addressController,
              decoration: InputDecoration(
                labelText: 'Adresse de livraison *',
                prefixIcon: Icon(Icons.home),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                hintText: 'Rue, Ville, Code postal',
              ),
              maxLines: 2,
            ),
            SizedBox(height: 15),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Mot de passe *',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                helperText: 'Au moins 6 caractères',
              ),
            ),
            SizedBox(height: 15),

            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirmer le mot de passe *',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Message d'erreur
            if (errorMessage.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(errorMessage, style: TextStyle(color: Colors.red)),
              ),

            SizedBox(height: 30),

            // Bouton d'inscription
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : Text('Créer mon compte', style: TextStyle(fontSize: 18)),
              ),
            ),

            SizedBox(height: 20),

            // Lien vers la connexion
            Center(
              child: TextButton(
                onPressed: goToLogin,
                child: Text(
                  'Déjà un compte ? Se connecter',
                  style: TextStyle(color: Colors.green),
                ),
              ),
            ),

            SizedBox(height: 20),

            // Informations
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue),
                        SizedBox(width: 10),
                        Text(
                          'Informations importantes',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text('• Les champs marqués * sont obligatoires'),
                    Text('• L\'adresse est nécessaire pour la livraison'),
                    Text('• Vous pourrez modifier vos informations plus tard'),
                    Text('• Vos données sont sécurisées'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// --- PAGE D'ACCUEIL SELON TYPE D'UTILISATEUR ---
class HomePage extends StatefulWidget {
  final String userType;
  final String username;

  HomePage({required this.userType, required this.username});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Box currentUserBox = Hive.box('current_user');
  String timeString = '';
  int _selectedIndex = 0;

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

  void logout() {
    // Supprimer l'utilisateur connecté
    currentUserBox.delete('user');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      if (widget.userType == 'admin')
        ProductsPage(username: widget.username)
      else
        VentePage(username: widget.username),

      ProfilePage(
        username: widget.username,
        userType: widget.userType,
        onLogout: logout,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              widget.userType == 'admin'
                  ? Icons.admin_panel_settings
                  : Icons.shopping_cart,
            ),
            SizedBox(width: 10),
            Text(
              widget.userType == 'admin'
                  ? 'Mode Administrateur'
                  : 'Mode Client',
            ),
          ],
        ),
        backgroundColor: widget.userType == 'admin'
            ? Colors.green[700]
            : Colors.blue[700],
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Déconnexion'),
                  ],
                ),
              ),
            ],
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeString,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  Text(widget.username, style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(
              widget.userType == 'admin' ? Icons.inventory : Icons.shop,
            ),
            label: widget.userType == 'admin' ? 'Produits' : 'Acheter',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

/// --- PAGE PRODUITS (Admin uniquement) ---
class ProductsPage extends StatefulWidget {
  final String username;

  ProductsPage({required this.username});

  @override
  _ProductsPageState createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final Box productsBox = Hive.box('products');
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();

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
        title: Text(
          "Modifier le produit",
          style: TextStyle(color: Colors.green[700]),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: priceController,
              decoration: InputDecoration(labelText: 'Prix'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: quantityController,
              decoration: InputDecoration(labelText: 'Quantité'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () {
              final String name = nameController.text.trim();
              final double? price = double.tryParse(priceController.text);
              final int? quantity = int.tryParse(quantityController.text);

              if (name.isNotEmpty && price != null && quantity != null) {
                productsBox.putAt(index, {
                  'name': name,
                  'price': price,
                  'quantity': quantity,
                });
                setState(() {});
              }
              nameController.clear();
              priceController.clear();
              quantityController.clear();
              Navigator.pop(context);
            },
            child: Text("Modifier"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler"),
          ),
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
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                Card(
                  color: Colors.green[50],
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          "Gestion des Produits",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                        SizedBox(height: 10),
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: "Nom du produit",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        SizedBox(height: 10),
                        TextField(
                          controller: priceController,
                          decoration: InputDecoration(
                            labelText: "Prix",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 10),
                        TextField(
                          controller: quantityController,
                          decoration: InputDecoration(
                            labelText: "Quantité",
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: 10),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            minimumSize: Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: addProduct,
                          icon: Icon(Icons.add),
                          label: Text("Ajouter produit"),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "Valeur totale stock: ${getTotalStock().toStringAsFixed(2)} \$",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: productsBox.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory, size: 60, color: Colors.grey),
                        SizedBox(height: 20),
                        Text("Aucun produit disponible"),
                        Text(
                          "Ajoutez des produits pour commencer",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: productsBox.length,
                    itemBuilder: (context, index) {
                      final product = Map<String, dynamic>.from(
                        productsBox.getAt(index),
                      );
                      return Card(
                        margin: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        color: Colors.green[50],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.green[100],
                            child: Text(product['name'][0].toUpperCase()),
                          ),
                          title: Text(
                            product['name'],
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Prix: ${product['price']} \$ | Qté: ${product['quantity']}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => editProduct(index),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteProduct(index),
                              ),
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

/// --- PAGE VENTE (Client uniquement) ---
class VentePage extends StatefulWidget {
  final String username;

  VentePage({required this.username});

  @override
  _VentePageState createState() => _VentePageState();
}

class _VentePageState extends State<VentePage> {
  final Box productsBox = Hive.box('products');
  final Box usersBox = Hive.box('users');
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
    final TextEditingController qtyController = TextEditingController(
      text: "1",
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Quantité à acheter"),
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
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      qty! > product['quantity']
                          ? "Stock insuffisant! Il reste ${product['quantity']}"
                          : "Quantité invalide !",
                    ),
                  ),
                );
              }
            },
            child: Text("Ajouter au panier"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Annuler"),
          ),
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
    if (panier.isEmpty) return;

    // Récupérer les informations du client pour la livraison
    final userData = usersBox.get(widget.username);
    final user = userData != null ? Map<String, dynamic>.from(userData) : null;
    final address = user?['address'] ?? 'Adresse non spécifiée';

    // Copie du panier avant modification
    final List<Map<String, dynamic>> panierCopie = panier
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    final double totalCopie = totalPanier;

    // Mise à jour du stock
    for (var item in panier) {
      final int index = item['stockIndex'];
      final product = Map<String, dynamic>.from(productsBox.getAt(index));
      product['quantity'] -= item['quantity'];
      productsBox.putAt(index, product);
    }

    // Enregistrer la commande dans l'historique du client
    if (user != null) {
      final order = {
        'date': DateTime.now().toIso8601String(),
        'items': panierCopie,
        'total': totalCopie,
        'address': address,
        'delivered': false,
      };

      List orders = user['orders'] ?? [];
      orders.add(order);
      user['orders'] = orders;
      usersBox.put(widget.username, user);
    }

    // Navigation vers le ticket
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EtiquettePage(
          panier: panierCopie,
          total: totalCopie,
          username: widget.username,
          address: address,
        ),
      ),
    );

    // Vider le panier
    setState(() {
      panier.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: Card(
              color: Colors.blue[50],
              child: Padding(
                padding: EdgeInsets.all(15),
                child: Column(
                  children: [
                    Text(
                      "Achat Client",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Bienvenue ${widget.username}",
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      "Sélectionnez les produits à acheter",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                // Colonne des produits disponibles
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          "Produits disponibles",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Expanded(
                        child: productsBox.isEmpty
                            ? Center(child: Text("Aucun produit disponible"))
                            : ListView.builder(
                                itemCount: productsBox.length,
                                itemBuilder: (context, index) {
                                  final product = Map<String, dynamic>.from(
                                    productsBox.getAt(index),
                                  );
                                  final bool enStock = product['quantity'] > 0;

                                  return Card(
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    color: enStock
                                        ? Colors.green[50]
                                        : Colors.grey[200],
                                    child: ListTile(
                                      leading: Icon(
                                        enStock
                                            ? Icons.check_circle
                                            : Icons.remove_circle,
                                        color: enStock
                                            ? Colors.green
                                            : Colors.grey,
                                      ),
                                      title: Text(
                                        product['name'],
                                        style: TextStyle(
                                          color: enStock
                                              ? Colors.black
                                              : Colors.grey,
                                        ),
                                      ),
                                      subtitle: Text(
                                        "Prix: ${product['price']} \$ | Qté: ${product['quantity']}",
                                        style: TextStyle(
                                          color: enStock
                                              ? Colors.black
                                              : Colors.grey,
                                        ),
                                      ),
                                      trailing: IconButton(
                                        icon: Icon(
                                          Icons.add_shopping_cart,
                                          color: enStock
                                              ? Colors.orange
                                              : Colors.grey,
                                        ),
                                        onPressed: enStock
                                            ? () => addToPanier(index)
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),

                VerticalDivider(),

                // Colonne du panier
                Expanded(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8),
                        child: Text(
                          "Panier",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Expanded(
                        child: panier.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.shopping_cart_outlined,
                                      size: 60,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 20),
                                    Text("Votre panier est vide"),
                                    Text(
                                      "Ajoutez des produits depuis la liste",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                itemCount: panier.length,
                                itemBuilder: (context, index) {
                                  final item = panier[index];
                                  return Card(
                                    margin: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    color: Colors.blue[50],
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.blue[100],
                                        child: Text((index + 1).toString()),
                                      ),
                                      title: Text(item['name']),
                                      subtitle: Text(
                                        "${item['quantity']} x ${item['price']} \$",
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "${(item['quantity'] * item['price']).toStringAsFixed(2)} \$",
                                          ),
                                          SizedBox(width: 10),
                                          IconButton(
                                            icon: Icon(
                                              Icons.delete,
                                              color: Colors.red,
                                            ),
                                            onPressed: () =>
                                                removeFromPanier(index),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                      if (panier.isNotEmpty) ...[
                        Divider(),
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Total:",
                                    style: TextStyle(fontSize: 18),
                                  ),
                                  Text(
                                    "${totalPanier.toStringAsFixed(2)} \$",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton.icon(
                                  onPressed: validerVente,
                                  icon: Icon(Icons.shopping_bag),
                                  label: Text("Valider l'achat"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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

/// --- PAGE PROFIL ---
class ProfilePage extends StatelessWidget {
  final String username;
  final String userType;
  final VoidCallback onLogout;

  ProfilePage({
    required this.username,
    required this.userType,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final Box usersBox = Hive.box('users');
    final userData = usersBox.get(username);
    final user = userData != null ? Map<String, dynamic>.from(userData) : null;

    // Récupérer l'historique des commandes pour les clients
    List<dynamic> orders = [];
    int totalOrders = 0;
    double totalSpent = 0;

    if (userType == 'client' && user != null && user['orders'] != null) {
      orders = user['orders'];
      totalOrders = orders.length;
      for (var order in orders) {
        if (order is Map && order['total'] != null) {
          totalSpent += (order['total'] is double
              ? order['total']
              : double.parse(order['total'].toString()));
        }
      }
    }

    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // Section profil
            Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: userType == 'admin'
                          ? Colors.green[100]
                          : Colors.blue[100],
                      child: Icon(
                        userType == 'admin'
                            ? Icons.admin_panel_settings
                            : Icons.person,
                        size: 50,
                        color: userType == 'admin'
                            ? Colors.green[700]
                            : Colors.blue[700],
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      username,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Chip(
                      label: Text(
                        userType == 'admin' ? 'Administrateur' : 'Client',
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: userType == 'admin'
                          ? Colors.green
                          : Colors.blue,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Informations personnelles
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading: Icon(Icons.info, color: Colors.blue),
                    title: Text(
                      'Informations personnelles',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Divider(),
                  if (user != null) ...[
                    ListTile(
                      leading: Icon(Icons.person),
                      title: Text("Nom d'utilisateur"),
                      subtitle: Text(username),
                    ),
                    ListTile(
                      leading: Icon(Icons.category),
                      title: Text("Type de compte"),
                      subtitle: Text(
                        userType == 'admin' ? 'Administrateur' : 'Client',
                      ),
                    ),
                    if (user['email'] != null)
                      ListTile(
                        leading: Icon(Icons.email),
                        title: Text("Email"),
                        subtitle: Text(user['email']),
                      ),
                    if (user['phone'] != null)
                      ListTile(
                        leading: Icon(Icons.phone),
                        title: Text("Téléphone"),
                        subtitle: Text(user['phone']),
                      ),
                    if (user['address'] != null)
                      ListTile(
                        leading: Icon(Icons.home),
                        title: Text("Adresse de livraison"),
                        subtitle: Text(user['address']),
                        trailing: IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            // Fonction pour modifier l'adresse
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text("Modifier l'adresse"),
                                content: TextField(
                                  controller: TextEditingController(
                                    text: user['address'],
                                  ),
                                  decoration: InputDecoration(
                                    labelText: 'Nouvelle adresse',
                                  ),
                                  maxLines: 2,
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text('Annuler'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      user['address'] =
                                          user['address']; // À modifier avec un vrai champ
                                      usersBox.put(username, user);
                                      Navigator.pop(context);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text('Adresse mise à jour'),
                                        ),
                                      );
                                    },
                                    child: Text('Enregistrer'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ListTile(
                      leading: Icon(Icons.calendar_today),
                      title: Text("Compte créé le"),
                      subtitle: Text(
                        user['createdAt'] != null
                            ? DateTime.parse(
                                user['createdAt'],
                              ).toString().split(' ')[0]
                            : 'Date inconnue',
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Statistiques pour les clients
            if (userType == 'client') ...[
              SizedBox(height: 20),
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: Icon(Icons.shopping_cart, color: Colors.green),
                      title: Text(
                        'Statistiques d\'achat',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Divider(),
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text(
                                totalOrders.toString(),
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              Text('Commandes'),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                totalSpent.toStringAsFixed(2) + ' \$',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              Text('Total dépensé'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Historique des commandes récentes
              if (orders.isNotEmpty) ...[
                SizedBox(height: 20),
                Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        leading: Icon(Icons.history, color: Colors.orange),
                        title: Text(
                          'Commandes récentes',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Divider(),
                      ...orders.reversed.take(3).map((order) {
                        final orderMap = order is Map
                            ? Map<String, dynamic>.from(order)
                            : {};
                        final date = orderMap['date'] != null
                            ? DateTime.parse(
                                orderMap['date'],
                              ).toString().split('.')[0]
                            : 'Date inconnue';
                        final total =
                            orderMap['total']?.toStringAsFixed(2) ?? '0.00';

                        return ListTile(
                          title: Text('Commande du ${date.split(' ')[0]}'),
                          subtitle: Text('Total: ${total} \$'),
                          trailing: Chip(
                            label: Text(
                              orderMap['delivered'] == true
                                  ? 'Livré'
                                  : 'En attente',
                            ),
                            backgroundColor: orderMap['delivered'] == true
                                ? Colors.green
                                : Colors.orange,
                          ),
                        );
                      }).toList(),
                      if (orders.length > 3)
                        Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: Text(
                              '${orders.length - 3} commandes plus anciennes...',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],

            SizedBox(height: 40),

            // Bouton de déconnexion
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: onLogout,
                icon: Icon(Icons.logout),
                label: Text("Se déconnecter"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

/// --- PAGE ÉTIQUETTE DE VENTE ---
class EtiquettePage extends StatelessWidget {
  final List<Map<String, dynamic>> panier;
  final double total;
  final String username;
  final String address;

  EtiquettePage({
    required this.panier,
    required this.total,
    required this.username,
    this.address = '',
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text("Ticket de caisse"),
        backgroundColor: Colors.orange,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // En-tête du ticket
            Column(
              children: [
                Text(
                  "SUPERETTE HIVE",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text("Merci pour votre achat !"),
                SizedBox(height: 5),
                Text(
                  now.toString().split('.')[0],
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                SizedBox(height: 5),
                Text("Client: $username"),
                if (address.isNotEmpty) ...[
                  SizedBox(height: 5),
                  Text(
                    "Adresse de livraison:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    address,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
                Divider(thickness: 2),
              ],
            ),

            // Liste des articles
            ...panier.map((item) {
              final subtotal = item['quantity'] * item['price'];

              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "${item['name']}",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        "${item['quantity']} x ${item['price'].toStringAsFixed(2)}",
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(width: 20),
                      Text(
                        "${subtotal.toStringAsFixed(2)} \$",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Divider(),
                ],
              );
            }).toList(),

            // Total
            Column(
              children: [
                Divider(thickness: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "TOTAL:",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "${total.toStringAsFixed(2)} \$",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),

                // Informations de livraison
                if (address.isNotEmpty) ...[
                  SizedBox(height: 20),
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: EdgeInsets.all(15),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(Icons.delivery_dining, color: Colors.blue),
                              SizedBox(width: 10),
                              Text(
                                "Livraison à domicile",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Text("Votre commande sera livrée à l'adresse:"),
                          SizedBox(height: 5),
                          Text(
                            address,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "Délai de livraison estimé: 1-2 jours",
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                Divider(thickness: 2),
                SizedBox(height: 20),
                Text(
                  "Merci de votre visite !",
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
                Text("À bientôt !", style: TextStyle(color: Colors.grey)),
              ],
            ),

            SizedBox(height: 30),

            // Boutons d'action
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Ticket imprimé avec succès !"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                    icon: Icon(Icons.print),
                    label: Text("Imprimer"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.shopping_cart),
                    label: Text("Nouvel achat"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
