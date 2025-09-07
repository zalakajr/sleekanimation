import 'package:flutter/material.dart';
import 'dart:math';

import 'package:sleekanimation/product_view.dart';

void main() => runApp(const ProductShowcaseApp());

class ProductShowcaseApp extends StatelessWidget {
  const ProductShowcaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Interactive Product Showcase',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ProductShowcase(),
    );
  }
}

