import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

final List<Map<String, dynamic>> carrito = [];

String texto(dynamic valor) => valor?.toString() ?? "";

int numero(dynamic valor) {
  if (valor == null) return 0;
  if (valor is int) return valor;
  return int.tryParse(valor.toString()) ?? 0;
}

String imagenProducto(String clave, String categoria) {
  final key = clave.toLowerCase();

  if (key.contains("coca")) {
    return "https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=800&q=80";
  }

  if (key.contains("cafe") || key.contains("milo")) {
    return "https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=800&q=80";
  }

  if (key.contains("berlines") ||
      key.contains("empolvados") ||
      key.contains("alfajores") ||
      categoria == "Dulces") {
    return "https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=800&q=80";
  }

  return "https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=800&q=80";
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'La Empaná Está Aquí',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFD46A1F),
        scaffoldBackgroundColor: const Color(0xFFFFF6EC),
      ),
      home: const AuthGate(),
    );
  }
}

/* ================= AUTH ================= */

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

/* ================= LOGIN ================= */

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  bool cargando = false;
  bool esRegistro = false;

  Future<void> ingresar() async {
    if (emailCtrl.text.trim().isEmpty || passCtrl.text.trim().isEmpty) {
      mensaje("Completa correo y contraseña");
      return;
    }

    setState(() => cargando = true);

    try {
      if (esRegistro) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: passCtrl.text.trim(),
        );
      }
    } on FirebaseAuthException catch (e) {
      mensaje(errorAuth(e.code));
    } catch (_) {
      mensaje("Ocurrió un error inesperado");
    }

    if (mounted) setState(() => cargando = false);
  }

  Future<void> recuperarClave() async {
    if (emailCtrl.text.trim().isEmpty) {
      mensaje("Escribe tu correo para recuperar contraseña");
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailCtrl.text.trim(),
      );
      mensaje("Correo de recuperación enviado");
    } catch (_) {
      mensaje("No se pudo enviar el correo");
    }
  }

  String errorAuth(String code) {
    if (code == "invalid-email") return "Correo inválido";
    if (code == "user-not-found") return "Usuario no encontrado";
    if (code == "wrong-password") return "Contraseña incorrecta";
    if (code == "email-already-in-use") return "Ese correo ya está registrado";
    if (code == "weak-password") return "La contraseña debe tener mínimo 6 caracteres";
    return "No se pudo completar la acción";
  }

  void mensaje(String textoMensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(textoMensaje)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                children: [
                  const Icon(
                    Icons.bakery_dining,
                    size: 90,
                    color: Color(0xFFD46A1F),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "La Empaná Está Aquí",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    esRegistro
                        ? "Crear cuenta de cliente"
                        : "Ingresa para realizar tu pedido",
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 25),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: "Correo electrónico",
                      prefixIcon: Icon(Icons.email),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Contraseña",
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: cargando ? null : ingresar,
                      icon: Icon(esRegistro ? Icons.person_add : Icons.login),
                      label: Text(
                        cargando
                            ? "Cargando..."
                            : esRegistro
                                ? "Crear cuenta"
                                : "Ingresar",
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: cargando
                        ? null
                        : () {
                            setState(() {
                              esRegistro = !esRegistro;
                            });
                          },
                    child: Text(
                      esRegistro ? "Ya tengo cuenta" : "Crear cuenta nueva",
                    ),
                  ),
                  if (!esRegistro)
                    TextButton(
                      onPressed: cargando ? null : recuperarClave,
                      child: const Text("Recuperar contraseña"),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/* ================= HOME ================= */

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String filtro = "Todas";
  String busqueda = "";

  final categorias = [
    "Todas",
    "Empanadas horneadas",
    "Empanadas fritas",
    "Dulces",
    "Bebestibles",
  ];

  IconData iconoCategoria(String categoria) {
    if (categoria == "Bebestibles") return Icons.local_drink;
    if (categoria == "Dulces") return Icons.cake;
    if (categoria == "Empanadas fritas") return Icons.lunch_dining;
    return Icons.bakery_dining;
  }

  Future<void> cerrarSesion() async {
    carrito.clear();
    await FirebaseAuth.instance.signOut();
  }

  void agregarAlCarrito(Map<String, dynamic> producto, String id) {
    final stock = numero(producto["stock"]);

    if (stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Producto sin stock disponible")),
      );
      return;
    }

    final index = carrito.indexWhere((p) => p["id"] == id);

    if (index >= 0) {
      final cantidadActual = numero(carrito[index]["cantidad"]);

      if (cantidadActual < stock) {
        carrito[index]["cantidad"] = cantidadActual + 1;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No hay más stock disponible")),
        );
        return;
      }
    } else {
      carrito.add({
        "id": id,
        "nombre": texto(producto["nombre"]),
        "precio": numero(producto["precio"]),
        "cantidad": 1,
        "stock": stock,
        "categoria": texto(producto["categoria"]),
        "descripcion": texto(producto["descripcion"]),
        "imagen": texto(producto["imagen"]),
      });
    }

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${texto(producto["nombre"])} agregado 🛒")),
    );
  }

  int cantidadTotalCarrito() {
    int total = 0;
    for (var p in carrito) {
      total += numero(p["cantidad"]);
    }
    return total;
  }

  void abrirCarrito() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CarritoScreen()),
    );
    setState(() {});
  }

  void abrirPedidos() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PedidosScreen()),
    );
  }

  Widget imagenTarjeta(String imagen, String categoria) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.network(
        imagenProducto(imagen, categoria),
        width: 70,
        height: 70,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE3C5),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              iconoCategoria(categoria),
              color: const Color(0xFFD46A1F),
              size: 34,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? "Cliente";

    return Scaffold(
      appBar: AppBar(
        title: const Text("La Empaná Está Aquí"),
        backgroundColor: const Color(0xFFD46A1F),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: abrirPedidos,
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: abrirCarrito,
              ),
              if (carrito.isNotEmpty)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      cantidadTotalCarrito().toString(),
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: cerrarSesion,
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD46A1F), Color(0xFFFFA24C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.bakery_dining,
                      color: Colors.white,
                      size: 40,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "La Empaná Está Aquí",
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "Empanadas artesanales, dulces y bebestibles preparados con cariño ❤️",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Bienvenido: $userEmail",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Buscar producto",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onChanged: (value) => setState(() => busqueda = value.toLowerCase()),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: categorias.map((cat) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: filtro == cat,
                    onSelected: (_) => setState(() => filtro = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection("productos").snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Error al cargar productos"));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final productos = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final nombre = texto(data["nombre"]).toLowerCase();
                  final categoria = texto(data["categoria"]);

                  return nombre.contains(busqueda) &&
                      (filtro == "Todas" || categoria == filtro);
                }).toList();

                if (productos.isEmpty) {
                  return const Center(child: Text("No hay productos disponibles"));
                }

                return ListView.builder(
                  itemCount: productos.length,
                  itemBuilder: (context, index) {
                    final doc = productos[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final nombre = texto(data["nombre"]);
                    final descripcion = texto(data["descripcion"]);
                    final categoria = texto(data["categoria"]);
                    final precio = numero(data["precio"]);
                    final stock = numero(data["stock"]);
                    final imagen = texto(data["imagen"]);

                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: imagenTarjeta(imagen, categoria),
                        title: Text(
                          nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text("$descripcion\n$categoria • Stock: $stock"),
                        isThreeLine: true,
                        trailing: SizedBox(
                          width: 120,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                "\$$precio",
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Color(0xFFD46A1F),
                                ),
                                onPressed: stock > 0
                                    ? () => agregarAlCarrito(data, doc.id)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetalleScreen(
                                producto: data,
                                id: doc.id,
                              ),
                            ),
                          ).then((_) => setState(() {}));
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/* ================= DETALLE ================= */

class DetalleScreen extends StatelessWidget {
  final Map<String, dynamic> producto;
  final String id;

  const DetalleScreen({
    super.key,
    required this.producto,
    required this.id,
  });

  void agregarAlCarritoDetalle(BuildContext context) {
    final stock = numero(producto["stock"]);

    if (stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Producto sin stock disponible")),
      );
      return;
    }

    final index = carrito.indexWhere((p) => p["id"] == id);

    if (index >= 0) {
      final cantidadActual = numero(carrito[index]["cantidad"]);

      if (cantidadActual < stock) {
        carrito[index]["cantidad"] = cantidadActual + 1;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No hay más stock disponible")),
        );
        return;
      }
    } else {
      carrito.add({
        "id": id,
        "nombre": texto(producto["nombre"]),
        "precio": numero(producto["precio"]),
        "cantidad": 1,
        "stock": stock,
        "categoria": texto(producto["categoria"]),
        "descripcion": texto(producto["descripcion"]),
        "imagen": texto(producto["imagen"]),
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${texto(producto["nombre"])} agregado al carrito")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = texto(producto["nombre"]);
    final descripcion = texto(producto["descripcion"]);
    final categoria = texto(producto["categoria"]);
    final precio = numero(producto["precio"]);
    final stock = numero(producto["stock"]);
    final imagen = texto(producto["imagen"]);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Detalle del producto"),
        backgroundColor: const Color(0xFFD46A1F),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.network(
                    imagenProducto(imagen, categoria),
                    width: double.infinity,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  nombre,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Chip(label: Text(categoria)),
                const SizedBox(height: 12),
                Text("Precio: \$$precio", style: const TextStyle(fontSize: 18)),
                Text("Stock disponible: $stock", style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 24),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Descripción",
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    descripcion,
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: stock > 0
                        ? () => agregarAlCarritoDetalle(context)
                        : null,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text("Agregar al carrito"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================= CARRITO ================= */

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  int total() {
    int suma = 0;
    for (var p in carrito) {
      suma += numero(p["precio"]) * numero(p["cantidad"]);
    }
    return suma;
  }

  void sumar(int index) {
    final stock = numero(carrito[index]["stock"]);
    final cantidadActual = numero(carrito[index]["cantidad"]);

    if (cantidadActual < stock) {
      setState(() {
        carrito[index]["cantidad"] = cantidadActual + 1;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No hay más stock disponible")),
      );
    }
  }

  void restar(int index) {
    setState(() {
      if (numero(carrito[index]["cantidad"]) > 1) {
        carrito[index]["cantidad"] = numero(carrito[index]["cantidad"]) - 1;
      } else {
        carrito.removeAt(index);
      }
    });
  }

  void irConfirmacion() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConfirmacionCompraScreen()),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Carrito"),
        backgroundColor: const Color(0xFFD46A1F),
      ),
      body: carrito.isEmpty
          ? const Center(child: Text("Carrito vacío"))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: carrito.length,
                    itemBuilder: (context, index) {
                      final p = carrito[index];
                      final precio = numero(p["precio"]);
                      final cantidad = numero(p["cantidad"]);
                      final subtotal = precio * cantidad;

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: ListTile(
                          title: Text(
                            texto(p["nombre"]),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text("Precio: \$$precio\nSubtotal: \$$subtotal"),
                          isThreeLine: true,
                          trailing: SizedBox(
                            width: 125,
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: () => restar(index),
                                ),
                                Text(
                                  cantidad.toString(),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                    color: Color(0xFFD46A1F),
                                  ),
                                  onPressed: () => sumar(index),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(18),
                  color: const Color(0xFFFFE3C5),
                  child: Column(
                    children: [
                      Text(
                        "Total: \$${total()}",
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: irConfirmacion,
                          icon: const Icon(Icons.payment),
                          label: const Text("Continuar compra"),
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

/* ================= CONFIRMACIÓN ================= */

class ConfirmacionCompraScreen extends StatefulWidget {
  const ConfirmacionCompraScreen({super.key});

  @override
  State<ConfirmacionCompraScreen> createState() => _ConfirmacionCompraScreenState();
}

class _ConfirmacionCompraScreenState extends State<ConfirmacionCompraScreen> {
  bool cargando = false;

  int total() {
    int suma = 0;
    for (var p in carrito) {
      suma += numero(p["precio"]) * numero(p["cantidad"]);
    }
    return suma;
  }

  Future<void> confirmarCompra() async {
    setState(() => cargando = true);

    final int totalPedido = total();
    final user = FirebaseAuth.instance.currentUser;

    final List<Map<String, dynamic>> productosPedido = [];
    final List<Map<String, dynamic>> sinStock = [];

    for (final producto in List<Map<String, dynamic>>.from(carrito)) {
      final id = texto(producto["id"]);
      final cantidadComprada = numero(producto["cantidad"]);

      final ref = FirebaseFirestore.instance.collection("productos").doc(id);
      final doc = await ref.get();

      if (!doc.exists) {
        sinStock.add(producto);
        continue;
      }

      final data = doc.data() as Map<String, dynamic>;
      final stockActual = numero(data["stock"]);

      if (stockActual >= cantidadComprada) {
        await ref.update({"stock": stockActual - cantidadComprada});

        productosPedido.add({
          "id": id,
          "nombre": texto(producto["nombre"]),
          "precio": numero(producto["precio"]),
          "cantidad": cantidadComprada,
          "subtotal": numero(producto["precio"]) * cantidadComprada,
        });
      } else {
        sinStock.add(producto);
      }
    }

    if (sinStock.isNotEmpty) {
      carrito.removeWhere(
        (p) => sinStock.any((s) => texto(s["id"]) == texto(p["id"])),
      );

      setState(() => cargando = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Productos sin stock fueron quitados del carrito")),
      );

      Navigator.pop(context);
      return;
    }

    final pedidoRef = await FirebaseFirestore.instance.collection("pedidos").add({
      "fecha": Timestamp.now(),
      "productos": productosPedido,
      "total": totalPedido,
      "estado": "Pendiente",
      "clienteEmail": user?.email ?? "Sin correo",
      "clienteId": user?.uid ?? "Sin ID",
      "mensaje": "Gracias por comprar en La Empaná Está Aquí",
    });

    carrito.clear();

    if (!mounted) return;
    setState(() => cargando = false);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BoletaScreen(
          pedidoId: pedidoRef.id,
          productos: productosPedido,
          total: totalPedido,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Confirmar compra"),
        backgroundColor: const Color(0xFFD46A1F),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Resumen del pedido",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: ListView(
                    children: carrito.map((p) {
                      return ListTile(
                        title: Text(texto(p["nombre"])),
                        subtitle: Text("Cantidad: ${numero(p["cantidad"])}"),
                        trailing: Text(
                          "\$${numero(p["precio"]) * numero(p["cantidad"])}",
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Text(
                  "Total: \$${total()}",
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: cargando ? null : confirmarCompra,
                    icon: const Icon(Icons.check_circle),
                    label: Text(cargando ? "Procesando..." : "Confirmar pedido"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================= BOLETA ================= */

class BoletaScreen extends StatelessWidget {
  final String pedidoId;
  final List<Map<String, dynamic>> productos;
  final int total;

  const BoletaScreen({
    super.key,
    required this.pedidoId,
    required this.productos,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? "Cliente";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Boleta de compra"),
        backgroundColor: const Color(0xFFD46A1F),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.receipt_long, size: 80, color: Color(0xFFD46A1F)),
                const SizedBox(height: 15),
                const Text(
                  "Gracias por comprar en\nLa Empaná Está Aquí",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text("Cliente: $userEmail"),
                const Text("Tu pedido fue registrado correctamente"),
                Text("ID: $pedidoId"),
                const Divider(height: 30),
                Expanded(
                  child: ListView(
                    children: productos.map((p) {
                      return ListTile(
                        title: Text(texto(p["nombre"])),
                        subtitle: Text("Cantidad: ${numero(p["cantidad"])}"),
                        trailing: Text("\$${numero(p["subtotal"])}"),
                      );
                    }).toList(),
                  ),
                ),
                Text(
                  "Total pagado: \$$total",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    child: const Text("Volver al inicio"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================= PEDIDOS ================= */

class PedidosScreen extends StatelessWidget {
  const PedidosScreen({super.key});

  String fechaTexto(Timestamp? timestamp) {
    if (timestamp == null) return "Sin fecha";

    final fecha = timestamp.toDate();

    return "${fecha.day}/${fecha.month}/${fecha.year} "
        "${fecha.hour.toString().padLeft(2, '0')}:"
        "${fecha.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis pedidos"),
        backgroundColor: const Color(0xFFD46A1F),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("pedidos")
            .where("clienteId", isEqualTo: user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("Error al cargar pedidos"));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pedidos = snapshot.data!.docs;

          if (pedidos.isEmpty) {
            return const Center(child: Text("Aún no tienes pedidos registrados"));
          }

          return ListView.builder(
            itemCount: pedidos.length,
            itemBuilder: (context, index) {
              final data = pedidos[index].data() as Map<String, dynamic>;
              final productos = data["productos"] as List<dynamic>? ?? [];

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ExpansionTile(
                  title: Text(
                    "Pedido #${index + 1} - \$${numero(data["total"])}",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("${texto(data["estado"])} • ${fechaTexto(data["fecha"])}"),
                  children: productos.map((producto) {
                    final p = producto as Map<String, dynamic>;

                    return ListTile(
                      title: Text(texto(p["nombre"])),
                      subtitle: Text(
                        "Cantidad: ${numero(p["cantidad"])} • Subtotal: \$${numero(p["subtotal"])}",
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}