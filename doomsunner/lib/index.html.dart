import 'package:flutter/material.dart';

/// Punto de entrada de la aplicación DOOM-SUN (equipo GALAXIE ONE).
void main() {
  runApp(const DoomSunStoreApp());
}


// MODELOS DE DATOS


/// Información de la tienda física asociada a un pack coleccionable.
class StoreInfo {
  const StoreInfo({
    required this.name,
    required this.street,
    required this.number,
    required this.phone,
  });

  final String name; // Nombre comercial de la tienda.
  final String street; // Calle donde se ubica.
  final String number; // Número o portal de la tienda.
  final String phone; // Teléfono de contacto de la empresa.
}

/// Representa un producto del catálogo (cómic, libro, manga, manhwa o pack).
class CatalogItem {
  CatalogItem({
    required this.id,
    required this.title,
    required this.category,
    required this.genre,
    required this.author,
    required this.reference,
    required this.price,
    this.store,
  });

  final int id; // Identificador único interno.
  final String title; // Título de la obra o pack.
  final String category; // Categoría: Cómic, Libro, Manga, Manhwa o Pack coleccionable.
  final String genre; // Género temático (ej. Ciencia ficción).
  final String author; // Autor o creador.
  final String reference; // Código de referencia de creación.
  final double price; // Precio en euros.
  final StoreInfo? store; // Datos de tienda (solo cuando es pack coleccionable).
}

/// Representa la sesión activa del usuario y su rol en la tienda.
class SessionUser {
  const SessionUser({required this.name, required this.role});

  final String name; // Nombre o correo mostrado en la cabecera.
  final String role; // Usuario, Vendedor/Comprador o Administrador.
}


// APP RAÍZ + SELECTOR DE TIPOGRAFÍAS


/// Widget raíz con estado para cambiar la tipografía global de la app.
class DoomSunStoreApp extends StatefulWidget {
  const DoomSunStoreApp({super.key});

  @override
  State<DoomSunStoreApp> createState() => _DoomSunStoreAppState();
}

class _DoomSunStoreAppState extends State<DoomSunStoreApp> {
  // Clave de la fuente seleccionada por el usuario.
  String _fontKey = 'Inter';

  // Mapea la clave elegida a una familia tipográfica de respaldo.
  String? get _fontFamily {
    switch (_fontKey) {
      case 'Lora':
        return 'Georgia';
      case 'SpaceMono':
        return 'monospace';
      case 'Cinzel':
        return 'Palatino';
      default:
        return null; // Usa la fuente por defecto del sistema.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DOOM-SUN | Galaxie One',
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
        fontKey: _fontKey,
        onFontChanged: (value) => setState(() => _fontKey = value),
      ),
    );
  }
}


// PANTALLA PRINCIPAL (EQUIVALENTE AL HTML)


/// Pantalla principal con búsqueda, filtros, carrito, publicación y administración.
class DoomSunHomePage extends StatefulWidget {
  const DoomSunHomePage({
    super.key,
    required this.fontKey,
    required this.onFontChanged,
  });

  final String fontKey;
  final ValueChanged<String> onFontChanged;

  @override
  State<DoomSunHomePage> createState() => _DoomSunHomePageState();
}

class _DoomSunHomePageState extends State<DoomSunHomePage> {
  // Estado de filtros activos en la tienda.
  String _category = 'Todos';
  String _genre = 'Todos';
  String _authorFilter = '';
  String _query = '';

  // Usuario actual y carrito en memoria.
  SessionUser _user = const SessionUser(name: 'Invitado', role: 'Usuario');
  final List<CatalogItem> _cart = [];

  // Catálogo inicial de demostración.
  final List<CatalogItem> _items = [
    CatalogItem(
      id: 1,
      title: 'Eclipse de Ceniza',
      category: 'Cómic',
      genre: 'Ciencia ficción',
      author: 'Elena Navarro',
      reference: 'REF-CM-001',
      price: 18.50,
    ),
    CatalogItem(
      id: 2,
      title: 'Cartografía del Abismo',
      category: 'Libro',
      genre: 'Fantasía oscura',
      author: 'Mateo Soler',
      reference: 'REF-LB-014',
      price: 22.00,
    ),
    CatalogItem(
      id: 3,
      title: 'Kurogane Vol. 1',
      category: 'Manga',
      genre: 'Acción',
      author: 'Kenji Takahashi',
      reference: 'REF-MNG-01',
      price: 9.95,
    ),
    CatalogItem(
      id: 4,
      title: 'Torre de Cristal',
      category: 'Manhwa',
      genre: 'Thriller',
      author: 'Ji-hoon Park',
      reference: 'REF-MHW-07',
      price: 14.90,
    ),
    CatalogItem(
      id: 5,
      title: 'Pack Integral Solar Flare',
      category: 'Pack coleccionable',
      genre: 'Ciencia ficción',
      author: 'Edición Galaxie',
      reference: 'REF-PCK-102',
      price: 59.99,
      store: const StoreInfo(
        name: 'Órbita Cómic',
        street: 'Av. Blondel',
        number: '42',
        phone: '+34 973 112 233',
      ),
    ),
  ];

