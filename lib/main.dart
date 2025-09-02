import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

// ---------------------------
// ROTAS
// ---------------------------
class AppRoutes {
  static const home = '/';
  static const details = '/details';

  static Map<String, WidgetBuilder> get routes {
    return {
      home: (context) => const ProductListScreen(),
      details: (context) => const ProductDetailScreen(),
    };
  }
}

// ---------------------------
// MODELO DE PRODUTO
// ---------------------------
class Product {
  final int id;
  final String imagem;
  final String nome;
  final String descricao;
  final double preco;

  Product({
    required this.id,
    required this.imagem,
    required this.nome,
    required this.descricao,
    required this.preco,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      imagem: json['imagem'],
      nome: json['nome'],
      descricao: json['descricao'],
      preco: (json['preco'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagem': imagem,
        'nome': nome,
        'descricao': descricao,
        'preco': preco,
      };
}

// ---------------------------
// APP PRINCIPAL
// ---------------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Produtos',
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.home,
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ---------------------------
// TELA DE LISTA
// ---------------------------
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Product> products = [];
  Product? lastViewed;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadLastViewed();
  }

  Future<void> _loadProducts() async {
    final String jsonString =
        await rootBundle.loadString('assets/data/products.json');
    final List<dynamic> jsonList = json.decode(jsonString);
    setState(() {
      products = jsonList.map((json) => Product.fromJson(json)).toList();
    });
  }

  Future<void> _loadLastViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final String? productJson = prefs.getString('lastViewedProduct');
    if (productJson != null) {
      final Map<String, dynamic> jsonMap = json.decode(productJson);
      setState(() {
        lastViewed = Product.fromJson(jsonMap);
      });
    }
  }

  Future<void> _saveLastViewed(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastViewedProduct', json.encode(product.toJson()));
  }

  void _openDetails(Product product) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.details,
      arguments: product,
    );
    await _saveLastViewed(product);
    _loadLastViewed();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produtos Genéricos'),
        backgroundColor: Colors.grey,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Último produto visto',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          LastViewedCard(
            product: lastViewed,
            onTap: () {
              if (lastViewed != null) {
                _openDetails(lastViewed!);
              }
            },
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  product: products[index],
                  onTap: () => _openDetails(products[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------
// WIDGET: CARD ÚLTIMO PRODUTO
// ---------------------------
class LastViewedCard extends StatelessWidget {
  final Product? product;
  final VoidCallback? onTap;

  const LastViewedCard({super.key, this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    if (product == null) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Image.asset(
          product!.imagem,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
        title: Text(product!.nome),
        subtitle: Text(product!.descricao),
        onTap: onTap,
      ),
    );
  }
}

// ---------------------------
// WIDGET: CARD PRODUTO
// ---------------------------
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Image.asset(
          product.imagem,
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        ),
        title: Text(product.nome),
        subtitle: Text(product.descricao),
        onTap: onTap,
      ),
    );
  }
}

// ---------------------------
// TELA DE DETALHES
// ---------------------------
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final product = ModalRoute.of(context)!.settings.arguments as Product;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.nome),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              product.imagem,
              width: 50,
              height: 50,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 16),
            Text(
              product.nome,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              product.descricao,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              'Preço: R\$ ${product.preco.toStringAsFixed(2)}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.green[700]),
            ),
          ],
        ),
      ),
    );
  }
}