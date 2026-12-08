import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ============================================================================
// [CH 2 / CH 7] DATA MODEL CLASS (Blueprint)
// ============================================================================
class Product {
  final String name;
  final double price;
  final IconData icon; // Guna String image kalau soalan pakai Image.asset

  Product({
    required this.name,
    required this.price,
    required this.icon,
  });
}

// ============================================================================
// [CH 5 / LAB 4A] PROVIDER STATE MODEL (App-Wide Shared State)
// ============================================================================
class AppProvider extends ChangeNotifier {
  int cartCount = 0;
  bool isDarkMode = false;

  void addItem() {
    cartCount++;
    notifyListeners(); // Broadcast update ke semua widget yang watch/Consumer
  }

  void removeItem() {
    if (cartCount > 0) {
      cartCount--;
      notifyListeners();
    }
  }

  void toggleTheme(bool value) {
    isDarkMode = value;
    notifyListeners();
  }
}

// ============================================================================
// [MAIN ENTRY POINT] ChangeNotifierProvider + MaterialApp + Theme + Named Routes
// ============================================================================
void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: const MyReferenceApp(),
    ),
  );
}

class MyReferenceApp extends StatelessWidget {
  const MyReferenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    // context.watch() -> baca data & auto-rebuild bila berubah
    final isDark = context.watch<AppProvider>().isDarkMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CSM3114 Lab Test Reference',
      theme: isDark ? ThemeData.dark() : ThemeData.light(),
      // Named Routes (CH 4 / Lab 3)
      initialRoute: '/',
      routes: {
        '/': (context) => const MainHubScreen(),
        '/about': (context) => const AboutScreen(),
        '/tabs': (context) => const TabBarDemoScreen(),
      },
    );
  }
}

// ============================================================================
// [CH 4 / LAB 3B] MAIN HUB: Scaffold + AppBar + Drawer + BottomNavigationBar
// ============================================================================
class MainHubScreen extends StatefulWidget {
  const MainHubScreen({super.key});

  @override
  State<MainHubScreen> createState() => _MainHubScreenState();
}

class _MainHubScreenState extends State<MainHubScreen> {
  int _selectedIndex = 0;

  // Senarai screen untuk BottomNavigationBar
  final List<Widget> _pages = const [
    LayoutNavPage(),   // Tab 0: Ch 3 & Ch 4 (Layouts, Gestures, Navigator)
    StateDemoPage(),   // Tab 1: Ch 5 (setState & Provider)
    FormDemoPage(),    // Tab 2: Ch 6 (TextField, Form, Validation, SnackBar, Dialog)
    ListCrudPage(),    // Tab 3: Ch 7 (ListView, GridView, Separated, CRUD)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CSM3114 Reference'),
        actions: const [
          CartBadge(), // Contoh widget luar baca Provider
        ],
      ),

      // ---------------- DRAWER (CH 4 / LAB 3) ----------------
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Alex Tan'),
              accountEmail: Text('alex@umt.edu.my'),
              currentAccountPicture: CircleAvatar(
                child: Icon(Icons.person),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context), // Tutup drawer dulu
            ),
            ListTile(
              leading: const Icon(Icons.tab),
              title: const Text('TabBar Demo (Ch 4)'),
              onTap: () {
                Navigator.pop(context); // Wajib tutup drawer sebelum push
                Navigator.pushNamed(context, '/tabs');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About UMT (Named Route)'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/about');
              },
            ),
          ],
        ),
      ),

      // ---------------- BODY ----------------
      body: _pages[_selectedIndex],

      // ---------------- BOTTOM NAVIGATION BAR (CH 4 / LAB 3) ----------------
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Wajib kalau item > 3
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Layout'),
          BottomNavigationBarItem(icon: Icon(Icons.sync), label: 'State'),
          BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: 'Forms'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Lists'),
        ],
      ),
    );
  }
}

// Widget kecil dalam AppBar untuk demo Provider (Lab 4A)
class CartBadge extends StatelessWidget {
  const CartBadge({super.key});

