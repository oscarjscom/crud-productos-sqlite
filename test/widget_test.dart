import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:lab13/datos/base_datos.dart';
import 'package:lab13/main.dart';
import 'package:lab13/modelos/producto.dart';

/// Las pruebas usan un SQLite real en la memoria de la computadora.
BaseDatos baseDePrueba() =>
    BaseDatos(fabrica: databaseFactoryFfiNoIsolate, ruta: inMemoryDatabasePath);

/// Para probar las pantallas se usa una base falsa (una lista en memoria),
/// porque el simulador de pruebas de Flutter no avanza las operaciones de SQLite.
class BaseEnLista extends BaseDatos {
  final List<Producto> _filas = [
    const Producto(id: 1, nombre: 'Laptop', precio: 3500, stock: 10),
    const Producto(id: 2, nombre: 'Mouse', precio: 50, stock: 25),
    const Producto(id: 3, nombre: 'Teclado', precio: 120, stock: 15),
  ];

  @override
  Future<List<Producto>> listar({String busqueda = ''}) async {
    final texto = busqueda.trim().toLowerCase();
    return _filas.reversed
        .where((p) => p.nombre.toLowerCase().contains(texto))
        .toList();
  }

  @override
  Future<int> insertar(Producto producto) async {
    final id = _filas.length + 1;
    _filas.add(Producto.fromMap({...producto.toMap(), 'id': id}));
    return id;
  }

  @override
  Future<int> actualizar(Producto producto) async {
    _filas[_filas.indexWhere((p) => p.id == producto.id)] = producto;
    return 1;
  }

  @override
  Future<int> eliminar(int id) async {
    _filas.removeWhere((p) => p.id == id);
    return 1;
  }
}

void main() {
  setUpAll(sqfliteFfiInit);

  group('CRUD en SQLite', () {
    late BaseDatos base;

    setUp(() => base = baseDePrueba());
    tearDown(() => base.cerrar());

    test('Create: insertar asigna un id nuevo', () async {
      final id = await base.insertar(
        const Producto(nombre: 'Monitor', precio: 800, stock: 8),
      );
      final productos = await base.listar();

      expect(id, 4); // ya había 3 productos de ejemplo
      expect(productos.first.nombre, 'Monitor');
      expect(productos.length, 4);
    });

    test('Read: listar y buscar por nombre', () async {
      expect((await base.listar()).length, 3);
      expect((await base.listar(busqueda: 'mou')).single.nombre, 'Mouse');
      expect(await base.listar(busqueda: 'zzz'), isEmpty);
    });

    test('Read: un texto con comillas no rompe la consulta', () async {
      expect(await base.listar(busqueda: "' OR 1=1 --"), isEmpty);
    });

    test('Update: actualizar cambia solo ese producto', () async {
      final mouse = (await base.listar(busqueda: 'Mouse')).single;
      final filas = await base.actualizar(
        Producto(id: mouse.id, nombre: 'Mouse Gamer', precio: 90, stock: 5),
      );

      expect(filas, 1);
      expect((await base.listar(busqueda: 'Gamer')).single.precio, 90);
      expect((await base.listar()).length, 3);
    });

    test('Delete: eliminar borra el producto', () async {
      final teclado = (await base.listar(busqueda: 'Teclado')).single;

      expect(await base.eliminar(teclado.id!), 1);
      expect((await base.listar()).length, 2);
    });
  });

  group('Pantallas', () {
    Future<void> iniciar(WidgetTester tester, [Size? tamano]) async {
      BaseDatos.instancia = BaseEnLista();
      tester.view.physicalSize = tamano ?? const Size(420, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const CrudApp());
      await tester.pumpAndSettle();
    }

    testWidgets('Muestra los productos guardados', (tester) async {
      await iniciar(tester);

      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('Mouse'), findsOneWidget);
      expect(find.text('Teclado'), findsOneWidget);
    });

    testWidgets('Crear: valida el formulario y guarda', (tester) async {
      await iniciar(tester);
      await tester.tap(find.text('Nuevo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar'));
      await tester.pump();
      expect(find.text('Escribe el nombre'), findsOneWidget);

      final campos = find.byType(TextFormField);
      await tester.enterText(campos.at(0), 'Audífonos');
      await tester.enterText(campos.at(2), '199,90');
      await tester.enterText(campos.at(3), '7');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Producto registrado'), findsOneWidget);
      expect(find.text('Audífonos'), findsOneWidget);
      expect(find.textContaining('S/ 199.90'), findsOneWidget);
    });

    testWidgets('Editar: carga los datos y los actualiza', (tester) async {
      await iniciar(tester);
      await tester.tap(find.text('Mouse'));
      await tester.pumpAndSettle();
      expect(find.text('Editar producto'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Mouse Gamer');
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();

      expect(find.text('Mouse Gamer'), findsOneWidget);
      expect(find.text('Mouse'), findsNothing);
    });

    testWidgets('Eliminar: pide confirmación y borra', (tester) async {
      await iniciar(tester);
      await tester.tap(find.byTooltip('Eliminar').first);
      await tester.pumpAndSettle();

      // Cancelar no borra nada.
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.text('Teclado'), findsOneWidget);

      await tester.tap(find.byTooltip('Eliminar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      expect(find.text('Teclado'), findsNothing);
      expect(find.text('Producto eliminado'), findsOneWidget);
    });

    testWidgets('Buscar: filtra y avisa si no hay resultados', (tester) async {
      await iniciar(tester);
      await tester.enterText(find.byType(TextField), 'lap');
      await tester.pumpAndSettle();
      expect(find.text('Laptop'), findsOneWidget);
      expect(find.text('Mouse'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No se encontraron productos'), findsOneWidget);
    });

    testWidgets('Cabe en un celular pequeño (320x568)', (tester) async {
      await iniciar(tester, const Size(320, 568));
      await tester.tap(find.text('Nuevo'));
      await tester.pumpAndSettle();

      expect(find.text('Nuevo producto'), findsOneWidget);
    });
  });
}
