# Bloque 2. Consultas con JPQL y relaciones entre objetos

Este es el bloque más importante de la unidad. Ya sabemos buscar por clave primaria (`find()`) y traer todos los registros (`findAll()` con un JPQL mínimo); ahora vamos a aprender a **filtrar**, a **recibir parámetros** de forma segura, y sobre todo a **consultar relaciones entre objetos** sin caer en los problemas de carga perezosa que vimos en la UP5.

Recuperamos el modelo completo de la UP5 (relación N a M con atributos):

![Modelo Alumno – Inscripción – Curso](img/cap1.png)

## 1. JPQL no es SQL

**JPQL** (*Java Persistence Query Language*) se parece mucho a SQL en la sintaxis, pero trabaja sobre **entidades y sus atributos**, no sobre tablas y columnas. Esta diferencia es la que lo hace tan potente para recorrer relaciones:

| | SQL | JPQL |
| --- | --- | --- |
| Sobre qué consulta | Tablas y columnas | Entidades (clases) y sus atributos |
| Nombres sensibles a mayúsculas | Según el SGBD | Los nombres de entidad y atributo, **sí** (deben coincidir con la clase Java) |
| Relaciones | Se recorren con `JOIN` explícito sobre claves ajenas | Se recorren con notación de punto (`a.curso.nombre`) directamente, sin que tengas que saber cómo está la FK en la BD |
| Resultado | Filas y columnas | Objetos Java (entidades completas, o los campos que pidas) |

```java
// SQL que ya conocías
SELECT * FROM alumno WHERE email = ?

// JPQL equivalente
SELECT a FROM Alumno a WHERE a.email = :email
```

Hibernate traduce cada JPQL a SQL real contra la base de datos configurada; por eso puedes cambiar de motor (MySQL, PostgreSQL...) sin tocar ni una sola consulta JPQL.

## 2. Consultas con parámetros

Igual que en la UP2 con Connector/Python, **nunca** debes concatenar valores dentro de una consulta JPQL: se usan parámetros con nombre, introducidos con `:` y resueltos con `setParameter()`.

```java
public Alumno buscarPorEmail(String email) {
    return entityManager
            .createQuery("SELECT a FROM Alumno a WHERE a.email = :email", Alumno.class)
            .setParameter("email", email)
            .getSingleResult();
}
```

!!! warning "`getSingleResult()` lanza excepción"
    A diferencia de `find()`, que devuelve `null` si no encuentra nada, `getSingleResult()` **lanza una excepción** (`NoResultException`) si no hay ningún resultado, y otra distinta (`NonUniqueResultException`) si hay más de uno. Dos formas de evitar sorpresas:

    - Si esperas 0 o 1 resultado, usa `getResultList()` y comprueba si la lista está vacía (`isEmpty()`).
    - Si esperas exactamente 1 (como aquí, buscando por un campo único), captura `NoResultException` o valida antes que el dato existe.

## 3. Filtros: `WHERE`, `LIKE`, `BETWEEN`, `IN`

Los mismos operadores que ya conoces de SQL funcionan en JPQL, siempre sobre atributos de la entidad:

```java
// Alumnos cuyo apellido empieza por "Gar"
public List<Alumno> buscarPorApellido(String prefijo) {
    return entityManager
            .createQuery("SELECT a FROM Alumno a WHERE a.apellidos LIKE :prefijo", Alumno.class)
            .setParameter("prefijo", prefijo + "%")
            .getResultList();
}

// Inscripciones con calificación dentro de un rango
public List<Inscripcion> buscarPorRangoNota(double minimo, double maximo) {
    return entityManager
            .createQuery(
                    "SELECT i FROM Inscripcion i WHERE i.calificacion BETWEEN :min AND :max",
                    Inscripcion.class)
            .setParameter("min", minimo)
            .setParameter("max", maximo)
            .getResultList();
}

// Cursos cuyo código está en una lista concreta
public List<Curso> buscarPorCodigos(List<String> codigos) {
    return entityManager
            .createQuery("SELECT c FROM Curso c WHERE c.codigo IN :codigos", Curso.class)
            .setParameter("codigos", codigos)
            .getResultList();
}
```

## 4. Consultando a través de relaciones

Aquí es donde JPQL se diferencia claramente de SQL: para filtrar por un atributo de una entidad **relacionada**, basta con la notación de punto, **sin escribir ningún JOIN**. Hibernate genera el JOIN por nosotros a partir del mapeo de la relación.

```java
// Inscripciones de un alumno concreto, buscando por su DNI
public List<Inscripcion> buscarInscripcionesPorDniAlumno(String dni) {
    return entityManager
            .createQuery(
                    "SELECT i FROM Inscripcion i WHERE i.alumno.dni = :dni",
                    Inscripcion.class)
            .setParameter("dni", dni)
            .getResultList();
}

// Alumnos matriculados en un curso concreto, buscando por el nombre del curso
public List<Alumno> buscarAlumnosPorCurso(String nombreCurso) {
    return entityManager
            .createQuery(
                    "SELECT i.alumno FROM Inscripcion i WHERE i.curso.nombre = :nombreCurso",
                    Alumno.class)
            .setParameter("nombreCurso", nombreCurso)
            .getResultList();
}
```

