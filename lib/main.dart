import 'package:flutter/material.dart';
import 'backend/backend_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendConfig.initialize();
  runApp(const ShoppingLibya());
}

const navy = Color(0xFF172B4D);
const gold = Color(0xFFFFB547);

class ShoppingLibya extends StatelessWidget {
  const ShoppingLibya({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SHOPPING LIBYA',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: navy),
          scaffoldBackgroundColor: const Color(0xFFF5F6F8),
          appBarTheme: const AppBarTheme(
            backgroundColor: navy,
            foregroundColor: Colors.white,
            centerTitle: false,
          ),
        ),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: StoreHome(),
        ),
      );
}

class Product {
  final String name, category, shop;
  final int price;
  final IconData icon;
  const Product(this.name, this.category, this.shop, this.price, this.icon);
}

const demoProducts = <Product>[
  Product('ساعة أنيقة', 'إلكترونيات وهواتف', 'متجر النخبة', 120, Icons.watch),
  Product('حقيبة نسائية', 'أزياء', 'لمسة أناقة', 85, Icons.shopping_bag),
  Product('طقم أكواب', 'منسوجات ومنزل', 'بيت العائلة', 45, Icons.coffee),
  Product('عطر فاخر', 'عطور وتجميل', 'عالم العطور', 150, Icons.spa),
  Product('سماعات لاسلكية', 'إلكترونيات وهواتف', 'متجر التقنية', 95, Icons.headphones),
  Product('قطعة حرف يدوية', 'حرف يدوية', 'صنع في ليبيا', 60, Icons.brush),
  Product('قهوة عربية', 'قهوة ومأكولات', 'محمصة المدينة', 35, Icons.local_cafe),
  Product('وجبة مشاوي', 'مطاعم ووجبات', 'مطعم الذوق', 42, Icons.restaurant),
];

class StoreHome extends StatefulWidget {
  const StoreHome({super.key});
  @override
  State<StoreHome> createState() => _StoreHomeState();
}

class _StoreHomeState extends State<StoreHome> {
  int tab = 0;
  String category = 'الكل';
  String query = '';
  final cart = <Product, int>{};
  final searchController = TextEditingController();

  static const categories = [
    'الكل', 'منسوجات ومنزل', 'قهوة ومأكولات', 'أزياء',
    'حرف يدوية', 'إلكترونيات وهواتف', 'مطاعم ووجبات', 'عطور وتجميل'
  ];

  int get itemCount => cart.values.fold(0, (a, b) => a + b);
  int get total => cart.entries.fold(0, (a, e) => a + e.key.price * e.value);

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void add(Product p) {
    setState(() => cart[p] = (cart[p] ?? 0) + 1);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تمت إضافة ${p.name} إلى السلة'), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = demoProducts.where((p) {
      final categoryMatch = category == 'الكل' || p.category == category;
      final searchMatch = p.name.contains(query) || p.shop.contains(query);
      return categoryMatch && searchMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SHOPPING LIBYA', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: 'سلة المشتريات',
            onPressed: () => setState(() => tab = 2),
            icon: Badge(
              isLabelVisible: itemCount > 0,
              label: Text('$itemCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          _home(filtered),
          _shops(),
          _cart(),
          _account(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.store), label: 'المحلات'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), selectedIcon: Icon(Icons.shopping_cart), label: 'السلة'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
    );
  }

