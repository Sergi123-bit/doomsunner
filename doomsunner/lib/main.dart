
import 'package:flutter/material.dart';

// Función principal: punto de arranque de toda la aplicación Flutter.
void main() {
  // Lanza la app raíz DoomSunApp dentro del árbol de widgets.
  runApp(const DoomSunApp());
}


// ROLES Y MODELOS DE DATOS


// Enumeración con los tres roles requeridos en DOOM-SUN.
enum DoomRole {
  admin('Administrador'), // Puede moderar catálogo, publicar y gestionar acceso.
  user('Usuario'), // Puede explorar, buscar, filtrar y comprar en el carrito.
  sellerBuyer('Vendedor/Comprador'); // Puede comprar y publicar nuevas obras/packs.

  // Constructor constante que asocia una etiqueta legible a cada rol.
  const DoomRole(this.label);

  // Texto en español mostrado en la interfaz.
  final String label;
}

// Datos de contacto de la tienda física que vende un pack coleccionable.
class ShopContact {
  const ShopContact({
    required this.shopName,
    required this.street,
    required this.number,
    required this.phone,
  });

  final String shopName; // Nombre comercial de la tienda.
  final String street; // Calle donde se encuentra el local.
  final String number; // Número o portal de la tienda.
  final String phone; // Teléfono de empresa para consultas.
}

// Representa un artículo del catálogo (cómic, libro, manga, manhwa o pack).
class DoomItem {
  DoomItem({
    required this.id,
    required this.title,
    required this.category,
    required this.genre,
    required this.author,
    required this.reference,
    required this.price,
    this.shop,
  });

  final int id; // Identificador numérico interno.
  final String title; // Título de la obra o pack coleccionable.
  final String category; // Categoría: Cómic, Libro, Manga, Manhwa o Pack coleccionable.
  final String genre; // Género temático (ciencia ficción, fantasía oscura, etc.).
  final String author; // Autor, dibujante o sello creador.
  final String reference; // Código de referencia único de la creación.
  final double price; // Precio unitario en euros.
  final ShopContact? shop; // Opcional: solo se rellena si es un pack coleccionable.
}

// Representa la sesión activa del usuario en la aplicación.
class DoomSession {
  const DoomSession({
    required this.name,
    required this.email,
    required this.role,
    this.phone = '',
    this.address = '',
  });

  final String name; // Nombre visible en la cabecera.
  final String email; // Correo electrónico de acceso o registro.
  final DoomRole role; // Rol actual que define permisos en pantalla.
  final String phone; // Teléfono personal (registrado en Register).
  final String address; // Dirección de envío (registrada en Register).
}

// ============================================================================
// APP RAÍZ Y TEMA CON SELECTOR DE FUENTES
// ============================================================================

// Widget con estado para cambiar la tipografía de toda la app en caliente.
class DoomSunApp extends StatefulWidget {
  const DoomSunApp({super.key});

  @override
  State<DoomSunApp> createState() => _DoomSunAppState();
}

class _DoomSunAppState extends State<DoomSunApp> {
  // Opción tipográfica activa seleccionada por el usuario.
  String _fontOption = 'Inter';

  // Traduce la opción elegida a una familia tipográfica con respaldo seguro.
  String? get _fontFamily {
    switch (_fontOption) {
      case 'Lora':
        return 'Georgia'; // Estilo editorial con serifa.
      case 'Space Mono':
        return 'monospace'; // Estilo técnico/monoespaciado.
      case 'Cinzel':
        return 'Palatino'; // Estilo fantasía/clásico.
      default:
        return null; // Usa la fuente por defecto del sistema/emulador.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DOOM-SUN · GALAXIE ONE', // Título del proyecto.
      debugShowCheckedModeBanner: false, // Oculta la cinta roja de debug.
      theme: ThemeData(
        useMaterial3: true, // Activa componentes Material 3.
        fontFamily: _fontFamily, // Aplica la fuente elegida a toda la app.
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE11D48), // Acento rojo carmesí.
          surface: const Color(0xFFF4F4F5), // Fondo gris claro tipo tienda.
        ),
      ),
      // Pantalla principal, pasándole el callback para actualizar la fuente.
      home: DoomSunStoreScreen(
        fontOption: _fontOption,
        onFontChanged: (value) => setState(() => _fontOption = value),
      ),
    );
  }
}

// ============================================================================
// PANTALLA PRINCIPAL DE LA TIENDA
// ============================================================================

class DoomSunStoreScreen extends StatefulWidget {
  const DoomSunStoreScreen({
    super.key,
    required this.fontOption,
    required this.onFontChanged,
  });