Fíjate en el segundo ejemplo: el `SELECT` no pide `i`, sino `i.alumno` — es decir, le pedimos a JPQL que nos devuelva directamente los objetos `Alumno` relacionados con cada inscripción que cumpla el filtro, no las inscripciones en sí.

### 4.1. `JOIN` explícito (cuando el punto no basta)

La notación de punto funciona bien para *filtrar*, pero si necesitas **seleccionar campos de ambas entidades a la vez**, o aplicar condiciones sobre varias relaciones distintas, necesitas un `JOIN` explícito con un alias propio:

```java
// Nombre del alumno + nombre del curso + calificación, para todas las inscripciones
public List<Object[]> listadoCompleto() {
    return entityManager
            .createQuery(
                    "SELECT a.nombre, c.nombre, i.calificacion " +
                    "FROM Inscripcion i " +
                    "JOIN i.alumno a " +
                    "JOIN i.curso c",
                    Object[].class)
            .getResultList();
}
```

Cada posición del `Object[]` corresponde a una columna del `SELECT`, en el mismo orden: `fila[0]` será el nombre del alumno, `fila[1]` el del curso, `fila[2]` la calificación.

### 4.2. `JOIN FETCH`: evitar el problema N+1

Recuerda de la UP5 que, por defecto, muchas relaciones se cargan de forma **perezosa** (*lazy*): si accedes a `alumno.getInscripciones()` fuera de una transacción activa, salta un `LazyInitializationException`. Incluso dentro de la transacción, si recorres una lista de alumnos y para cada uno accedes a sus inscripciones, Hibernate lanzará **una consulta por cada alumno** (el llamado *problema N+1*): una para traer los alumnos, y N más, una por cada uno, para traer sus inscripciones.

`JOIN FETCH` le dice a Hibernate que traiga la relación **en la misma consulta**, de una sola vez:

```java
public List<Alumno> buscarTodosConInscripciones() {
    return entityManager
            .createQuery(
                    "SELECT DISTINCT a FROM Alumno a JOIN FETCH a.inscripciones",
                    Alumno.class)
            .getResultList();
}
```

!!! tip "¿Por qué `DISTINCT`?"
    Al hacer `JOIN FETCH` sobre una relación "a muchos" (un alumno con varias inscripciones), el resultado del `JOIN` en SQL tiene una fila por cada combinación alumno-inscripción. Sin `DISTINCT`, el mismo alumno aparecería repetido en la lista de resultados (uno por cada inscripción que tenga). `DISTINCT` en JPQL elimina esos duplicados **a nivel de objeto Java**, no solo de fila.

## 5. Agregación: `COUNT`, `GROUP BY`

JPQL también admite funciones de agregación, igual que SQL:

```java
// Número de alumnos matriculados en cada curso
public List<Object[]> contarAlumnosPorCurso() {
    return entityManager
            .createQuery(
                    "SELECT c.nombre, COUNT(i) " +
                    "FROM Inscripcion i " +
                    "JOIN i.curso c " +
                    "GROUP BY c.nombre",
                    Object[].class)
            .getResultList();
}
```

## 6. `TypedQuery` vs `Query`

En todos los ejemplos anteriores hemos usado `createQuery(jpql, Clase.class)`, que devuelve un `TypedQuery<Clase>`: el compilador (y el propio editor) ya sabe qué tipo de objetos vas a recibir en `getResultList()`. Si omites la clase de resultado, obtienes un `Query` genérico y tendrás que hacer *casting* manual — evítalo siempre que puedas saber de antemano el tipo de resultado.

## 7. Una alternativa type-safe: la Criteria API

JPQL se escribe como una cadena de texto: si cometes un error de sintaxis o escribes mal el nombre de un atributo, no lo descubrirás hasta ejecutar la aplicación. La **Criteria API** permite construir la misma consulta con objetos Java, de forma que el compilador detecta esos errores:

```java
public List<Alumno> buscarPorApellidoCriteria(String prefijo) {
    CriteriaBuilder cb = entityManager.getCriteriaBuilder();
    CriteriaQuery<Alumno> consulta = cb.createQuery(Alumno.class);
    Root<Alumno> alumno = consulta.from(Alumno.class);

    consulta.select(alumno)
            .where(cb.like(alumno.get("apellidos"), prefijo + "%"));

    return entityManager.createQuery(consulta).getResultList();
}
```

Es bastante más verbosa que su equivalente en JPQL, así que en esta unidad nos quedamos con JPQL como herramienta principal; ten la Criteria API en el radar para cuando necesites construir consultas dinámicamente (por ejemplo, un formulario de búsqueda con muchos filtros opcionales, donde no sabes de antemano qué condiciones se van a combinar).

