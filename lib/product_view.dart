import 'package:flutter/material.dart';
import 'dart:math';

import 'package:flutter/services.dart';

class Product {
  final String name;
  final List<String> images;
  final List<Color> colors;
  final List<String> sizes;

  Product({
    required this.name,
    required this.images,
    required this.colors,
    required this.sizes,
  });
}

class ProductShowcase extends StatefulWidget {
  const ProductShowcase({super.key});

  @override
  State<ProductShowcase> createState() => _ProductShowcaseState();
}

class _ProductShowcaseState extends State<ProductShowcase>
    with TickerProviderStateMixin {
  late AnimationController _flipController;
  late AnimationController _zoomController;
  bool _isFront = true;

  int _selectedColorIndex = 0;
  int _selectedSizeIndex = 0;

  final List<Product> _products = [
    Product(
      name: "Cool Sneakers",
      images: [
        "https://picsum.photos/400?random=1",
        "https://picsum.photos/400?random=2",
        "https://picsum.photos/400?random=3",
      ],
      colors: [Colors.red, Colors.blue, Colors.green],
      sizes: ["S", "M", "L", "XL"],
    ),
    Product(
      name: "Urban Shoes",
      images: [
        "https://picsum.photos/400?random=4",
        "https://picsum.photos/400?random=5",
        "https://picsum.photos/400?random=6",
      ],
      colors: [Colors.blue, Colors.orange, Colors.purple],
      sizes: ["7", "8", "9", "10"],
    ),
    Product(
      name: "Urban Shoes",
      images: [
        "https://picsum.photos/400?random=4",
        "https://picsum.photos/400?random=5",
        "https://picsum.photos/400?random=6",
      ],
      colors: [Colors.pinkAccent, Colors.orange, Colors.purple],
      sizes: ["7", "8", "9", "10"],
    ),
    Product(
      name: "Urban Shoes",
      images: [
        "https://picsum.photos/400?random=4",
        "https://picsum.photos/400?random=5",
        "https://picsum.photos/400?random=6",
      ],
      colors: [Colors.deepOrange, Colors.orange, Colors.purple],
      sizes: ["7", "8", "9", "10"],
    ),
    Product(
      name: "Urban Shoes",
      images: [
        "https://picsum.photos/400?random=4",
        "https://picsum.photos/400?random=5",
        "https://picsum.photos/400?random=6",
      ],
      colors: [Colors.purple, Colors.orange, Colors.purpleAccent],
      sizes: ["7", "8", "9", "10"],
    ),
  ];

  int _currentProductIndex = 0;

  @override
  void initState() {
    super.initState();
    _flipController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _zoomController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  }

  @override
  void dispose() {
    _flipController.dispose();
    _zoomController.dispose();
    super.dispose();
  }

  void _flipCard() {
    HapticFeedback.lightImpact();
    if (_isFront) {
      _flipController.forward();
    } else {
      _flipController.reverse();
    }
    setState(() {
      _isFront = !_isFront;
    });
  }

  void _zoomCard() {
    if (_zoomController.status == AnimationStatus.completed) {
      _zoomController.reverse();
    } else {
      _zoomController.forward();
    }
  }

  void _changeColor(int index) {
    setState(() => _selectedColorIndex = index);
  }

  void _changeSize(int index) {
    setState(() => _selectedSizeIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final product = _products[_currentProductIndex];

    final flipAnimation =
        Tween<double>(begin: 0, end: pi).animate(CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeOutBack,
    ));

    final zoomAnimation =
        Tween<double>(begin: 1.0, end: 1.08).animate(CurvedAnimation(
      parent: _zoomController,
      curve: Curves.easeInOut,
    ));

    return Scaffold(
      backgroundColor: product.colors[_selectedColorIndex].withOpacity(0.1),
      appBar: AppBar(
        backgroundColor: product.colors[_selectedColorIndex],
        title: const Text("Product Card Showcase",style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: PageView.builder(
        itemCount: _products.length,
        onPageChanged: (index) {
          setState(() {
            _currentProductIndex = index;
            _selectedColorIndex = 0;
            _selectedSizeIndex = 0;
          });
        },
        itemBuilder: (context, index) {
          return Center(
            child: GestureDetector(
              onTap: () {
                _flipCard();
                _zoomCard();
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: Listenable.merge([flipAnimation, zoomAnimation]),
                    builder: (context, child) {
                      final isFrontVisible = flipAnimation.value < pi / 2;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(flipAnimation.value)
                          ..scale(zoomAnimation.value)
                          ..rotateZ(_zoomController.value * 0.05), // tilt
                        child: isFrontVisible
                            ? _buildFront(product)
                            : Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()..rotateY(pi),
                                child: _buildBack(product),
                              ),
                      );
                    },
                  ),

                  SizedBox(height: 50,),

                  Text('Just Imagine a product in the card', style: TextStyle(color: Colors.white),)
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFront(Product product) {
    return Hero(
      tag: product.name,
      child: Container(
        width: 280,
        height: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              color: Colors.black26,
              offset: Offset(0, 6),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: child,
            ),
            child: Image.network(
              product.images[_selectedColorIndex],
              key: ValueKey<int>(_selectedColorIndex),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBack(Product product) {
    return Container(
      width: 280,
      height: 400,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(blurRadius: 16, color: Colors.black26, offset: Offset(0, 6))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text("Select color:"),
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              product.colors.length,
              (index) => GestureDetector(
                onTap: () => _changeColor(index),
                child: AnimatedScale(
                  scale: _selectedColorIndex == index ? 1.3 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: product.colors[index],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _selectedColorIndex == index
                            ? Colors.black
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text("Select size:"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: List.generate(
              product.sizes.length,
              (index) => ChoiceChip(
                label: Text(product.sizes[index]),
                selected: _selectedSizeIndex == index,
                onSelected: (_) => _changeSize(index),
                selectedColor: product.colors[_selectedColorIndex].withOpacity(0.2),
              ),
            ),
          ),
          const Spacer(),
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailPage(product: product),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: product.colors[_selectedColorIndex],
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text(
                "Buy Now",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ProductDetailPage extends StatelessWidget {
  final Product product;
  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        backgroundColor: Colors.black,
      ),
      body: Center(
        child: Hero(
          tag: product.name,
          child: Image.network(product.images.first, fit: BoxFit.cover),
        ),
      ),
    );
  }
}