  // Controladores de texto para búsqueda y filtro por autor.
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _authorCtrl = TextEditingController();

  // Controladores del formulario de publicación (Vendedor/Comprador / Admin).
  final _pubTitle = TextEditingController();
  final _pubGenre = TextEditingController();
  final _pubAuthor = TextEditingController();
  final _pubRef = TextEditingController();
  final _pubPrice = TextEditingController();
  final _pubStore = TextEditingController();
  final _pubStreet = TextEditingController();
  final _pubNumber = TextEditingController();
  final _pubPhone = TextEditingController();
  String _pubCategory = 'Cómic';

  @override
  void dispose() {
    // Libera todos los controladores al destruir el widget para evitar fugas de memoria.
    _searchCtrl.dispose();
    _authorCtrl.dispose();
    _pubTitle.dispose();
    _pubGenre.dispose();
    _pubAuthor.dispose();
    _pubRef.dispose();
    _pubPrice.dispose();
    _pubStore.dispose();
    _pubStreet.dispose();
    _pubNumber.dispose();
    _pubPhone.dispose();
    super.dispose();
  }

  /// Devuelve los artículos que cumplen categoría, género, autor y búsqueda.
  List<CatalogItem> get _filteredItems {
    final q = _query.trim().toLowerCase();
    final a = _authorFilter.trim().toLowerCase();
    return _items.where((item) {
      final matchCat = _category == 'Todos' || item.category == _category;
      final matchGenre = _genre == 'Todos' || item.genre == _genre;
      final matchAuthor = a.isEmpty || item.author.toLowerCase().contains(a);
      final matchQuery = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.author.toLowerCase().contains(q) ||
          item.reference.toLowerCase().contains(q);
      return matchCat && matchGenre && matchAuthor && matchQuery;
    }).toList();
  }

