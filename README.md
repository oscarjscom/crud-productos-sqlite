# CRUD de productos con SQLite

App para **Android** (emulador o celular) que registra, lista, edita y elimina productos guardados en el propio dispositivo con **SQLite**. No usa APIs ni necesita internet.

## Capturas

| Lista de productos | Nuevo producto | Validación | Formulario lleno |
|:---:|:---:|:---:|:---:|
| <img src="capturas/01_lista.png" width="200" alt="Lista de productos"> | <img src="capturas/02_nuevo.png" width="200" alt="Formulario para un producto nuevo"> | <img src="capturas/03_validacion.png" width="200" alt="Mensajes de validación"> | <img src="capturas/04_formulario_lleno.png" width="200" alt="Formulario lleno"> |

| Producto registrado | Editar | Eliminar | Buscar |
|:---:|:---:|:---:|:---:|
| <img src="capturas/05_creado.png" width="200" alt="Producto registrado en la lista"> | <img src="capturas/06_editar.png" width="200" alt="Editar producto"> | <img src="capturas/07_eliminar.png" width="200" alt="Confirmación para eliminar"> | <img src="capturas/08_buscar.png" width="200" alt="Búsqueda por nombre"> |

## Diseño

- Encabezado con imagen y esquinas redondeadas, con saludo e ícono de tienda.
- Fondo ilustrado con tarjetas de **vidrio** (`widgets/vidrio.dart`).
- Resumen del inventario: productos, unidades y valor total.
- Cada producto tiene un color y una etiqueta de stock: verde, naranja (menos de 10) o **Agotado**.
- Botones con degradado, tipografía **Poppins** e ícono propio de la app.

## Operaciones del CRUD

| Operación | En la app | Método (`datos/base_datos.dart`) | SQL equivalente |
|---|---|---|---|
| **Create** | Botón **Nuevo** y Guardar | `insertar` | `INSERT INTO productos ...` |
| **Read** | Lista y buscador | `listar` | `SELECT * FROM productos WHERE nombre LIKE ? ORDER BY id DESC` |
| **Update** | Lápiz o tocar el producto | `actualizar` | `UPDATE productos SET ... WHERE id = ?` |
| **Delete** | Papelera y confirmar | `eliminar` | `DELETE FROM productos WHERE id = ?` |

## Tabla

```sql
CREATE TABLE productos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT NOT NULL DEFAULT '',
  precio REAL NOT NULL,
  stock INTEGER NOT NULL
);
```

La base de datos `tienda.db` se crea la primera vez que se abre la app, con 3 productos de ejemplo.

## Paquetes

- [`sqflite`](https://pub.dev/packages/sqflite): SQLite para Flutter.
- [`path`](https://pub.dev/packages/path): arma la ruta del archivo de la base de datos.
- [`sqflite_common_ffi`](https://pub.dev/packages/sqflite_common_ffi): solo para las pruebas en la computadora.

## Cómo ejecutarlo

Conecta un celular Android con la depuración USB activada, o inicia un emulador.

```bash
flutter pub get
flutter run
```

Para generar el instalador (`.apk`):

```bash
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

Pruebas automáticas:

```bash
flutter test
```

## Estructura

```
.
├── lib/
│   ├── main.dart                  # App, tema y rutas
│   ├── modelos/producto.dart      # Clase Producto y conversión a Map
│   ├── datos/base_datos.dart      # SQLite: crear la tabla y las 4 operaciones
│   ├── tema/tema.dart             # Colores y tema global
│   ├── widgets/                   # Encabezado, fondo, vidrio, tarjeta y botón
│   ├── pantallas/
│   │   ├── lista_pantalla.dart    # Listar, buscar y eliminar
│   │   └── formulario_pantalla.dart  # Crear y editar
│   └── utils/formato.dart         # Formato del precio
├── assets/                        # Imágenes y fuente Poppins
└── test/                          # Pruebas del CRUD y de las pantallas
```

## Créditos

- Tipografía [Poppins](https://fonts.google.com/specimen/Poppins), bajo la licencia SIL Open Font License.
