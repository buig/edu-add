# Práctica 6 Ampliación: Mapeo de entidades de un taller mecánico

⬅️ *Pertenece a la unidad* [UP4](../up4/bloque-1.md)

## Enunciado

Crea una base de datos **nueva** (distinta de la de la Práctica 6) que modele la gestión de un taller mecánico, con las siguientes entidades:

- `Cliente`
- `Vehiculo`
- `Mecanico`
- `Pieza`
- `Proveedor`
- `OrdenReparacion`

Se deben usar las mismas anotaciones que en la Práctica 6:

- Entidad del sistema, tabla de BD con el nombre asociado o nombre por defecto.
- Autogenerador de `getters y setters, equals, toString y hashCode`.
- Constructor lleno y constructor vacío.
- Clave primaria autogenerada.
- Atributo mapeable con sus distintos atributos de comportamiento: estrategia de generación de clave primaria, `nullable`, longitud máxima, valor único, precisión, escala, enumeración mediante `String`.

!!! warning "Todavía sin relaciones reales"
    No implementes relaciones entre entidades (eso lo veremos en la UP5: `@ManyToOne`, `@OneToMany`...). Donde una entidad esté conceptualmente relacionada con otra, añade un **atributo `@Transient`** del tipo de la clase relacionada: existirá en el objeto Java, pero **no generará columna ni clave foránea** en la base de datos.

## Entidades a implementar

| Entidad | Campos (y restricción que practica) | Atributo `@Transient` |
| --- | --- | --- |
| `Cliente` | `id` (PK autogenerada), `nombre`, `apellidos`, `dni` (**único**, longitud 9), `telefono`, `email` (**único**) | — |
| `Vehiculo` | `id`, `matricula` (**única**, longitud máxima 8), `marca`, `modelo`, `anioFabricacion` (int), `kilometraje` (int, **`nullable=false`**) | `cliente` (tipo `Cliente`) |
| `Mecanico` | `id`, `nombre`, `apellidos`, `especialidad` (**enum como `String`**: `MOTOR`, `ELECTRICIDAD`, `CHAPA`, `NEUMATICOS`), `fechaContratacion` (`LocalDate`), `aniosExperiencia` (int) | — |
| `Pieza` | `id`, `nombre`, `codigo` (**único**, longitud fija 6), `precio` (`BigDecimal`, **precisión 6 / escala 2**), `stock` (int), `disponible` (boolean) | — |
| `Proveedor` | `id`, `nombre`, `cif` (**único**), `telefono`, `email` (**`nullable=true`**), `activo` (boolean) | — |
| `OrdenReparacion` | `id`, `descripcion` (longitud máxima 255), `fechaEntrada` (`LocalDate`), `estado` (**enum como `String`**: `PENDIENTE`, `EN_PROCESO`, `FINALIZADA`), `costeEstimado` (`BigDecimal`, **precisión 7 / escala 2**) | `vehiculo` (tipo `Vehiculo`) y `mecanico` (tipo `Mecanico`) |

## Funcionalidad del sistema

- Generar un programa que autogenere la BD y sus 6 tablas.
- Realizar el mapeo completo de las 6 entidades: únicamente atributos e identificador (sin relaciones reales, solo los atributos `@Transient` indicados en la tabla anterior).
- Añadir el fichero `import.sql` (lo tienes más abajo) con al menos **5 registros por entidad**, y comprobar que Hibernate lo importa automáticamente al arrancar.
- Crear, para **cada una de las 6 entidades**, una clase `TestX` (siguiendo el mismo patrón que `TestAlumno` de la Práctica 6) dentro de la carpeta `test` interna del paquete, que recorra el ciclo de vida completo (`TRANSIENT → MANAGED → modificación → DETACHED → MERGE`) usando operaciones CRUD y dejando rastro con `Logger`.
- Invocar las 6 clases de test desde un único `CommandLineRunner`.

## Fichero de importación de datos

