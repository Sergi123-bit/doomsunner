import 'package:flutter/material.dart';

/// Punto de entrada de la aplicación DOOM-SUN (equipo GALAXIE ONE).
void main() {
  runApp(const DoomSunApp());
}


// MODELOS Y ROLES DE USUARIO


/// Los 3 roles principales solicitados para la plataforma.
enum UserRole { admin, user, sellerBuyer }

extension UserRoleLabel on UserRole {
  /// Etiqueta legible en español para mostrar en UI.
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.user:
        return 'Usuario';
      case UserRole.sellerBuyer:
        return 'Vendedor/Comprador';
    }
  }
}

/// Representa un usuario registrado (incluye datos personales básicos).
class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.role,
    this.active = true,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String address;
  UserRole role;
  bool active;
}

/// Datos de tienda física asociados a los packs coleccionables.
class StoreInfo {
  const StoreInfo({
    required this.name,
    required this.street,
    required this.number,
    required this.phone,
  });

  final String name;
  final String street;
  final String number;
  final String phone;
}

/// Artículo del catálogo (cómic, libro, manga, manhwa o pack coleccionable).
class CatalogItem {
  CatalogItem({
    required this.id,
    required this.reference,
    required this.title,
    required this.category,
    required this.genre,
    required this.author,
    required this.price,
    this.store,
  });

  final int id;
  final String reference;
  final String title;
  final String category;
  final String genre;
  final String author;
  final double price;
  final StoreInfo? store; // Solo aplica cuando es Pack coleccionable.
}

/// Registro de pedido para el control del administrador.
class OrderRecord {
  OrderRecord({
    required this.id,
    required this.customer,
    required this.itemSummary,
    required this.total,
    required this.status,
  });

  final String id;
  final String customer;
  final String itemSummary;
  final double total;
  String status;
}

// ============================================================================
// APP RAÍZ + SELECTOR DE TIPOGRAFÍAS
// ============================================================================

class DoomSunApp extends StatefulWidget {
  const DoomSunApp({super.key});

  @override
  State<DoomSunApp> createState() => _DoomSunAppState();
}

class _DoomSunAppState extends State<DoomSunApp> {
  // Fuente activa elegida por el usuario según sus gustos.
  String _selectedFont = 'Sans';

  String? get _fontFamily {
    switch (_selectedFont) {
      case 'Editorial':
        return 'Georgia';
      case 'Técnica':
        return 'monospace';
      case 'Fantasía':
        return 'Palatino';
      default:
        return null; // Fuente por defecto del sistema.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DOOM-SUN · Galaxie One',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: _fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE11D48),
          surface: const Color(0xFFF4F4F5),
        ),
      ),
      home: DoomSunHomePage(
        selectedFont: _selectedFont,
        onFontChanged: (value) => setState(() => _selectedFont = value),
      ),
    );
  }
}

// ============================================================================
// PANTALLA PRINCIPAL CON ESTADO COMPARTIDO
// ============================================================================

class DoomSunHomePage extends StatefulWidget {
  const DoomSunHomePage({
    super.key,
    required this.selectedFont,
    required this.onFontChanged,
  });

  final String selectedFont;
  final ValueChanged<String> onFontChanged;

  @override
  State<DoomSunHomePage> createState() => _DoomSunHomePageState();
}

class _DoomSunHomePageState extends State<DoomSunHomePage> {
  // Índice de pestaña inferior: 0 = Tienda, 1 = Vender, 2 = Admin.
  int _tabIndex = 0;

  // Filtros de búsqueda y catálogo.
  String _searchQuery = '';
  String _selectedCategory = 'Todos';
  String _selectedGenre = 'Todos';

  // Usuario actual en sesión (por defecto invitado con rol Usuario).
  AppUser _currentUser = AppUser(
    id: 0,
    name: 'Invitado',
    email: 'invitado@doom-sun.es',
    phone: '-',
    address: '-',
    role: UserRole.user,
  );

  // Carrito de compras.
  final List<CatalogItem> _cart = [];

  // Base de datos en memoria (lista de usuarios).
  final List<AppUser> _users = [
    AppUser(
      id: 1,
      name: 'Admin Principal',
      email: 'admin@doom-sun.es',
      phone: '+34 600 100 200',
      address: 'C/ Central 1',
      role: UserRole.admin,
    ),
    AppUser(
      id: 2,
      name: 'Lucía Pérez',
      email: 'lucia@correo.com',
      phone: '+34 611 222 333',
      address: 'Av. Catalunya 18',
      role: UserRole.sellerBuyer,
    ),
    AppUser(
      id: 3,
      name: 'Carlos Ruiz',
      email: 'carlos@correo.com',
      phone: '+34 644 555 666',
      address: 'C/ Major 9',
      role: UserRole.user,
    ),
  ];