## 8. Repaso: relaciones N a M, con y sin atributos de relación

Ya viste en la UP5 las dos formas de modelar una relación muchos a muchos con JPA. Antes de enfrentarte a la Práctica 9 (y recordando la Práctica 8), conviene tener clara la diferencia:

| | Sin atributos de relación | Con atributos de relación |
|---|---|---|
| ¿La tabla intermedia tiene columnas propias, además de las dos FK? | No | Sí |
| ¿Necesita su propia clase `@Entity`? | No | Sí |
| ¿Cómo se anota? | `@ManyToMany` + `@JoinTable` en una de las dos entidades | `@Embeddable` para la clave compuesta + `@EmbeddedId` + `@MapsId` en la entidad intermedia |
| Ejemplo visto | `Profesor` – `Modulo` (UP5, Bloque 3) | `Alumno` – `Curso` vía `Inscripcion` (UP5, Bloque 4) |

### 8.1. Sin atributos de relación

Recordando el ejemplo de la UP5 (Bloque 3): la tabla intermedia solo guarda las dos claves ajenas, así que no necesita ser una entidad — se mapea como una colección en cada lado de la relación, con `@JoinTable` en la clase propietaria y `mappedBy` en la otra:

```java
// Clase propietaria
@ManyToMany
@JoinTable(
    name = "docencia",
    joinColumns = @JoinColumn(name = "idDocProfesor"),
    inverseJoinColumns = @JoinColumn(name = "idDocModulo"))
private Set<Modulo> losModulos = new HashSet<>();

// Clase no propietaria
@ManyToMany(mappedBy = "losModulos")
private Set<Profesor> losProfesores = new HashSet<>();
```

En la Práctica 8 ya usaste este patrón para `character_affiliations` y `character_films`: ninguna de las dos tiene columnas propias más allá de las dos FK, así que se mapean igual.

### 8.2. Con atributos de relación

Cuando la tabla intermedia **sí tiene columnas propias** (como `fecha` y `apto` en `Inscripcion`, o `piso_recogido` y `orden` en `objeto_recogido`), esas columnas no caben en un simple `@JoinTable` — necesitas una clase `@Entity` para la tabla intermedia, con una **clave primaria compuesta**:

```java
@Embeddable
public class ClaveCompuestaInscripcion {
    private Long idCurso;
    private Long idAlumno;
}

@Entity
@Table(name = "inscripcion")
public class Inscripcion {

    @EmbeddedId
    private ClaveCompuestaInscripcion idInscripcion = new ClaveCompuestaInscripcion();

    @ManyToOne
    @MapsId("idCurso")
    @JoinColumn(name = "idCurso")
    private Curso curso;

    @ManyToOne
    @MapsId("idAlumno")
    @JoinColumn(name = "idAlumno")
    private Alumno alumno;

    @Column
    private boolean apto;
}
```

Es exactamente el patrón que necesitas para `objeto_recogido` en la Práctica 9 (con los nombres concretos de esa práctica ya detallados allí).

!!! tip "La pregunta que decide cuál usar"
    Antes de modelar cualquier relación N:M, mira la tabla intermedia del esquema: **¿tiene alguna columna que no sea una de las dos claves ajenas?** Si la respuesta es sí, necesitas la versión con `@Embeddable`/`@EmbeddedId`. Si es no, un simple `@ManyToMany` + `@JoinTable` es más que suficiente — crear una entidad de más solo añade complejidad innecesaria.

## 9. Ejercicios propuestos

1. Añade a `CursoRepositorio` un método `buscarPorNombreParcial(String texto)` usando `LIKE`, que devuelva todos los cursos cuyo nombre contenga el texto recibido (no solo que empiece por él).
2. Añade a `InscripcionRepositorio` un método `buscarPorCursoYNotaMinima(String nombreCurso, double notaMinima)` que combine un filtro por relación (`i.curso.nombre`) con un filtro numérico (`i.calificacion >=`).
3. Escribe una consulta con `JOIN FETCH` que, dado el DNI de un alumno, devuelva ese alumno con todas sus inscripciones ya cargadas, y compruébalo intentando acceder a `alumno.getInscripciones()` **después** de cerrar la transacción: debería funcionar sin `LazyInitializationException`, a diferencia de hacerlo sin el `FETCH`.
4. Escribe una consulta de agregación que calcule la **nota media** de cada curso (pista: la función JPQL es `AVG`, se usa igual que `COUNT`).
5. (Ampliación) Reescribe el ejercicio 1 usando la Criteria API, y compara la legibilidad con la versión JPQL.

---

➡️ **Prácticas de esta unidad:** [Práctica 8](../practicas/practica-up6-1.md) · [Práctica 9](../practicas/practica-up6-2.md)
