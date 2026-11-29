/// Un producto. Cada objeto de esta clase es una fila de la tabla "productos".
class Producto {
  /// Lo asigna SQLite al guardar; es null mientras el producto es nuevo.
  final int? id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;

  const Producto({
    this.id,
    required this.nombre,
    this.descripcion = '',
    required this.precio,
    required this.stock,
  });

  /// De objeto a Map: así lo recibe SQLite para insertar o actualizar.
  Map<String, Object?> toMap() => {
    'id': id,
    'nombre': nombre,
    'descripcion': descripcion,
    'precio': precio,
    'stock': stock,
  };

  /// De Map a objeto: así llega cada fila cuando se consulta la tabla.
  factory Producto.fromMap(Map<String, Object?> fila) => Producto(
    id: fila['id'] as int,
    nombre: fila['nombre'] as String,
    descripcion: fila['descripcion'] as String,
    precio: (fila['precio'] as num).toDouble(),
    stock: fila['stock'] as int,
  );
}