  // Catálogo inicial con ejemplos de cada categoría.
  final List<CatalogItem> _items = [
    CatalogItem(
      id: 1,
      reference: 'REF-CM-001',
      title: 'Eclipse de Ceniza',
      category: 'Cómic',
      genre: 'Ciencia ficción',
      author: 'Elena Navarro',
      price: 18.50,
    ),
    CatalogItem(
      id: 2,
      reference: 'REF-LB-014',
      title: 'Cartografía del Abismo',
      category: 'Libro',
      genre: 'Fantasía oscura',
      author: 'Mateo Soler',
      price: 22.00,
    ),
    CatalogItem(
      id: 3,
      reference: 'REF-MNG-01',
      title: 'Kurogane Vol. 1',
      category: 'Manga',
      genre: 'Acción',
      author: 'Kenji Takahashi',
      price: 9.95,
    ),
    CatalogItem(
      id: 4,
      reference: 'REF-MHW-07',
      title: 'Torre de Cristal',
      category: 'Manhwa',
      genre: 'Thriller',
      author: 'Ji-hoon Park',
      price: 14.90,
    ),
    CatalogItem(
      id: 5,
      reference: 'REF-PCK-102',
      title: 'Pack Integral Solar Flare',
      category: 'Pack coleccionable',
      genre: 'Ciencia ficción',
      author: 'Edición Galaxie',
      price: 59.99,
      store: const StoreInfo(
        name: 'Órbita Cómic',
        street: 'Av. Blondel',
        number: '42',
        phone: '+34 973 112 233',
      ),
    ),
  ];

  // Pedidos registrados.
  final List<OrderRecord> _orders = [
    OrderRecord(
      id: 'PED-1001',
      customer: 'Carlos Ruiz',
      itemSummary: 'Eclipse de Ceniza (REF-CM-001)',
      total: 18.50,
      status: 'Pagado',
    ),
  ];

  // Comprueba si un texto coincide con la búsqueda actual.
  bool _matchesSearch(String text) =>
      _searchQuery.trim().isEmpty ||
          text.toLowerCase().contains(_searchQuery.trim().toLowerCase());