```sql
-- Clientes
insert into cliente (nombre, apellidos, dni, telefono, email) values ('María', 'Gómez Ruiz', '11111111A', '611111111', 'maria.gomez@example.com');
insert into cliente (nombre, apellidos, dni, telefono, email) values ('Javier', 'Soler Martí', '22222222B', '622222222', 'javier.soler@example.com');
insert into cliente (nombre, apellidos, dni, telefono, email) values ('Lucía', 'Navarro Peris', '33333333C', '633333333', 'lucia.navarro@example.com');
insert into cliente (nombre, apellidos, dni, telefono, email) values ('Carlos', 'Ibáñez Pla', '44444444D', '644444444', 'carlos.ibanez@example.com');
insert into cliente (nombre, apellidos, dni, telefono, email) values ('Elena', 'Prats Vidal', '55555555E', '655555555', 'elena.prats@example.com');

-- Vehículos
insert into vehiculo (matricula, marca, modelo, anio_fabricacion, kilometraje) values ('1234ABC', 'Seat', 'Ibiza', 2018, 85000);
insert into vehiculo (matricula, marca, modelo, anio_fabricacion, kilometraje) values ('5678BCD', 'Renault', 'Clio', 2020, 42000);
insert into vehiculo (matricula, marca, modelo, anio_fabricacion, kilometraje) values ('9012CDE', 'Ford', 'Fiesta', 2016, 120000);
insert into vehiculo (matricula, marca, modelo, anio_fabricacion, kilometraje) values ('3456DEF', 'Toyota', 'Corolla', 2022, 15000);
insert into vehiculo (matricula, marca, modelo, anio_fabricacion, kilometraje) values ('7890EFG', 'Peugeot', '208', 2019, 60000);

-- Mecánicos
insert into mecanico (nombre, apellidos, especialidad, fecha_contratacion, anios_experiencia) values ('Pedro', 'Martín Castro', 'MOTOR', '2015-03-01', 12);
insert into mecanico (nombre, apellidos, especialidad, fecha_contratacion, anios_experiencia) values ('Sara', 'Domínguez León', 'ELECTRICIDAD', '2018-07-15', 8);
insert into mecanico (nombre, apellidos, especialidad, fecha_contratacion, anios_experiencia) values ('Iván', 'Cortés Molina', 'CHAPA', '2012-01-10', 15);
insert into mecanico (nombre, apellidos, especialidad, fecha_contratacion, anios_experiencia) values ('Nuria', 'Vidal Esteve', 'NEUMATICOS', '2020-09-01', 5);
insert into mecanico (nombre, apellidos, especialidad, fecha_contratacion, anios_experiencia) values ('Raúl', 'Ferrer Campos', 'MOTOR', '2017-11-20', 9);

-- Piezas
insert into pieza (nombre, codigo, precio, stock, disponible) values ('Filtro de aceite', 'FLT001', 12.50, 40, true);
insert into pieza (nombre, codigo, precio, stock, disponible) values ('Pastillas de freno', 'FRN002', 35.90, 25, true);
insert into pieza (nombre, codigo, precio, stock, disponible) values ('Batería 60Ah', 'BAT003', 89.99, 10, true);
insert into pieza (nombre, codigo, precio, stock, disponible) values ('Neumático 195/65R15', 'NEU004', 65.00, 16, true);
insert into pieza (nombre, codigo, precio, stock, disponible) values ('Correa de distribución', 'COR005', 48.75, 0, false);

-- Proveedores
insert into proveedor (nombre, cif, telefono, email, activo) values ('Recambios Levante SL', 'B12345678', '961111111', 'contacto@recambioslevante.com', true);
insert into proveedor (nombre, cif, telefono, email, activo) values ('AutoPiezas Valencia SA', 'A87654321', '961222222', NULL, true);
insert into proveedor (nombre, cif, telefono, email, activo) values ('Ibérica de Lubricantes SL', 'B11223344', '961333333', 'info@ibericalub.com', true);
insert into proveedor (nombre, cif, telefono, email, activo) values ('Neumáticos del Turia SL', 'B55667788', '961444444', NULL, false);
insert into proveedor (nombre, cif, telefono, email, activo) values ('Talleres Suministros CV SL', 'B99887766', '961555555', 'ventas@suministroscv.com', true);

-- Órdenes de reparación
insert into orden_reparacion (descripcion, fecha_entrada, estado, coste_estimado) values ('Cambio de aceite y filtros', '2026-01-10', 'FINALIZADA', 65.00);
insert into orden_reparacion (descripcion, fecha_entrada, estado, coste_estimado) values ('Revisión frenos delanteros', '2026-01-15', 'EN_PROCESO', 120.50);
insert into orden_reparacion (descripcion, fecha_entrada, estado, coste_estimado) values ('Sustitución batería', '2026-01-20', 'PENDIENTE', 95.00);
insert into orden_reparacion (descripcion, fecha_entrada, estado, coste_estimado) values ('Cambio de neumáticos', '2026-02-01', 'FINALIZADA', 260.00);
insert into orden_reparacion (descripcion, fecha_entrada, estado, coste_estimado) values ('Diagnóstico avería eléctrica', '2026-02-05', 'EN_PROCESO', 150.75);
```

!!! note "Nombres de columna"
    El `import.sql` usa nombres de columna en *snake_case* (`anio_fabricacion`, `fecha_contratacion`...). Si tu `physical-strategy` de Hibernate convierte automáticamente el *camelCase* de los atributos Java a *snake_case* (como ya configuramos en la UP4), no tendrás que tocar nada; si no, ajusta los nombres de columna en tus entidades o en este fichero para que coincidan.

## Entrega

!!! warning "Test Unitario vs Test de funcionamiento propio"
    Recuerda, igual que en la Práctica 6, que la carpeta `test` dentro del paquete `java/com.usuario.proyecto` no es la carpeta `test` en paralelo con `main`. Las 6 clases `TestX` van en esa carpeta `test` interna, no entre los tests unitarios del proyecto.

!!! note "Entrega"
    `ApellidosNombre-ADDP6AMP.zip`, que debe contener:

    - Un **PDF** con capturas de la consola de Spring mostrando cómo Hibernate crea las 6 tablas e importa los datos, y el recorrido completo del ciclo de vida (`TRANSIENT → MANAGED → DETACHED → MERGE`) de, al menos, **dos** de las seis entidades.
    - La **carpeta `src`** completa del proyecto (con las 6 entidades, las 6 clases `TestX`, el `CommandLineRunner` y el `import.sql`).