  final String fontOption; // Fuente actual recibida desde DoomSunApp.
  final ValueChanged<String> onFontChanged; // Notifica cambios de fuente.

  @override
  State<DoomSunStoreScreen> createState() => _DoomSunStoreScreenState();
}

class _DoomSunStoreScreenState extends State<DoomSunStoreScreen> {
  // Categorías disponibles para navegar por el catálogo.
  static const List<String> _categories = [
    'Todos',
    'Cómic',
    'Libro',
    'Manga',
    'Manhwa',
    'Pack coleccionable',
  ];

  // Géneros disponibles para filtrar libros, cómics, mangas y manhwas.
  static const List<String> _genres = [
    'Todos',
    'Ciencia ficción',
    'Fantasía oscura',
    'Acción',
    'Thriller',
    'Drama',
  ];

  // Sesión inicial: invitado con rol Usuario hasta hacer Login o Register.
  DoomSession _session = const DoomSession(
    name: 'Invitado',
    email: 'invitado@doom-sun.local',
    role: DoomRole.user,
  );

  // Estado actual de filtros y búsqueda.
  String _selectedCategory = 'Todos';
  String _selectedGenre = 'Todos';
  String _searchText = '';

  // Carrito de compras en memoria.
  final List<DoomItem> _cart = [];

  // Catálogo inicial de ejemplo con todas las categorías pedidas.
  final List<DoomItem> _catalog = [
    DoomItem(
      id: 1,
      title: 'Eclipse de Ceniza',
      category: 'Cómic',
      genre: 'Ciencia ficción',
      author: 'Elena Navarro',
      reference: 'REF-CM-001',
      price: 18.50,
    ),
    DoomItem(
      id: 2,
      title: 'Cartografía del Abismo',
      category: 'Libro',
      genre: 'Fantasía oscura',
      author: 'Mateo Soler',
      reference: 'REF-LB-014',
      price: 22.00,
    ),
    DoomItem(
      id: 3,
      title: 'Kurogane Vol. 1',
      category: 'Manga',
      genre: 'Acción',
      author: 'Kenji Takahashi',
      reference: 'REF-MNG-01',
      price: 9.95,
    ),
    DoomItem(
      id: 4,
      title: 'Torre de Cristal',
      category: 'Manhwa',
      genre: 'Thriller',
      author: 'Ji-hoon Park',
      reference: 'REF-MHW-07',
      price: 14.90,
    ),
    DoomItem(
      id: 5,
      title: 'Pack Integral Solar Flare',
      category: 'Pack coleccionable',
      genre: 'Ciencia ficción',
      author: 'Edición Galaxie',
      reference: 'REF-PCK-102',
      price: 59.99,
      // Este pack incluye los datos completos de la tienda física.
      shop: const ShopContact(
        shopName: 'Órbita Cómic',
        street: 'Av. Blondel',
        number: '42',
        phone: '+34 973 112 233',
      ),
    ),
  ];