  Widget _home(List<Product> products) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: navy, borderRadius: BorderRadius.circular(18)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('أهلاً بك في', style: TextStyle(color: Colors.white70)),
          SizedBox(height: 6),
          Text('SHOPPING LIBYA', style: TextStyle(color: gold, fontSize: 25, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('تسوّق من المحلات والمطاعم الليبية في مكان واحد', style: TextStyle(color: Colors.white)),
        ]),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: searchController,
        onChanged: (v) => setState(() => query = v.trim()),
        decoration: InputDecoration(
          hintText: 'ابحث عن منتج أو متجر',
          prefixIcon: const Icon(Icons.search),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
      ),
      const SizedBox(height: 18),
      const Text('تصفح الأقسام', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      SizedBox(height: 42, child: ListView(
        scrollDirection: Axis.horizontal,
        children: categories.map((c) => Padding(
          padding: const EdgeInsets.only(left: 8),
          child: ChoiceChip(label: Text(c), selected: category == c,
            selectedColor: gold, onSelected: (_) => setState(() => category = c)),
        )).toList(),
      )),
      const SizedBox(height: 16),
      Text(category == 'الكل' ? 'منتجات مميزة' : category,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      if (products.isEmpty)
        const Padding(padding: EdgeInsets.all(30), child: Center(child: Text('لا توجد نتائج مطابقة'))),
      GridView.builder(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: .72, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemBuilder: (context, i) {
          final p = products[i];
          return Card(
            color: Colors.white, clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(padding: const EdgeInsets.all(12), child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: Center(child: Icon(p.icon, size: 62, color: navy))),
                Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(p.shop, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 5),
                Text('${p.price} د.ل', style: const TextStyle(color: navy, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: navy),
                  onPressed: () => add(p),
                  child: const Text('أضف إلى السلة'),
                ),
              ],
            )),
          );
        },
      ),
    ],
  );

  Widget _shops() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('المحلات والمطاعم', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('نماذج استرشادية للواجهة — ستظهر المحلات الحقيقية بعد ربط قاعدة البيانات ومراجعة الحسابات.'),
      for (final s in ['متجر النخبة', 'لمسة أناقة', 'بيت العائلة', 'محمصة المدينة', 'مطعم الذوق'])
        Card(child: ListTile(leading: const CircleAvatar(backgroundColor: gold, child: Icon(Icons.store, color: navy)),
          title: Text(s), subtitle: const Text('متجر تجريبي'), trailing: const Icon(Icons.chevron_left))),
    ],
  );

  Widget _cart() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('سلة المشتريات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      if (cart.isEmpty)
        const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('السلة فارغة حالياً'))),
      ...cart.entries.map((e) => Card(child: ListTile(
        leading: Icon(e.key.icon, color: navy),
        title: Text(e.key.name),
        subtitle: Text('${e.key.price} د.ل × ${e.value}'),
        trailing: Wrap(mainAxisSize: MainAxisSize.min, children: [
          IconButton(onPressed: () => setState(() {
            if (e.value <= 1) { cart.remove(e.key); } else { cart[e.key] = e.value - 1; }
          }), icon: const Icon(Icons.remove_circle_outline)),
          IconButton(onPressed: () => setState(() => cart.remove(e.key)), icon: const Icon(Icons.delete_outline)),
        ]),
      ))),
      if (cart.isNotEmpty) ...[
        const Divider(height: 28),
        Text('الإجمالي: $total د.ل', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: navy, padding: const EdgeInsets.all(14)),
          onPressed: _checkout,
          child: const Text('متابعة إتمام الطلب'),
        ),
      ],
    ],
  );

  void _checkout() {
    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('بيانات التوصيل'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'الاسم')),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'رقم الهاتف')),
        TextField(controller: address, decoration: const InputDecoration(labelText: 'عنوان التوصيل')),
        const SizedBox(height: 8),
        const Text('هذه معاينة محلية؛ إرسال الطلب الفعلي يحتاج ربط الخادم.'),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
        FilledButton(onPressed: () {
          if (name.text.trim().isEmpty || phone.text.trim().isEmpty || address.text.trim().isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تعبئة جميع البيانات')));
            return;
          }
          Navigator.pop(dialogContext);
          showDialog(context: context, builder: (_) => AlertDialog(
            title: const Text('تم تجهيز بيانات الطلب'),
            content: const Text('لم يتم إرسال الطلب إلى متجر أو مندوب. يلزم تفعيل الخادم أولاً.'),
            actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))],
          ));
        }, child: const Text('تأكيد')),
      ],
    ));
  }

  Widget _account() => ListView(padding: const EdgeInsets.all(16), children: const [
    Text('حسابي', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    SizedBox(height: 12),
    Card(child: ListTile(leading: Icon(Icons.person_outline), title: Text('حساب المتسوق'), subtitle: Text('تسجيل الدخول وإنشاء الحساب سيتم تفعليهما عند ربط خدمة المستخدمين.'))),
    Card(child: ListTile(leading: Icon(Icons.storefront), title: Text('أصحاب المحلات'), subtitle: Text('التسجيل مجاني في البداية، وتفعيل الحساب بموافقة مالك التطبيق.'))),
    Card(child: ListTile(leading: Icon(Icons.delivery_dining), title: Text('مندوبو التوصيل'), subtitle: Text('التسجيل مجاني في البداية، وتفعيل الحساب بموافقة مالك التطبيق.'))),
    Card(child: ListTile(leading: Icon(Icons.admin_panel_settings), title: Text('إدارة التطبيق'), subtitle: Text('لوحة المالك والصلاحيات تحتاج خادماً آمناً قبل التشغيل الفعلي.'))),
  ]);
}
