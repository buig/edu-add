# Bloque 1. EntityManager, repositorio y operaciones CRUD

En la UP4 ya conocimos el `EntityManager` y las operaciones básicas (`persist`, `merge`, `remove`) a través de clases de prueba (`TestAlumno` y similares) dentro de un `CommandLineRunner`. En esta unidad formalizamos ese acceso en una clase **repositorio** reutilizable, y añadimos lo que nos faltaba: **buscar** datos ya existentes (`find`, `findAll`, filtros), que es donde más nos vamos a detener a partir del Bloque 2.

Seguiremos trabajando con el modelo de la UP5: `Alumno`, `Curso` e `Inscripcion` (la tabla intermedia de la relación N a M con atributos).

## 1. Repaso: ciclo de vida de una entidad

Antes de añadir nada nuevo, recordamos los cuatro estados por los que pasa una entidad y qué operación del `EntityManager` provoca cada transición:

| Estado | Significado | Operación que lo provoca |
| --- | --- | --- |
| **Transient** | Objeto Java recién creado con `new`, sin relación con la BD. | — |
| **Managed** | El `EntityManager` lo controla: cualquier cambio se sincroniza con la BD al hacer `flush`/`commit`. | `persist()`, `find()`, `merge()` (devuelve la copia managed) |
| **Detached** | Estuvo managed, pero el `EntityManager` que lo gestionaba se cerró (o se hizo `detach()`). Ya no se sincroniza nada. | cierre del `EntityManager`, `detach()` |
| **Removed** | Marcado para borrarse en el próximo `flush`/`commit`. | `remove()` (solo sobre una entidad managed) |

!!! note "Esto ya lo vimos"
    Si no tienes claro alguno de estos cuatro estados, repasa la Práctica 6 antes de seguir: todo lo que viene a continuación da por hecho que los dominas.

## 2. El EntityManager como punto de entrada

Hasta ahora hemos creado el `EntityManager` "a mano" (o lo hemos recibido ya resuelto por Spring). Formalicemos cómo se obtiene en una aplicación Spring Boot:

```java
@PersistenceContext
private EntityManager entityManager;
```

La anotación `@PersistenceContext` le pide a Spring que **inyecte** un `EntityManager` ya configurado y ligado a la transacción en curso. No necesitamos abrirlo ni cerrarlo nosotros: Spring se encarga de su ciclo de vida siempre que el método que lo usa esté anotado con `@Transactional`.

```java
@Repository
@Transactional
public class AlumnoRepositorio {

    @PersistenceContext
    private EntityManager entityManager;

    // ... aquí irán los métodos
}
```

!!! tip "`@Repository`"
    La anotación `@Repository` marca la clase como un componente de acceso a datos. Spring la detecta automáticamente (igual que detecta un `@Controller` o un `@Service`) y, además, traduce las excepciones propias de la base de datos a excepciones de Spring, más fáciles de tratar en capas superiores.

## 3. El patrón Repositorio

Un **repositorio** es una clase cuya única responsabilidad es la persistencia de un tipo de entidad concreto: el resto de la aplicación le pide datos o le pide guardar cambios, sin saber nada de JPA, `EntityManager` ni SQL.

```java
@Repository
@Transactional
public class AlumnoRepositorio {

    @PersistenceContext
    private EntityManager entityManager;

    public Alumno guardar(Alumno alumno) {
        if (alumno.getIdAlumno() == null) {
            entityManager.persist(alumno);
            return alumno;
        } else {
            return entityManager.merge(alumno);
        }
    }

    public void eliminar(Integer idAlumno) {
        Alumno alumno = entityManager.find(Alumno.class, idAlumno);
        if (alumno != null) {
            entityManager.remove(alumno);
        }
    }
}
```

!!! warning "`persist()` vs `merge()`: cómo decidir"
    `persist()` solo puede usarse con una entidad **transient** (todavía sin fila en la BD): si la llamas sobre una entidad que ya tiene fila, falla. `merge()` sirve tanto para crear como para actualizar, porque internamente comprueba si la entidad ya existe y hace un `SELECT` antes del `INSERT`/`UPDATE`. Por eso el método `guardar()` de arriba decide según si el identificador es `null` o no: así evitamos ese `SELECT` de más cuando sabemos con certeza que estamos creando.

!!! warning "`remove()` solo sobre entidades managed"
    No puedes llamar a `remove()` directamente sobre un objeto que acabas de crear con `new`, ni sobre uno detached: `remove()` solo funciona sobre una entidad que el `EntityManager` está controlando en ese momento. Por eso en el método `eliminar()` primero hacemos `find()` (lo que la convierte en managed) y solo después llamamos a `remove()`.

## 4. Búsqueda por clave primaria: `find()`

El método más simple para recuperar una entidad ya existente es `find()`, que busca directamente por clave primaria:

```java
public Alumno buscarPorId(Integer idAlumno) {
    return entityManager.find(Alumno.class, idAlumno);
}
```

- Recibe la clase de la entidad y el valor de su clave primaria.
- Si no existe ninguna fila con ese identificador, devuelve `null` (a diferencia de otros métodos que veremos en el Bloque 2 y que lanzan excepción).
- La entidad que devuelve queda **managed**: cualquier cambio posterior sobre ella, dentro de la misma transacción, se sincroniza automáticamente con la BD sin necesidad de llamar a `merge()`.

## 5. Obtener todos los registros: `findAll()`

Para recuperar **todas** las filas de una tabla ya necesitamos una consulta, porque no hay un método directo equivalente a `find()` para "todo". Aquí es donde entra **JPQL** (*Java Persistence Query Language*), el lenguaje de consultas propio de JPA, que veremos con detalle en el Bloque 2. Por ahora, basta con esta forma mínima:

```java
public List<Alumno> buscarTodos() {
    return entityManager
            .createQuery("SELECT a FROM Alumno a", Alumno.class)
            .getResultList();
}
```

Fíjate en una diferencia clave con el SQL que ya conoces: `FROM Alumno a` no referencia una tabla, sino la **entidad** `Alumno` (la clase Java, con esa capitalización exacta), y `a` es un alias sobre el que luego podríamos aplicar filtros. Esto es justo lo que vamos a explotar en el siguiente bloque.

## 6. Ejercicios propuestos

1. Crea `CursoRepositorio` e `InscripcionRepositorio` siguiendo el mismo patrón que `AlumnoRepositorio`: método `guardar()` (que decida entre `persist`/`merge`), método `eliminar()` y método `buscarPorId()`.
2. Añade a `AlumnoRepositorio` un método `existe(Integer idAlumno)` que devuelva un `boolean`, reutilizando `find()` internamente (sin escribir ninguna consulta JPQL todavía).
3. Añade `buscarTodos()` a los tres repositorios, siguiendo el ejemplo de la sección 5.
4. Desde un `CommandLineRunner`, comprueba que al llamar dos veces seguidas a `guardar()` sobre el mismo objeto `Alumno` (primero sin id, después con el id ya asignado), Hibernate genera un `INSERT` la primera vez y un `UPDATE` la segunda. Captura la consola y compruébalo.
