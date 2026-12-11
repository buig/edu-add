# Práctica 9: Partidas y objetos de un roguelike

⬅️ *Pertenece a la unidad* [UP6 · Bloque 2. Consultas con JPQL y relaciones entre objetos](../up6/bloque-2.md)

!!! info "Material necesario"
    Se te proporciona el diagrama del esquema (más abajo) y el propio script de creación de tablas, como **referencia** para diseñar bien tus entidades, y un fichero con datos de ejemplo:

    📄 [Descargar `roguelike-schema.sql`](../recursos/up6/roguelike-schema.sql) (esquema de referencia — no lo ejecutes, es solo para que compares tu diseño)

    📦 [Descargar `roguelike-import.sql`](../recursos/up6/roguelike-import.sql) (datos de ejemplo — ver punto 2 del enunciado sobre cómo usarlo)

## Contexto

Un estudio indie está desarrollando un catálogo de *roguelikes* de mazmorras generadas aleatoriamente, al estilo de títulos como *The Binding of Isaac*: cada **juego** del catálogo tiene varios **personajes** jugables, cada partida (*run*) se juega con uno de ellos, recorre una serie de **pisos** generados a partir de una **semilla**, y en el camino el jugador va recogiendo **objetos** que modifican sus estadísticas. Tu trabajo es modelar esa información con JPA y resolver un conjunto de consultas sobre las partidas registradas.

## Esquema de la base de datos

![Esquema de la base de datos roguelike](img/up6-practica-9/cap1.png)

El modelo tiene 5 tablas relacionadas entre sí:

- `juego` **1 a N** `personaje`: un juego del catálogo tiene varios personajes jugables (3-4 por juego).
- `personaje` **1 a N** `partida`: un personaje se puede usar en muchas partidas distintas.
- `partida` **N a M** `objeto`, a través de la tabla intermedia **con atributos propios** `objeto_recogido`: una partida recoge muchos objetos, y un objeto puede recogerse en muchas partidas distintas — pero además necesitamos guardar **en qué piso** y **en qué orden** se recogió cada objeto en cada partida concreta. Es exactamente el mismo caso que la relación `Alumno`–`Curso` con atributos que vimos en la UP5 (allí era `Inscripcion`; aquí es `objeto_recogido`).

```
juego (1) ──1:N──> personaje (1) ──1:N──> partida (1) ──N:M (con atributos)──> objeto
                                                        a través de objeto_recogido
```

## Enunciado

1. **Analiza el esquema** proporcionado (`roguelike-schema.sql`) y crea en tu proyecto Spring Boot las entidades necesarias para mapearlo con JPA, usando Lombok para reducir el código repetitivo. Configura `spring.jpa.hibernate.ddl-auto=create`, igual que en la Práctica 8: **no vas a ejecutar tú ningún script de creación de tablas**, se generan a partir de tus entidades al arrancar la aplicación.

    !!! warning "La relación N:M con atributos necesita su propia entidad"
        A diferencia de las tablas intermedias "puras" que viste en la Práctica 8 (sin columnas propias, mapeables con un simple `@ManyToMany` + `@JoinTable`), `objeto_recogido` **sí tiene atributos propios** (`piso_recogido`, `orden`), así que necesita su propia clase `@Entity` con una clave primaria compuesta — repasa el apartado **8.2** del Bloque 2 ("Con atributos de relación"), donde se explica el patrón `@Embeddable` + `@EmbeddedId` + `@MapsId` con el ejemplo de `Inscripcion`.

        Fíjate en el esquema: la PK de `objeto_recogido` la forman **las dos claves ajenas juntas** (`partida_id` + `objeto_id`), y el resto de columnas son todas `NOT NULL` — no hay ningún campo opcional en esta tabla.

    !!! warning "Evita las referencias recursivas"
        Igual que en la Práctica 8: cualquier relación que pueda formar un ciclo entre entidades (por ejemplo, la relación inversa de `Personaje` hacia `Partida`, o la de `Partida`/`Objeto` hacia `ObjetoRecogido`) debe excluirse de `toString()`, `equals()` y `hashCode()`.

2. Renombra el fichero descargado a `import.sql` y colócalo en `src/main/resources/`. Con `ddl-auto=create`, Hibernate lo detecta automáticamente y lo ejecuta justo después de crear las tablas.

    !!! warning "Necesario para que Hibernate lea `import.sql` correctamente"
        Este `import.sql` también tiene `INSERT` con varias filas repartidas en varias líneas. Añade esta línea a tu `application.properties` (la misma que ya usaste en la Práctica 8):

        ```properties
        spring.jpa.properties.hibernate.hbm2ddl.import_files_sql_extractor=org.hibernate.tool.schema.internal.script.MultiLineSqlScriptExtractor
        ```

3. Crea el **repositorio** (o repositorios) necesarios, usando `EntityManager` y JPQL, con un método por cada una de las siguientes consultas.
4. Comprueba el resultado de cada consulta mostrándolo por consola, en texto plano, desde un `CommandLineRunner`.

## Consultas a implementar

1. **Partidas de cada personaje.** Muestra el nombre del personaje, la semilla y el piso alcanzado de cada partida jugada con él.
2. **Objetos recogidos en una partida concreta.** Dada una semilla, muestra los objetos recogidos en esa partida, con el piso en el que se recogió cada uno y el orden de recogida (ordenados por ese orden).
3. **Popularidad de los objetos.** Para cada objeto, cuántas veces se ha recogido en total (en cualquier partida), de más a menos recogido.
4. **Partidas por personaje.** Para cada personaje, cuántas partidas se han jugado en total y cuántas de ellas están finalizadas.
5. **Objetos únicos en partidas finalizadas.** Muestra los objetos de rareza `UNICA` recogidos en partidas que hayan terminado (`finalizada = true`), indicando el personaje con el que se jugó esa partida y el piso en el que se consiguió el objeto.
6. **Partidas jugadas por juego.** Para cada juego del catálogo, cuántas partidas se han registrado en total (sumando las de todos sus personajes), de más a menos jugado.

!!! tip "Pistas"
    - Para la consulta 2 necesitas filtrar por un atributo de la **entidad relacionada** (`partida.semilla`), no de `ObjetoRecogido` directamente — igual que hacíamos con `i.curso.nombre` en el Bloque 2.
    - La consulta 3 es una agregación (`COUNT` + `GROUP BY`) sobre `ObjetoRecogido`, no sobre `Objeto` directamente.
    - La consulta 5 combina un `WHERE` sobre un atributo de `Objeto` (`rareza`) con otro sobre un atributo de `Partida` a través de la relación (`partida.finalizada`).
    - La consulta 6 encadena **dos saltos** de relación con notación de punto: desde `Partida` llegas a `Juego` a través de `p.personaje.juego` — no hace falta ningún `JOIN` explícito para esto, igual que en el apartado 4 del Bloque 2.

## Entrega

!!! note "Entrega"
    `ApellidosNombre-ADDP9.zip`, que debe contener:

    - La **carpeta `src`** completa del proyecto (entidades, repositorio(s) y el lanzador que ejecuta las 6 consultas).
    - Una **captura de pantalla** de la consola mostrando el resultado de cada una de las 6 consultas.
