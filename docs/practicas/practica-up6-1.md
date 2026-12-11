# Práctica 8: CRUD y consultas JPQL sobre la base de datos Star Wars

⬅️ *Pertenece a la unidad* [UP6 · Bloque 2. Consultas con JPQL y relaciones entre objetos](../up6/bloque-2.md)

!!! info "Material necesario"
    Se te proporciona el diagrama del esquema (más abajo) y el propio script de creación de tablas, como **referencia** para diseñar bien tus entidades, y un fichero con datos de ejemplo:

    📄 [Descargar `stawars_schema.sql`](../recursos/up6/stawars_schema.sql) (esquema de referencia — no lo ejecutes, es solo para que compares tu diseño)

    📦 [Descargar `import-starwars.sql`](../recursos/up6/import-starwars.sql) (datos de ejemplo — ver punto 2 del enunciado sobre cómo usarlo)

## Contexto

El Departamento de Informática de la Galaxia Imperial necesita reconstruir y explotar la información de su base de datos sobre el universo Star Wars. Tienes el esquema de referencia de la base de datos y un conjunto de datos de ejemplo ya preparado; tu trabajo es construir, en Spring Boot, las entidades JPA que generen esa base de datos **a partir del código**, y resolver una serie de consultas.

## Esquema de la base de datos

![Esquema de la base de datos Star Wars](img/up6-practica-8/cap1.png)

## Enunciado

1. **Analiza el esquema** proporcionado (`stawars_schema.sql` y el diagrama) y crea en tu proyecto Spring Boot las entidades necesarias para mapearlo con JPA, usando Lombok para reducir el código repetitivo (`@Getter`, `@Setter`, constructores, etc.). Configura `spring.jpa.hibernate.ddl-auto=create`, igual que en la UP4: **no vas a ejecutar tú ningún script de creación de tablas** — es la base de datos la que se genera a partir de tus entidades al arrancar la aplicación, no al revés.

    !!! warning "Evita las referencias recursivas"
        Dos de las tablas (`character_affiliations` y `character_films`) son tablas intermedias **sin columnas propias**: no necesitas crear una entidad para cada una, puedes mapearlas directamente como una relación `@ManyToMany` con `@JoinTable`. Además, recuerda que cualquier relación que pueda formar un ciclo entre entidades (por ejemplo, si decides mapear la relación inversa de `Planet` hacia `Character`) debe excluirse de `toString()`, `equals()` y `hashCode()` para evitar bucles infinitos — tal como vimos en la UP5 y en la UP6.

2. Renombra el fichero descargado a `import.sql` y colócalo en `src/main/resources/`. Con `ddl-auto=create`, Hibernate lo detecta automáticamente y lo ejecuta justo después de crear las tablas: así, al arrancar la aplicación, tendrás tanto el esquema como los datos de ejemplo cargados, sin ejecutar nada a mano (igual que hicimos en la Práctica 6).

    !!! warning "Necesario para que Hibernate lea `import.sql` correctamente"
        El `import.sql` que descargas tiene `INSERT` repartidos en **varias líneas** (por legibilidad). Por defecto, Hibernate asume que cada sentencia del fichero ocupa **una sola línea**, así que con un `INSERT` multilínea fallará al importarlo (o lo cortará a mitad). Para que lo lea bien, añade esta línea a tu `application.properties`:

        ```properties
        spring.jpa.properties.hibernate.hbm2ddl.import_files_sql_extractor=org.hibernate.tool.schema.internal.script.MultiLineSqlScriptExtractor
        ```

        Por partes, qué hace cada trozo:

        - **`spring.jpa.properties.*`**: es el prefijo que usa Spring Boot para "reenviar" la propiedad tal cual a la configuración nativa de Hibernate, sin pasar por ninguna propiedad propia de Spring Boot — todo lo que pongas después de ese prefijo es una clave de Hibernate, no de Spring.
        - **`hibernate.hbm2ddl.import_files_sql_extractor`**: es la propiedad concreta de Hibernate que decide **cómo se trocean en sentencias** los ficheros que importa tras generar el esquema (el subsistema `hbm2ddl` es el que crea las tablas a partir de tus entidades y el que, justo después, ejecuta `import.sql`).
        - **`MultiLineSqlScriptExtractor`**: es la clase que hace ese troceado. Por defecto Hibernate usa `SingleLineSqlScriptExtractor`, que corta cada sentencia por salto de línea (de ahí el fallo con tus `INSERT` multilínea). `MultiLineSqlScriptExtractor` en cambio lee el fichero entero y corta cada sentencia por el `;` que la cierra, sin importar en cuántas líneas esté repartida.

3. Crea el **repositorio** (o repositorios) necesarios, usando `EntityManager` y JPQL (tal como hemos visto en el Bloque 1 y el Bloque 2 de esta unidad), con un método por cada una de las siguientes consultas.
4. Comprueba el resultado de cada consulta mostrándolo por consola, en texto plano, desde un `CommandLineRunner`.

## Consultas a implementar

1. **Personajes, planeta de origen y películas en las que aparecen.** Muestra el nombre de cada personaje, el nombre de su planeta de origen y el título de cada película en la que aparece.
2. **Número de personajes por afiliación y película.** Obtén, para cada combinación de afiliación y película, cuántos personajes distintos con esa afiliación aparecen en esa película.
3. **Muertes: quién muere, quién mata, planeta de cada uno y película.** Muestra todas las muertes registradas indicando: nombre del personaje que muere y su planeta; nombre del personaje que lo mata y su planeta; y el título de la película en la que ocurre.
4. **Personajes por planeta y número de películas en las que participan.** Para cada planeta, muestra cuántos personajes proceden de ese planeta y en cuántas películas distintas han aparecido en total esos personajes.
5. **Muertes por película y afiliación del asesino.** Muestra, para cada película y afiliación del asesino, cuántas muertes se han producido.

!!! tip "Pistas"
    - Para las consultas 3 y 5 necesitarás recorrer, dentro de la misma consulta JPQL, dos relaciones distintas hacia la entidad `Character` (quién muere y quién mata) — revisa cómo lo hacíamos con la notación de punto en el Bloque 2.
    - En la consulta 4 piensa si te interesa partir de `Character` o de `Planet`: según por dónde empieces, los planetas sin ningún personaje asociado aparecerán o no en el resultado.
    - Ninguna de las 5 consultas pide una entidad completa, sino una combinación de columnas de varias entidades: el tipo de resultado de tu `TypedQuery` será `Object[]`.

## Entrega

!!! note "Entrega"
    `ApellidosNombre-ADDP8.zip`, que debe contener:

    - La **carpeta `src`** completa del proyecto (entidades, repositorio(s) y el lanzador que ejecuta las 5 consultas).
    - Una **captura de pantalla** de la consola mostrando el resultado de cada una de las 5 consultas.