  // Controlador para leer y limpiar el campo de búsqueda.
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    // Libera el controlador de texto cuando se destruye la pantalla.
    _searchController.dispose();
    super.dispose();
  }

  // Calcula la lista filtrada por categoría, género y texto (título, autor o referencia).
  List<DoomItem> get _filteredCatalog {
    final query = _searchText.trim().toLowerCase();
    return _catalog.where((item) {
      final okCategory =
          _selectedCategory == 'Todos' || item.category == _selectedCategory;
      final okGenre = _selectedGenre == 'Todos' || item.genre == _selectedGenre;
      final okQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.author.toLowerCase().contains(query) ||
          item.reference.toLowerCase().contains(query);
      return okCategory && okGenre && okQuery;
    }).toList();
  }

  // Abre el modal de acceso con dos modos: Login (entrar) y Register (datos personales).
  void _openAuthDialog({bool startRegister = false}) {
    bool isRegister = startRegister; // Alterna entre pestaña Login y Register.
    DoomRole role = _session.role; // Rol inicial seleccionado en el desplegable.

    // Controladores de los campos del formulario.
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController(
      text: _session.email == 'invitado@doom-sun.local' ? '' : _session.email,
    );
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        // StatefulBuilder permite refrescar solo el contenido del diálogo.
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('DOOM-SUN · Acceso'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Selector Login / Register.
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Login')),
                    ButtonSegment(value: true, label: Text('Register')),
                  ],
                  selected: {isRegister},
                  onSelectionChanged: (selection) {
                    setDialogState(() => isRegister = selection.first);
                  },
                ),
                const SizedBox(height: 12),
                // Campos extra solo visibles en Register.
                if (isRegister) ...[
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre completo'),
                  ),
                  TextField(
                    controller: phoneCtrl,
                    decoration: const InputDecoration(labelText: 'Teléfono personal'),
                  ),
                  TextField(
                    controller: addressCtrl,
                    decoration: const InputDecoration(labelText: 'Dirección'),
                  ),
                ],
                // Correo común para Login y Register.
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Correo electrónico'),
                ),
                const SizedBox(height: 12),
                // Selector del rol con el que se entra o se registra.
                DropdownButtonFormField<DoomRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Tipo de usuario'),
                  items: DoomRole.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => role = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                // Normaliza correo y nombre según el modo elegido.
                final email = emailCtrl.text.trim().isEmpty
                    ? 'usuario@doom-sun.local'
                    : emailCtrl.text.trim();
                final name = isRegister
                    ? (nameCtrl.text.trim().isEmpty ? 'Usuario' : nameCtrl.text.trim())
                    : email.split('@').first;

                // Guarda la nueva sesión en la pantalla principal.
                setState(() {
                  _session = DoomSession(
                    name: name,
                    email: email,
                    role: role,
                    phone: phoneCtrl.text.trim(),
                    address: addressCtrl.text.trim(),
                  );
                });
                Navigator.pop(ctx);
              },
              child: Text(isRegister ? 'Registrarme' : 'Entrar'),
            ),
          ],
        ),
      ),
    );
  }

  // Abre el formulario para publicar un nuevo cómic, libro, manga, manhwa o pack.
  void _openPublishDialog() {
    String category = 'Cómic';
    String genre = 'Ciencia ficción';

    // Controladores para los datos del artículo.
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '15.00');

    // Controladores para los datos de tienda (si es pack coleccionable).
    final shopNameCtrl = TextEditingController();
    final streetCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isPack = category == 'Pack coleccionable';
          return AlertDialog(
            title: const Text('Publicar en DOOM-SUN'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Título'),
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: _categories
                        .where((c) => c != 'Todos')
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => category = v);
                    },
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: genre,
                    decoration: const InputDecoration(labelText: 'Género'),
                    items: _genres
                        .where((g) => g != 'Todos')
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => genre = v);
                    },
                  ),
                  TextField(
                    controller: authorCtrl,
                    decoration: const InputDecoration(labelText: 'Autor / Creador'),
                  ),
                  TextField(
                    controller: refCtrl,
                    decoration: const InputDecoration(labelText: 'Referencia'),
                  ),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Precio (€)'),
                  ),
                  // Muestra campos de tienda solo cuando se publica un pack.
                  if (isPack) ...[
                    const Divider(height: 20),
                    TextField(
                      controller: shopNameCtrl,
                      decoration: const InputDecoration(labelText: 'Tienda'),
                    ),
                    TextField(
                      controller: streetCtrl,
                      decoration: const InputDecoration(labelText: 'Calle'),
                    ),
                    TextField(
                      controller: numberCtrl,
                      decoration: const InputDecoration(labelText: 'Número de tienda'),
                    ),
                    TextField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Teléfono de empresa'),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  // Exige al menos título y referencia para publicar.
                  if (titleCtrl.text.trim().isEmpty || refCtrl.text.trim().isEmpty) {
                    return;
                  }
                  final price =
                      double.tryParse(priceCtrl.text.replaceAll(',', '.')) ?? 0;

                  // Inserta el nuevo artículo al principio del catálogo.
                  setState(() {
                    _catalog.insert(
                      0,
                      DoomItem(
                        id: DateTime.now().millisecondsSinceEpoch,
                        title: titleCtrl.text.trim(),
                        category: category,
                        genre: genre,
                        author: authorCtrl.text.trim().isEmpty
                            ? _session.name
                            : authorCtrl.text.trim(),
                        reference: refCtrl.text.trim(),
                        price: price,
                        shop: isPack
                            ? ShopContact(
                          shopName: shopNameCtrl.text.trim().isEmpty
                              ? 'Tienda Asociada'
                              : shopNameCtrl.text.trim(),
                          street: streetCtrl.text.trim().isEmpty
                              ? 'Sin calle'
                              : streetCtrl.text.trim(),
                          number: numberCtrl.text.trim().isEmpty
                              ? 'S/N'
                              : numberCtrl.text.trim(),
                          phone: phoneCtrl.text.trim().isEmpty
                              ? 'No indicado'
                              : phoneCtrl.text.trim(),
                        )
                            : null,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                },
                child: const Text('Publicar'),
              ),
            ],
          );
        },
      ),
    );
  }

  // Abre el carrito de compras, calcula el total y permite simular la compra.
  void _openCartDialog() {
    final total = _cart.fold<double>(0, (sum, item) => sum + item.price);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Carrito · DOOM-SUN'),
        content: SizedBox(
          width: 340,
          child: _cart.isEmpty
              ? const Text('Tu carrito está vacío.')
              : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Lista de artículos añadidos.
              ..._cart.map(
                    (item) => ListTile(
                  dense: true,
                  title: Text(item.title),
                  subtitle: Text(item.reference),
                  trailing: Text('${item.price.toStringAsFixed(2)} €'),
                ),
              ),
              const Divider(),
              // Fila con el importe total acumulado.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    '${total.toStringAsFixed(2)} €',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
          if (_cart.isNotEmpty)
            FilledButton(
              onPressed: () {
                // Vacía el carrito y muestra confirmación visual.
                setState(() => _cart.clear());
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Pedido completado (${total.toStringAsFixed(2)} €).'),
                  ),
                );
              },
              child: const Text('Comprar'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredCatalog; // Elementos ya filtrados para pintar.
    // Permisos según rol activo.
    final canPublish = _session.role == DoomRole.sellerBuyer ||
        _session.role == DoomRole.admin;
    final isAdmin = _session.role == DoomRole.admin;

    return Scaffold(
      // Barra superior con marca, usuario, selector de fuente, acceso y carrito.
      appBar: AppBar(
        backgroundColor: const Color(0xFF141416),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DOOM-SUN', style: TextStyle(fontWeight: FontWeight.w800)),
            Text(
              'GALAXIE ONE · ${_session.name} (${_session.role.label})',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          // Desplegable para cambiar la fuente global.
          DropdownButton<String>(
            value: widget.fontOption,
            dropdownColor: const Color(0xFF232327),
            style: const TextStyle(color: Colors.white, fontSize: 12),
            underline: const SizedBox.shrink(),
            items: const ['Inter', 'Lora', 'Space Mono', 'Cinzel']
                .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                .toList(),
            onChanged: (value) {
              if (value != null) widget.onFontChanged(value);
            },
          ),
          // Botón para abrir Login / Register.
          IconButton(
            tooltip: 'Login / Register',
            onPressed: () => _openAuthDialog(),
            icon: const Icon(Icons.person),
          ),
          // Botón de carrito con insignia numérica cuando hay productos.
          IconButton(
            tooltip: 'Carrito',
            onPressed: _openCartDialog,
            icon: Badge(
              isLabelVisible: _cart.isNotEmpty,
              label: Text('${_cart.length}'),
              child: const Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      // Botón flotante para publicar: solo aparece a Vendedor/Comprador o Admin.
      floatingActionButton: canPublish
          ? FloatingActionButton.extended(
        onPressed: _openPublishDialog,
        icon: const Icon(Icons.add),
        label: const Text('Publicar'),
      )
          : null,
      // Cuerpo desplazable con buscador, categorías, género y tarjetas.
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Caja de búsqueda por título, autor o referencia.
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchText = v),
            decoration: InputDecoration(
              hintText: 'Buscar por título, autor o referencia...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 10),
          // Fila horizontal de chips de categoría.
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final cat = _categories[index];
                return ChoiceChip(
                  label: Text(cat),
                  selected: _selectedCategory == cat,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Selector de género y contador de resultados.
          Row(
            children: [
              const Text('Género: ', style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButton<String>(
                value: _selectedGenre,
                items: _genres
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedGenre = v);
                },
              ),
              const Spacer(),
              Text('${items.length} resultado(s)'),
            ],
          ),
          const SizedBox(height: 8),
          // Tarjetas de cada obra o pack coleccionable.
          ...items.map(
                (item) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.category} · ${item.genre}',
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.title,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Text('Autor: ${item.author} · Ref: ${item.reference}'),
                    // Bloque de ubicación y teléfono exclusivo para packs coleccionables.
                    if (item.shop != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        color: const Color(0xFFFAFAFA),
                        child: Text(
                          'Tienda: ${item.shop!.shopName}\n'
                              'Calle: ${item.shop!.street}, Nº ${item.shop!.number}\n'
                              'Tel. empresa: ${item.shop!.phone}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    // Pie de tarjeta: precio, botón eliminar (solo admin) y añadir al carrito.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${item.price.toStringAsFixed(2)} €',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        Row(
                          children: [
                            if (isAdmin)
                              IconButton(
                                tooltip: 'Eliminar',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () =>
                                    setState(() => _catalog.remove(item)),
                              ),
                            FilledButton(
                              onPressed: () => setState(() => _cart.add(item)),
                              child: const Text('Añadir'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
