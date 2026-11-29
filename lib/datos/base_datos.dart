import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../modelos/producto.dart';

/// Única puerta de acceso a SQLite. Aquí están las 4 operaciones del CRUD.
class BaseDatos {
  BaseDatos({DatabaseFactory? fabrica, String? ruta})
    : _fabrica = fabrica,
      _ruta = ruta;

  /// Instancia compartida por toda la app (las pruebas pueden reemplazarla).
  static BaseDatos instancia = BaseDatos();

  static const archivo = 'tienda.db';
  static const tabla = 'productos';

  final DatabaseFactory? _fabrica;
  final String? _ruta;
  Future<Database>? _apertura;

  /// Abre la base de datos la primera vez y reutiliza la misma conexión.
  Future<Database> get db => _apertura ??= _abrir();

  Future<Database> _abrir() async {
    final fabrica = _fabrica ?? databaseFactory;
    // El archivo se guarda en la carpeta privada de la app en el celular.
    final ruta = _ruta ?? join(await fabrica.getDatabasesPath(), archivo);

    return fabrica.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: 1,
        singleInstance: ruta != inMemoryDatabasePath,
        onCreate: _crearTablas,
      ),
    );
  }

  /// Se ejecuta una sola vez: cuando la base de datos todavía no existe.
  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tabla (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT NOT NULL DEFAULT '',
        precio REAL NOT NULL,
        stock INTEGER NOT NULL
      )
    ''');

    // Productos de ejemplo para que la lista no empiece vacía.
    const ejemplos = [
      Producto(
        nombre: 'Laptop',
        descripcion: 'Laptop de 15 pulgadas, 16 GB de RAM',
        precio: 3500,
        stock: 10,
      ),
      Producto(
        nombre: 'Mouse',
        descripcion: 'Mouse inalámbrico ergonómico',
        precio: 50,
        stock: 25,
      ),
      Producto(
        nombre: 'Teclado',
        descripcion: 'Teclado mecánico en español',
        precio: 120,
        stock: 15,
      ),
    ];
    for (final producto in ejemplos) {
      await db.insert(tabla, producto.toMap());
    }
  }

  // ---------- C: Create (crear) ----------

  /// Inserta un producto y devuelve el id que le asignó SQLite.
  Future<int> insertar(Producto producto) async {
    final base = await db;
    return base.insert(tabla, producto.toMap());
  }

  // ---------- R: Read (leer) ----------

  /// Lista los productos (los más nuevos primero). Si hay texto, filtra por nombre.
  Future<List<Producto>> listar({String busqueda = ''}) async {
    final base = await db;
    final texto = busqueda.trim();
    final filas = await base.query(
      tabla,
      // El signo ? evita inyección SQL: el valor se envía por separado.
      where: texto.isEmpty ? null : 'nombre LIKE ?',
      whereArgs: texto.isEmpty ? null : ['%$texto%'],
      orderBy: 'id DESC',
    );
    return filas.map(Producto.fromMap).toList();
  }

  // ---------- U: Update (actualizar) ----------

  /// Actualiza el producto que tiene ese id. Devuelve cuántas filas cambiaron.
  Future<int> actualizar(Producto producto) async {
    final base = await db;
    return base.update(
      tabla,
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  // ---------- D: Delete (eliminar) ----------

  /// Elimina el producto con ese id. Devuelve cuántas filas se borraron.
  Future<int> eliminar(int id) async {
    final base = await db;
    return base.delete(tabla, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> cerrar() async {
    final apertura = _apertura;
    _apertura = null;
    if (apertura != null) await (await apertura).close();
  }
}
