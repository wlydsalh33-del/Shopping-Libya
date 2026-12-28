
import 'package:flutter/material.dart';

void main() {
  runApp(const ShoppingLibya());
}

const navy = Color(0xFF172B4D);
const gold = Color(0xFFFFB547);

class ShoppingLibya extends StatelessWidget {
  const ShoppingLibya({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SHOPPING LIBYA',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        scaffoldBackgroundColor: const Color(0xFFF5F6F8),
        fontFamily: 'Roboto',
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  final String name;
  final String category;
  final int price;
  final IconData icon;

  const Product(this.name, this.category, this.price, this.icon);
}

const products = [
  Product('ساعة أنيقة', 'إلكترونيات', 120, Icons.watch),
  Product('حقيبة نسائية', 'أزياء', 85, Icons.shopping_bag),
  Product('طقم أكواب', 'منزل', 45, Icons.coffee),
  Product('عطر فاخر', 'عطور', 150, Icons.spa),
  Product('سماعات لاسلكية', 'إلكترونيات', 95, Icons.headphones),
  Product('قطعة حرف يدوية', 'حرف يدوية', 60, Icons.brush),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  String selectedCategory = 'الكل';
  final List<Product> cart = [];

  final categories = [
    'الكل',
    'منسوجات ومنزل',
    'قهوة ومأكولات',
    'أزياء',
    'حرف يدوية',
    'إلكترونيات وهواتف',
    'مطاعم ووجبات',
    'مواد غذائية',
    'عطور وتجميل',
  ];

  @override
  Widget build(BuildContext context) {
    final visibleProducts = selectedCategory == 'الكل'
        ? products
        : products.where((p) {
            return p.category == selectedCategory ||
                (selectedCategory == 'إلكترونيات وهواتف' &&
                    p.category == 'إلكترونيات') ||
                (selectedCategory == 'منسوجات ومنزل' &&
                    p.category == 'منزل') ||
                (selectedCategory == 'عطور وتجميل' &&
                    p.category == 'عطور');
          }).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          title: const Text(
            'SHOPPING LIBYA',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () {
                setState(() => selectedIndex = 2);
              },
            ),
            Center(child: Text('${cart.length}  ')),
          ],
        ),
        body: selectedIndex == 0
            ? homeContent(visibleProducts)
            : selectedIndex == 1
                ? const Center(child: Text('المحلات المشاركة قريباً'))
                : selectedIndex == 2
                    ? cartContent()
                    : const Center(child: Text('حسابي')),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: selectedIndex,
          selectedItemColor: navy,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          onTap: (index) => setState(() => selectedIndex = index),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home), label: 'الرئيسية'),
            BottomNavigationBarItem(
                icon: Icon(Icons.store), label: 'المحلات'),
            BottomNavigationBarItem(
                icon: Icon(Icons.shopping_cart), label: 'السلة'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person), label: 'حسابي'),
          ],
        ),
      ),
    );
  }

  Widget homeContent(List<Product> visibleProducts) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('أهلاً بك في',
                  style: TextStyle(color: Colors.white70, fontSize: 16)),
              SizedBox(height: 8),
              Text('SHOPPING LIBYA',
                  style: TextStyle(
                      color: gold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('اكتشف المحلات والمنتجات في ليبيا',
                  style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('الأقسام',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 45,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories.map((category) {
              final selected = selectedCategory == category;
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  selectedColor: gold,
                  onSelected: (_) {
                    setState(() => selectedCategory = category);
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),
        const Text('منتجات مميزة',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: visibleProducts.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.78,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final product = visibleProducts[index];
            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(product.icon, size: 55, color: navy),
                    const SizedBox(height: 12),
                    Text(product.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('${product.price} د.ل',
                        style: const TextStyle(color: navy)),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          setState(() => cart.add(product));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('تمت إضافة المنتج إلى السلة')),
                          );
                        },
                        child: const Text('أضف إلى السلة'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget cartContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('سلة المشتريات',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        if (cart.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: Text('السلة فارغة')),
          ),
        ...cart.map((product) => Card(
              child: ListTile(
                leading: Icon(product.icon, color: navy),
                title: Text(product.name),
                subtitle: Text('${product.price} د.ل'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    setState(() => cart.remove(product));
                  },
                ),
              ),
            )),
        if (cart.isNotEmpty)
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('نظام الطلب والتوصيل سيُجهّز لاحقاً')),
              );
            },
            child: const Text('اطلب الآن'),
          ),
      ],
    );
  }
}