  // --------------------------------------------------------------------------
  // MODAL DE LOGIN / REGISTER
  // --------------------------------------------------------------------------
  void _openAuthModal({bool startOnRegister = false}) {
    bool isRegister = startOnRegister;
    final emailLoginCtrl = TextEditingController();
    UserRole loginRole = UserRole.user;

    final nameRegCtrl = TextEditingController();
    final emailRegCtrl = TextEditingController();
    final phoneRegCtrl = TextEditingController();
    final addressRegCtrl = TextEditingController();
    UserRole regRole = UserRole.user;

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Login'),
                  selected: !isRegister,
                  onSelected: (_) => setDialogState(() => isRegister = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Register'),
                  selected: isRegister,
                  onSelected: (_) => setDialogState(() => isRegister = true),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: isRegister
                ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameRegCtrl, decoration: const InputDecoration(labelText: 'Nombre completo')),
                TextField(controller: emailRegCtrl, decoration: const InputDecoration(labelText: 'Correo electrónico')),
                TextField(controller: phoneRegCtrl, decoration: const InputDecoration(labelText: 'Teléfono personal')),
                TextField(controller: addressRegCtrl, decoration: const InputDecoration(labelText: 'Dirección de envío')),
                const SizedBox(height: 10),
                DropdownButtonFormField<UserRole>(
                  value: regRole,
                  decoration: const InputDecoration(labelText: 'Tipo de usuario'),
                  items: UserRole.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => regRole = v ?? regRole),
                ),
              ],
            )
                : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: emailLoginCtrl,
                  decoration: const InputDecoration(labelText: 'Correo electrónico'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<UserRole>(
                  value: loginRole,
                  decoration: const InputDecoration(labelText: 'Rol de acceso'),
                  items: UserRole.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => loginRole = v ?? loginRole),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                if (isRegister) {
                  if (nameRegCtrl.text.trim().isEmpty || emailRegCtrl.text.trim().isEmpty) return;
                  final newUser = AppUser(
                    id: DateTime.now().millisecondsSinceEpoch,
                    name: nameRegCtrl.text.trim(),
                    email: emailRegCtrl.text.trim(),
                    phone: phoneRegCtrl.text.trim().isEmpty ? 'No indicado' : phoneRegCtrl.text.trim(),
                    address: addressRegCtrl.text.trim().isEmpty ? 'No indicada' : addressRegCtrl.text.trim(),
                    role: regRole,
                  );
                  setState(() {
                    _users.add(newUser);
                    _currentUser = newUser;
                  });
                } else {
                  final email = emailLoginCtrl.text.trim();
                  final found = _users.where((u) => u.email.toLowerCase() == email.toLowerCase()).toList();
                  setState(() {
                    _currentUser = found.isNotEmpty
                        ? (found.first..role = loginRole)
                        : AppUser(
                      id: DateTime.now().millisecondsSinceEpoch,
                      name: email.isEmpty ? 'Usuario' : email,
                      email: email.isEmpty ? 'usuario@doom-sun.es' : email,
                      phone: '-',
                      address: '-',
                      role: loginRole,
                    );
                  });
                }
                Navigator.pop(ctx);
              },
              child: Text(isRegister ? 'Registrarme' : 'Entrar'),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------------------
  // MODAL DE CARRITO Y CHECKOUT
  // --------------------------------------------------------------------------
  void _openCartDialog() {
    final total = _cart.fold<double>(0, (sum, item) => sum + item.price);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Carrito de compras'),
        content: SizedBox(
          width: 360,
          child: _cart.isEmpty
              ? const Text('Tu carrito está vacío.')
              : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ..._cart.map(
                    (item) => ListTile(
                  dense: true,
                  title: Text(item.title),
                  subtitle: Text('Ref: ${item.reference}'),
                  trailing: Text('${item.price.toStringAsFixed(2)} €'),
                ),
              ),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('${total.toStringAsFixed(2)} €', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
          if (_cart.isNotEmpty)
            FilledButton(
              onPressed: () {
                setState(() {
                  _orders.insert(
                    0,
                    OrderRecord(
                      id: 'PED-${1000 + _orders.length + 1}',
                      customer: _currentUser.name,
                      itemSummary: _cart.map((e) => e.reference).join(', '),
                      total: total,
                      status: 'Pagado',
                    ),
                  );
                  _cart.clear();
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Compra realizada en DOOM-SUN.')),
                );
              },
              child: const Text('Comprar'),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // UI PRINCIPAL
  // --------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF111113),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DOOM-SUN', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
            Text(
              'GALAXIE ONE · ${_currentUser.name} (${_currentUser.role.label})',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          // Selector de fuente tipográfica.
          DropdownButton<String>(
            value: widget.selectedFont,
            dropdownColor: const Color(0xFF1F1F23),
            style: const TextStyle(color: Colors.white, fontSize: 12),
            underline: const SizedBox.shrink(),
            items: const ['Sans', 'Editorial', 'Técnica', 'Fantasía']
                .map((f) => DropdownMenuItem(value: f, child: Text('Fuente: $f')))
                .toList(),
            onChanged: (v) {
              if (v != null) widget.onFontChanged(v);
            },
          ),
          IconButton(
            tooltip: 'Login / Register',
            icon: const Icon(Icons.account_circle),
            onPressed: () => _openAuthModal(),
          ),
          IconButton(
            tooltip: 'Carrito',
            icon: Badge(
              label: Text('${_cart.length}'),
              isLabelVisible: _cart.isNotEmpty,
              child: const Icon(Icons.shopping_cart),
            ),
            onPressed: _openCartDialog,
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildStoreTab(),
          _buildSellerTab(),
          _buildAdminTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) {
          // Restricción básica de ejemplo para el panel de Administrador.
          if (index == 2 && _currentUser.role != UserRole.admin) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cambia tu rol a Administrador en Login/Register para entrar.')),
            );
            return;
          }
          setState(() => _tabIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.store), label: 'Tienda'),
          NavigationDestination(icon: Icon(Icons.sell), label: 'Vender'),
          NavigationDestination(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // PESTAÑA 0: TIENDA / CATÁLOGO (USUARIO)
  // --------------------------------------------------------------------------
  Widget _buildStoreTab() {
    final categories = ['Todos', 'Cómic', 'Libro', 'Manga', 'Manhwa', 'Pack coleccionable'];
    final genres = ['Todos', 'Ciencia ficción', 'Fantasía oscura', 'Acción', 'Thriller'];

    final filtered = _items.where((item) {
      final matchCat = _selectedCategory == 'Todos' || item.category == _selectedCategory;
      final matchGenre = _selectedGenre == 'Todos' || item.genre == _selectedGenre;
      final matchQuery = _matchesSearch(item.title) ||
          _matchesSearch(item.author) ||
          _matchesSearch(item.reference);
      return matchCat && matchGenre && matchQuery;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Buscar cómic, libro, manga, manhwa, autor o referencia...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final cat = categories[i];
              return ChoiceChip(
                label: Text(cat),
                selected: _selectedCategory == cat,
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Text('Género: ', style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                value: _selectedGenre,
                items: genres.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => setState(() => _selectedGenre = v ?? 'Todos'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final item = filtered[i];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item.category} · ${item.genre}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                      Text(item.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      Text('Autor: ${item.author} · Ref: ${item.reference}'),
                      if (item.store != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          color: const Color(0xFFFAFAFA),
                          child: Text(
                            'Tienda: ${item.store!.name}\n'
                                'Calle: ${item.store!.street}, Nº ${item.store!.number}\n'
                                'Tel. empresa: ${item.store!.phone}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${item.price.toStringAsFixed(2)} €', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          FilledButton(
                            onPressed: () {
                              setState(() => _cart.add(item));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Añadido: ${item.title}')),
                              );
                            },
                            child: const Text('Añadir al carrito'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------------------------------
  // PESTAÑA 1: VENDEDOR / COMPRADOR
  // --------------------------------------------------------------------------
  Widget _buildSellerTab() {
    final titleCtrl = TextEditingController();
    final genreCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final storeNameCtrl = TextEditingController();
    final streetCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String category = 'Cómic';

    return StatefulBuilder(
      builder: (context, setLocal) {
        final isPack = category == 'Pack coleccionable';
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Publicar artículo o pack coleccionable', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Título')),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(labelText: 'Categoría'),
              items: const ['Cómic', 'Libro', 'Manga', 'Manhwa', 'Pack coleccionable']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setLocal(() => category = v ?? category),
            ),
            TextField(controller: genreCtrl, decoration: const InputDecoration(labelText: 'Género')),
            TextField(controller: authorCtrl, decoration: const InputDecoration(labelText: 'Autor / Creador')),
            TextField(controller: refCtrl, decoration: const InputDecoration(labelText: 'Referencia de creación')),
            TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Precio (€)')),
            if (isPack) ...[
              const Divider(height: 24),
              TextField(controller: storeNameCtrl, decoration: const InputDecoration(labelText: 'Nombre de la tienda')),
              TextField(controller: streetCtrl, decoration: const InputDecoration(labelText: 'Calle')),
              TextField(controller: numberCtrl, decoration: const InputDecoration(labelText: 'Número de tienda')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono de empresa')),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty || refCtrl.text.trim().isEmpty) return;
                setState(() {
                  _items.insert(
                    0,
                    CatalogItem(
                      id: DateTime.now().millisecondsSinceEpoch,
                      reference: refCtrl.text.trim(),
                      title: titleCtrl.text.trim(),
                      category: category,
                      genre: genreCtrl.text.trim().isEmpty ? 'General' : genreCtrl.text.trim(),
                      author: authorCtrl.text.trim().isEmpty ? _currentUser.name : authorCtrl.text.trim(),
                      price: double.tryParse(priceCtrl.text.replaceAll(',', '.')) ?? 0,
                      store: isPack
                          ? StoreInfo(
                        name: storeNameCtrl.text.trim().isEmpty ? 'Tienda Asociada' : storeNameCtrl.text.trim(),
                        street: streetCtrl.text.trim().isEmpty ? 'Sin calle' : streetCtrl.text.trim(),
                        number: numberCtrl.text.trim().isEmpty ? 'S/N' : numberCtrl.text.trim(),
                        phone: phoneCtrl.text.trim().isEmpty ? 'No indicado' : phoneCtrl.text.trim(),
                      )
                          : null,
                    ),
                  );
                  _tabIndex = 0;
                });
              },
              child: const Text('Publicar en DOOM-SUN'),
            ),
          ],
        );
      },
    );
  }

  // --------------------------------------------------------------------------
  // PESTAÑA 2: PANEL DE ADMINISTRADOR
  // --------------------------------------------------------------------------
  Widget _buildAdminTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Usuarios y roles', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ..._users.map(
              (u) => Card(
            child: ListTile(
              title: Text('${u.name} (${u.email})'),
              subtitle: Text('Tel: ${u.phone} · Dir: ${u.address}'),
              trailing: DropdownButton<UserRole>(
                value: u.role,
                underline: const SizedBox.shrink(),
                items: UserRole.values
                    .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                    .toList(),
                onChanged: (r) {
                  if (r != null) setState(() => u.role = r);
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Moderar catálogo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ..._items.map(
              (item) => Card(
            child: ListTile(
              title: Text('${item.title} · ${item.reference}'),
              subtitle: Text('${item.category} · ${item.author} · ${item.price.toStringAsFixed(2)} €'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => setState(() => _items.remove(item)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Pedidos', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ..._orders.map(
              (o) => Card(
            child: ListTile(
              title: Text('${o.id} · ${o.customer}'),
              subtitle: Text('${o.itemSummary} · ${o.total.toStringAsFixed(2)} €'),
              trailing: DropdownButton<String>(
                value: o.status,
                underline: const SizedBox.shrink(),
                items: const ['Pagado', 'Enviado', 'Entregado']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (s) {
                  if (s != null) setState(() => o.status = s);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