  /// Abre el diálogo de Login o Register y actualiza el rol/sesión activa.
  void _openAuthModal({bool initialRegister = false}) {
    bool isRegister = initialRegister;
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    String role = 'Usuario';

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          title: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Login'),
                  selected: !isRegister,
                  onSelected: (_) => setModal(() => isRegister = false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Register'),
                  selected: isRegister,
                  onSelected: (_) => setModal(() => isRegister = true),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isRegister) ...[
                  // Campos de registro con datos personales.
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre completo')),
                  TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Correo electrónico')),
                  TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono personal')),
                  TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Dirección de envío')),
                ] else ...[
                  // Acceso directo por correo.
                  TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Correo electrónico')),
                ],
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: role,
                  decoration: const InputDecoration(labelText: 'Rol'),
                  items: const ['Usuario', 'Vendedor/Comprador', 'Administrador']
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (v) => setModal(() => role = v ?? role),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () {
                final displayName = isRegister
                    ? (nameCtrl.text.trim().isEmpty ? 'Usuario' : nameCtrl.text.trim())
                    : (emailCtrl.text.trim().isEmpty ? 'usuario@doom-sun.es' : emailCtrl.text.trim());
                setState(() => _user = SessionUser(name: displayName, role: role));
                Navigator.pop(ctx);
              },
              child: Text(isRegister ? 'Registrarme' : 'Entrar'),
            ),
          ],
        ),
      ),
    );
  }

  /// Abre el carrito con el total calculado y simula la compra.
  void _openCartModal() {
    final total = _cart.fold<double>(0, (acc, item) => acc + item.price);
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
                    (i) => ListTile(
                  dense: true,
                  title: Text(i.title),
                  subtitle: Text('Ref: ${i.reference}'),
                  trailing: Text('${i.price.toStringAsFixed(2)} €'),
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
                setState(() => _cart.clear());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Compra realizada en DOOM-SUN por ${total.toStringAsFixed(2)} €.')),
                );
              },
              child: const Text('Comprar'),
            ),
        ],
      ),
    );
  }

  /// Inserta un nuevo artículo o pack coleccionable al inicio del catálogo.
  void _publishItem() {
    if (_pubTitle.text.trim().isEmpty || _pubRef.text.trim().isEmpty) return;
    final isPack = _pubCategory == 'Pack coleccionable';
    setState(() {
      _items.insert(
        0,
        CatalogItem(
          id: DateTime.now().millisecondsSinceEpoch,
          title: _pubTitle.text.trim(),
          category: _pubCategory,
          genre: _pubGenre.text.trim().isEmpty ? 'General' : _pubGenre.text.trim(),
          author: _pubAuthor.text.trim().isEmpty ? 'Autor' : _pubAuthor.text.trim(),
          reference: _pubRef.text.trim(),
          price: double.tryParse(_pubPrice.text.replaceAll(',', '.')) ?? 0,
          store: isPack
              ? StoreInfo(
            name: _pubStore.text.trim().isEmpty ? 'Tienda Asociada' : _pubStore.text.trim(),
            street: _pubStreet.text.trim().isEmpty ? 'Calle sin especificar' : _pubStreet.text.trim(),
            number: _pubNumber.text.trim().isEmpty ? 'S/N' : _pubNumber.text.trim(),
            phone: _pubPhone.text.trim().isEmpty ? 'No indicado' : _pubPhone.text.trim(),
          )
              : null,
        ),
      );
      // Limpia el formulario tras publicar.
      _pubTitle.clear();
      _pubGenre.clear();
      _pubAuthor.clear();
      _pubRef.clear();
      _pubPrice.clear();
      _pubStore.clear();
      _pubStreet.clear();
      _pubNumber.clear();
      _pubPhone.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Todos', 'Cómic', 'Libro', 'Manga', 'Manhwa', 'Pack coleccionable'];
    final genres = ['Todos', 'Ciencia ficción', 'Fantasía oscura', 'Acción', 'Thriller', 'Drama'];
    // Permisos visibles según el rol actual.
    final canPublish = _user.role == 'Vendedor/Comprador' || _user.role == 'Administrador';
    final isAdmin = _user.role == 'Administrador';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F5),
      body: Column(
        children: [
          // Barra superior informativa (equipo, tienda y sesión).
          Container(
            color: const Color(0xFF0B0B0D),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Equipo GALAXIE ONE · Tienda DOOM-SUN',
                    style: TextStyle(color: Color(0xFFD4D4D8), fontSize: 12)),
                Text('Sesión: ${_user.name} (${_user.role})',
                    style: const TextStyle(color: Colors.white, fontSize: 12)),
              ],
            ),
          ),

          // Cabecera principal con buscador, fuente, acceso y carrito.
          Container(
            color: const Color(0xFF141416),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              runAlignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DOOM-SUN',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 2)),
                    Text('GALAXIE ONE · Cómics, Libros, Mangas, Manhwas & Packs',
                        style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 11)),
                  ],
                ),
                SizedBox(
                  width: 340,
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Buscar por título, autor o referencia...',
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      suffixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    DropdownButton<String>(
                      value: widget.fontKey,
                      dropdownColor: const Color(0xFF232327),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(value: 'Inter', child: Text('Fuente: Sans (Inter)')),
                        DropdownMenuItem(value: 'Lora', child: Text('Fuente: Editorial (Lora)')),
                        DropdownMenuItem(value: 'SpaceMono', child: Text('Fuente: Técnica (Space Mono)')),
                        DropdownMenuItem(value: 'Cinzel', child: Text('Fuente: Fantasía (Cinzel)')),
                      ],
                      onChanged: (v) {
                        if (v != null) widget.onFontChanged(v);
                      },
                    ),
                    ElevatedButton(
                      onPressed: () => _openAuthModal(),
                      child: const Text('Login / Register'),
                    ),
                    FilledButton.icon(
                      onPressed: _openCartModal,
                      icon: const Icon(Icons.shopping_cart, size: 16),
                      label: Text('Carrito (${_cart.length})'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Navegación horizontal por categorías.
          Container(
            color: const Color(0xFF232327),
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = categories[i];
                final active = _category == cat;
                return TextButton(
                  onPressed: () => setState(() => _category = cat),
                  style: TextButton.styleFrom(
                    foregroundColor: active ? Colors.white : const Color(0xFFD4D4D8),
                  ),
                  child: Text(cat == 'Todos' ? 'Novedades' : cat),
                );
              },
            ),
          ),

          // Cuerpo desplazable con banner, filtros, catálogo y paneles de rol.
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Banner principal (hero).
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF09090B), Color(0xFF27272A), Color(0xFF4C0519)],
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runAlignment: WrapAlignment.center,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      const SizedBox(
                        width: 620,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Compra y vende ediciones con trazabilidad completa',
                                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                            SizedBox(height: 6),
                            Text(
                              'Cada obra incluye autor y referencia de creación; cada pack coleccionable muestra la tienda física (calle, número y teléfono de empresa).',
                              style: TextStyle(color: Color(0xFFD4D4D8)),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => _openAuthModal(initialRegister: true),
                        child: const Text('Crear cuenta'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Barra de filtros secundarios (género y autor).
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        DropdownButton<String>(
                          value: _genre,
                          items: genres.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                          onChanged: (v) => setState(() => _genre = v ?? 'Todos'),
                        ),
                        SizedBox(
                          width: 220,
                          child: TextField(
                            controller: _authorCtrl,
                            onChanged: (v) => setState(() => _authorFilter = v),
                            decoration: const InputDecoration(hintText: 'Filtrar por autor...', isDense: true),
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _category = 'Todos';
                              _genre = 'Todos';
                              _authorFilter = '';
                              _query = '';
                              _searchCtrl.clear();
                              _authorCtrl.clear();
                            });
                          },
                          child: const Text('Limpiar filtros'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Encabezado del catálogo filtrado.
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_category == 'Todos' ? 'NOVEDADES' : _category.toUpperCase(),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('${_filteredItems.length} resultado(s)'),
                  ],
                ),
                const Divider(color: Color(0xFF141416), thickness: 2),

                // Cuadrícula de tarjetas del catálogo.
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: _filteredItems.map((item) {
                    return SizedBox(
                      width: 290,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                children: [
                                  Chip(label: Text(item.category), visualDensity: VisualDensity.compact),
                                  Chip(label: Text(item.genre), visualDensity: VisualDensity.compact),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(item.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('Autor: ${item.author}\nRef.: ${item.reference}',
                                  style: const TextStyle(color: Color(0xFF666A73), fontSize: 13)),
                              // Bloque extra con los datos de la tienda si el artículo es un pack.
                              if (item.store != null) ...[
                                const SizedBox(height: 10),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFAFAFA),
                                    border: Border(left: BorderSide(color: Color(0xFF141416), width: 3)),
                                  ),
                                  child: Text(
                                    'Tienda: ${item.store!.name}\n'
                                        'Dirección: ${item.store!.street}, Nº ${item.store!.number}\n'
                                        'Tel.: ${item.store!.phone}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${item.price.toStringAsFixed(2)} €',
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                                  FilledButton(
                                    onPressed: () => setState(() => _cart.add(item)),
                                    child: const Text('Añadir'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Panel visible para Vendedor/Comprador y Administrador.
                if (canPublish) ...[
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Panel de Vendedor/Comprador — Publicar artículo o pack',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              SizedBox(width: 210, child: TextField(controller: _pubTitle, decoration: const InputDecoration(labelText: 'Título'))),
                              SizedBox(
                                width: 210,
                                child: DropdownButtonFormField<String>(
                                  value: _pubCategory,
                                  decoration: const InputDecoration(labelText: 'Categoría'),
                                  items: const ['Cómic', 'Libro', 'Manga', 'Manhwa', 'Pack coleccionable']
                                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                                      .toList(),
                                  onChanged: (v) => setState(() => _pubCategory = v ?? _pubCategory),
                                ),
                              ),
                              SizedBox(width: 210, child: TextField(controller: _pubGenre, decoration: const InputDecoration(labelText: 'Género'))),
                              SizedBox(width: 210, child: TextField(controller: _pubAuthor, decoration: const InputDecoration(labelText: 'Autor'))),
                              SizedBox(width: 210, child: TextField(controller: _pubRef, decoration: const InputDecoration(labelText: 'Referencia'))),
                              SizedBox(width: 150, child: TextField(controller: _pubPrice, decoration: const InputDecoration(labelText: 'Precio (€)'))),
                              // Campos adicionales de tienda solo para packs coleccionables.
                              if (_pubCategory == 'Pack coleccionable') ...[
                                SizedBox(width: 210, child: TextField(controller: _pubStore, decoration: const InputDecoration(labelText: 'Tienda'))),
                                SizedBox(width: 210, child: TextField(controller: _pubStreet, decoration: const InputDecoration(labelText: 'Calle'))),
                                SizedBox(width: 130, child: TextField(controller: _pubNumber, decoration: const InputDecoration(labelText: 'Nº tienda'))),
                                SizedBox(width: 210, child: TextField(controller: _pubPhone, decoration: const InputDecoration(labelText: 'Tel. empresa'))),
                              ],
                              FilledButton(onPressed: _publishItem, child: const Text('Publicar')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Tabla de moderación visible solo para Administrador.
                if (isAdmin) ...[
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Panel de Administrador — Catálogo',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Referencia')),
                                DataColumn(label: Text('Título')),
                                DataColumn(label: Text('Categoría')),
                                DataColumn(label: Text('Autor')),
                                DataColumn(label: Text('Precio')),
                                DataColumn(label: Text('Acción')),
                              ],
                              rows: _items
                                  .map(
                                    (i) => DataRow(
                                  cells: [
                                    DataCell(Text(i.reference)),
                                    DataCell(Text(i.title)),
                                    DataCell(Text(i.category)),
                                    DataCell(Text(i.author)),
                                    DataCell(Text('${i.price.toStringAsFixed(2)} €')),
                                    DataCell(
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => setState(() => _items.remove(i)),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                                  .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