  @override
  Widget build(BuildContext context) {
    int count = context.watch<AppProvider>().cartCount;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: Text(
          'Cart: $count',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// ============================================================================
// TAB 0: [CH 3 & CH 4] LAYOUTS, GESTURES, STYLING & NAVIGATOR PASSING DATA
// ============================================================================
class LayoutNavPage extends StatefulWidget {
  const LayoutNavPage({super.key});

  @override
  State<LayoutNavPage> createState() => _LayoutNavPageState();
}

class _LayoutNavPageState extends State<LayoutNavPage> {
  String _returnedResult = 'Tiada data return lagi';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. ROW + MAIN AXIS ALIGNMENT
          const Text('1. Row (spaceEvenly)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Container(width: 60, height: 60, color: Colors.red),
              Container(width: 60, height: 60, color: Colors.green),
              Container(width: 60, height: 60, color: Colors.blue),
            ],
          ),
          const SizedBox(height: 20),

          // 2. EXPANDED & FLEXIBLE (Elak overflow dalam Row)
          const Text('2. Expanded (flex 1 vs flex 2)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  height: 45,
                  color: Colors.teal,
                  alignment: Alignment.center,
                  child: const Text('Flex 1', style: TextStyle(color: Colors.white)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: Container(
                  height: 45,
                  color: Colors.indigo,
                  alignment: Alignment.center,
                  child: const Text('Flex 2 (2/3 Space)', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // 3. STACK + POSITIONED
          const Text('3. Stack & Positioned', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 260,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const Text('SALE 50%', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(Icons.star, color: Colors.red),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4. GESTUREDETECTOR + BOXDECORATION + BOXSHADOW (Topic 3)
          const Text('4. GestureDetector & BoxDecoration', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Center(
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Custom Button Tapped!')),
                );
              },
              child: Container(
                height: 50,
                width: 180,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.purple, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(4, 4)),
                  ],
                ),
                child: const Center(
                  child: Text(
                    'MyButton',
                    style: TextStyle(color: Colors.purple, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 5. NAVIGATOR PUSH (Pass Data Forward & Await Return Payload)
          const Text('5. Navigator push() & pop(result)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              // Tunggu data yang dipulangkan dari Navigator.pop(context, '...')
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ReturnDataScreen(title: 'Data Dari Home', id: 101),
                ),
              );
              if (result != null) {
                setState(() {
                  _returnedResult = result.toString();
                });
              }
            },
            child: const Text('Push & Tunggu Result'),
          ),
          const SizedBox(height: 8),
          Text('Result diterima: $_returnedResult', textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

// Screen kedua untuk demo Pass Data Forward & Return Data Backward (CH 4)
class ReturnDataScreen extends StatelessWidget {
  final String title;
  final int id;

  const ReturnDataScreen({super.key, required this.title, required this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('ID diterima: $id', style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context, 'Saved successfully (ID $id)!');
                }
              },
              child: const Text('Pop & Return Data'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TAB 1: [CH 5 / LAB 4A] STATE MANAGEMENT (Local setState vs Global Provider)
// ============================================================================
class StateDemoPage extends StatefulWidget {
  const StateDemoPage({super.key});

  @override
  State<StateDemoPage> createState() => _StateDemoPageState();
}

class _StateDemoPageState extends State<StateDemoPage> {
  // Local state variable (Jangan letak 'final')
  int _likes = 0;

  @override
  void initState() {
    super.initState(); // Wajib panggil dulu sekali masa widget dicipta
  }

  void _addLike() {
    setState(() {
      _likes++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDarkMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // BAHAGIAN A: LOCAL STATE (setState)
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('Local State (setState)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Icon(Icons.favorite, size: 50, color: Colors.red),
                  Text('Likes: $_likes', style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(onPressed: _addLike, child: const Text('Like')),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () => setState(() => _likes = 0),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // BAHAGIAN B: PROVIDER (Consumer + context.read)
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('App-Wide State (Provider)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  // Consumer -> hanya rebuild bahagian ini sahaja
                  Consumer<AppProvider>(
                    builder: (context, provider, child) {
                      return Text(
                        'Cart Count: ${provider.cartCount}',
                        style: const TextStyle(fontSize: 24, color: Colors.teal),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        // context.read() -> panggil method dalam onPressed tanpa rebuild button
                        onPressed: () => context.read<AppProvider>().addItem(),
                        child: const Text('+ Add Cart'),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: () => context.read<AppProvider>().removeItem(),
                        child: const Text('- Remove'),
                      ),
                    ],
                  ),
                  const Divider(height: 30),
                  // Theme Switch (Lab 4A1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(isDark ? 'Dark Mode: ON' : 'Dark Mode: OFF', style: const TextStyle(fontSize: 16)),
                      Switch(
                        value: isDark,
                        onChanged: (val) => context.read<AppProvider>().toggleTheme(val),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 2: [CH 6 / LAB 4B] USER INPUT, FORMS, VALIDATION, SNACKBAR & DIALOG
// ============================================================================
class FormDemoPage extends StatefulWidget {
  const FormDemoPage({super.key});

  @override
  State<FormDemoPage> createState() => _FormDemoPageState();
}

class _FormDemoPageState extends State<FormDemoPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _quickController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  bool _isObscured = true;
  String _quickText = '';
  String _savedSummary = '';

  @override
  void dispose() {
    // WAJIB dispose semua controller untuk elak memory leak (Ch 6)
    _quickController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Reset'),
        content: const Text('Are you sure you want to clear all fields?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              _formKey.currentState?.reset();
              _nameController.clear();
              _emailController.clear();
              _ageController.clear();
              _passController.clear();
              setState(() => _savedSummary = '');
              Navigator.pop(context); // Tutup dialog
            },
            child: const Text('CLEAR', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // WAJIB wrap Form dengan SingleChildScrollView untuk elak Keyboard Overflow (Ch 6)
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. STANDALONE TEXTFIELD + onChanged
          const Text('1. Standalone TextField', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _quickController,
            onChanged: (val) => setState(() => _quickText = val),
            decoration: const InputDecoration(
              labelText: 'Live Typing',
              hintText: 'Type something...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
          Text('Live output: $_quickText'),
          const Divider(height: 30),

          // 2. COMPLETE FORM + VALIDATION
          const Text('2. Form + Validation', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Form(
            key: _formKey,
            child: Column(
              children: [
                // Required Validation
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Email Regex Validation
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'alex@umt.edu.my',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter email';
                    }
                    final emailRegex = RegExp(r'^[\w\.-]+@[\w\.-]+\.[a-zA-Z]{2,}$');
                    if (!emailRegex.hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Number Keyboard Validation
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    prefixIcon: Icon(Icons.numbers),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Age is required';
                    return null;
                  },
                ),
                const SizedBox(height: 12),

                // Password obscureText + Toggle + Min 6 Chars
                TextFormField(
                  controller: _passController,
                  obscureText: _isObscured,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_isObscured ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _isObscured = !_isObscured),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Password is required';
                    if (value.length < 6) return 'Minimum 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // SUBMIT & RESET BUTTONS
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            setState(() {
                              _savedSummary =
                              'Registered: ${_nameController.text} (${_emailController.text}, Age: ${_ageController.text})';
                            });
                            // SNACKBAR FEEDBACK
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Form submitted successfully!'),
                                backgroundColor: Colors.green,
                                duration: const Duration(seconds: 3),
                                action: SnackBarAction(
                                  label: 'OK',
                                  textColor: Colors.white,
                                  onPressed: () {},
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text('Submit'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: _showConfirmDialog,
                      child: const Text('Clear'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_savedSummary, style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 3: [CH 7] LISTVIEW.BUILDER, GRIDVIEW.BUILDER, SEPARATED & FULL CRUD
// ============================================================================
class ListCrudPage extends StatefulWidget {
  const ListCrudPage({super.key});

  @override
  State<ListCrudPage> createState() => _ListCrudPageState();
}

class _ListCrudPageState extends State<ListCrudPage> {
  // 0 = ListView.builder, 1 = GridView.builder, 2 = ListView.separated
  int _viewMode = 0;

  // Dynamic List of Model Objects
  final List<Product> _products = [
    Product(name: 'Laptop', price: 3500.0, icon: Icons.laptop),
    Product(name: 'Mouse', price: 150.0, icon: Icons.mouse),
    Product(name: 'Keyboard', price: 250.0, icon: Icons.keyboard),
    Product(name: 'Monitor', price: 1200.0, icon: Icons.monitor),
  ];

  // CREATE (Add)
  void _addProduct() {
    setState(() {
      _products.add(
        Product(
          name: 'Headphones #${_products.length + 1}',
          price: 450.0,
          icon: Icons.headphones,
        ),
      );
    });
  }

  // UPDATE
  void _updateProduct(int index) {
    setState(() {
      _products[index] = Product(
        name: '${_products[index].name} (Edited)',
        price: _products[index].price + 50.0,
        icon: _products[index].icon,
      );
    });
  }

  // DELETE (dengan AlertDialog confirmation)
  void _deleteProduct(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete ${_products[index].name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                _products.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Switcher untuk tukar view mode (List / Grid / Separated)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChoiceChip(
                  label: const Text('ListView'),
                  selected: _viewMode == 0,
                  onSelected: (_) => setState(() => _viewMode = 0),
                ),
                ChoiceChip(
                  label: const Text('GridView'),
                  selected: _viewMode == 1,
                  onSelected: (_) => setState(() => _viewMode = 1),
                ),
                ChoiceChip(
                  label: const Text('Separated'),
                  selected: _viewMode == 2,
                  onSelected: (_) => setState(() => _viewMode = 2),
                ),
              ],
            ),
          ),

          // Paparan List / Grid
          Expanded(
            child: _viewMode == 0
                ? _buildListView()
                : _viewMode == 1
                ? _buildGridView()
                : _buildSeparatedListView(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProduct,
        child: const Icon(Icons.add),
      ),
    );
  }

  // 1. ListView.builder + Reusable ProductItem Widget + CRUD
  Widget _buildListView() {
    return ListView.builder(
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return ProductItem(
          product: product,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProductDetailPage(product: product)),
            );
          },
          onEdit: () => _updateProduct(index),
          onDelete: () => _deleteProduct(index),
        );
      },
    );
  }

  // 2. GridView.builder (SliverGridDelegateWithFixedCrossAxisCount)
  Widget _buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProductDetailPage(product: product)),
            );
          },
          child: Card(
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(product.icon, size: 48, color: Colors.teal),
                  const SizedBox(height: 8),
                  Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  Text('RM ${product.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.blue)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => context.read<AppProvider>().addItem(),
                    child: const Text('+ Cart'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // 3. ListView.separated (Divider automatik antara item sahaja)
  Widget _buildSeparatedListView() {
    return ListView.separated(
      itemCount: _products.length,
      separatorBuilder: (context, index) => const Divider(height: 1, color: Colors.grey),
      itemBuilder: (context, index) {
        final product = _products[index];
        return ListTile(
          leading: CircleAvatar(child: Icon(product.icon)),
          title: Text(product.name),
          subtitle: Text('RM ${product.price.toStringAsFixed(2)}'),
          trailing: const Icon(Icons.chevron_right),
        );
      },
    );
  }
}

// REUSABLE CUSTOM WIDGET (CH 7)
class ProductItem extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ProductItem({
    super.key,
    required this.product,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(child: Icon(product.icon)),
        title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('RM ${product.price.toStringAsFixed(2)}'),
        onTap: onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}

// PRODUCT DETAIL PAGE (CH 7)
class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Detail')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
              child: Icon(product.icon, size: 100, color: Colors.teal),
            ),
            const SizedBox(height: 20),
            Text(product.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('RM ${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, color: Colors.blue)),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () {
                context.read<AppProvider>().addItem();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${product.name} added to cart!')),
                );
              },
              icon: const Icon(Icons.shopping_cart),
              label: const Text('Add to Cart'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// EXTRA SCREENS: TABBAR DEMO & ABOUT SCREEN (NAMED ROUTES - CH 4)
// ============================================================================
class TabBarDemoScreen extends StatelessWidget {
  const TabBarDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('TabBar Demo'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'All', icon: Icon(Icons.list)),
              Tab(text: 'Ongoing', icon: Icon(Icons.timelapse)),
              Tab(text: 'Done', icon: Icon(Icons.check)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('All Items View')),
            Center(child: Text('Ongoing Items View')),
            Center(child: Text('Completed Items View')),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About UMT')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back'),
        ),
      ),
    );
  }
}

// ============================================================================
// [CH 2 / TOPIC 3 / CH 7] EXTRA SNIPPETS CHEAT SHEET (COMMENTED REFERENCE)
// ============================================================================
/*
// 1. NULL SAFETY & INTERPOLATION (Ch 2)
String? nickname;
String display = nickname ?? 'Guest';
print('Next year: ${age + 1}');

// 2. LIST & MAP METHODS (Ch 2)
List<String> fruits = ['Apple', 'Orange'];
fruits.add('Mango');
fruits.remove('Apple');
fruits.removeAt(0);
var upper = fruits.map((f) => f.toUpperCase()).toList();
var filtered = fruits.where((f) => f.length > 5).toList();

Map<String, int> marks = {'Math': 90, 'Dart': 85};
marks['Flutter'] = 95;
if (marks.containsKey('Dart')) print(marks['Dart']);

// 3. INHERITANCE (Ch 2)
class Person {
  String name;
  Person(this.name);
}
class Student extends Person {
  int age;
  Student(String name, this.age) : super(name);
}

// 4. GRIDVIEW.COUNT (Static Grid - Ch 7)
GridView.count(
  crossAxisCount: 2,
  mainAxisSpacing: 12.0,
  crossAxisSpacing: 12.0,
  children: [
    Image.asset('assets/img1.jpg'),
    Image.network('https://via.placeholder.com/150'),
  ],
)

// 5. DATE FORMAT (Topic 3 - perlu package intl)
// import 'package:intl/intl.dart';
// Text(DateFormat('dd/MM/yyyy').format(DateTime.now()))

// 6. PUSH REPLACEMENT (Ch 4 - Login -> Home supaya tak boleh tekan back)
// Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainHubScreen()));
*/