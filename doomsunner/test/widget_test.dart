// Importa utilidades de UI solo si necesitas buscar widgets o iconos específicos.
import 'package:flutter/material.dart';
// Importa el framework de pruebas de widgets de Flutter.
import 'package:flutter_test/flutter_test.dart';
// Importa la aplicación DOOM-SUN desde el paquete del proyecto.
import 'package:doomsunner/main.dart';

void main() {
  // Prueba 1: comprueba que la app monta y muestra datos iniciales clave.
  testWidgets('DOOM-SUN carga la marca, obras y pack coleccionable',
          (WidgetTester tester) async {
        // Renderiza la app raíz y espera el primer frame.
        await tester.pumpWidget(const DoomSunApp());

        // Verifica que aparece la cabecera de la tienda.
        expect(find.text('DOOM-SUN'), findsOneWidget);

        // Comprueba que existen obras de distintas categorías en el catálogo inicial.
        expect(find.text('Eclipse de Ceniza'), findsOneWidget);
        expect(find.text('Kurogane Vol. 1'), findsOneWidget);

        // Verifica que el pack coleccionable muestra los datos de la tienda asociada.
        expect(find.text('Pack Integral Solar Flare'), findsOneWidget);
        expect(find.textContaining('Órbita Cómic'), findsOneWidget);
      });

  // Prueba 2: comprueba el buscador por autor o referencia.
  testWidgets('Filtra el catálogo al buscar por referencia o autor',
          (WidgetTester tester) async {
        // Monta la tienda.
        await tester.pumpWidget(const DoomSunApp());

        // Escribe una referencia concreta en el campo de búsqueda.
        await tester.enterText(find.byType(TextField).first, 'REF-MHW-07');
        // Reconstruye el widget tras el cambio de estado.
        await tester.pump();

        // Solo debería quedar visible el manhwa correspondiente.
        expect(find.text('Torre de Cristal'), findsOneWidget);
        expect(find.text('Eclipse de Ceniza'), findsNothing);
      });

  // Prueba 3: comprueba que se puede añadir un artículo al carrito y abrirlo.
  testWidgets('Añade un artículo al carrito y muestra su total',
          (WidgetTester tester) async {
        // Monta la tienda.
        await tester.pumpWidget(const DoomSunApp());

        // Pulsa el primer botón "Añadir" disponible en el catálogo.
        await tester.tap(find.widgetWithText(FilledButton, 'Añadir').first);
        await tester.pump();

        // Abre el diálogo del carrito desde el icono de la barra superior.
        await tester.tap(find.byIcon(Icons.shopping_cart));
        await tester.pumpAndSettle();

        // Verifica que se abre el modal y se muestra el total en euros.
        expect(find.text('Carrito · DOOM-SUN'), findsOneWidget);
        expect(find.textContaining('€'), findsWidgets);
      });
}
