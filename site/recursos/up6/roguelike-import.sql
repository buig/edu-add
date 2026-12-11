-- import-roguelike.sql
-- Datos de ejemplo para el esquema `roguelike` (roguelike-schema.sql).
-- Orden de inserción respetando las FK: juego -> personaje -> objeto -> partida -> objeto_recogido

USE `roguelike`;

INSERT INTO juego (id, titulo, anio_lanzamiento, estudio, descripcion) VALUES
(1, 'Génesis del Sótano', 2011, 'Pixel Cripta Games', 'El roguelike que popularizó el género: mazmorras generadas aleatoriamente bajo la casa del protagonista.'),
(2, 'Ecos del Abismo', 2019, 'Rünenwerk Interactive', 'Exploración de ruinas subterráneas con un sistema de sinergias entre objetos recogidos.'),
(3, 'Ruinas de Kharn', 2022, 'Piedra Lunar Studios', 'Roguelike de temática arqueológica, con permadeath y progresión entre partidas.');

INSERT INTO personaje (id, juego_id, nombre, vida_inicial, velocidad, descripcion) VALUES
(1, 1, 'Isaac', 6, 1.0, 'El personaje inicial. Estadísticas equilibradas, sin bonificaciones ni penalizaciones.'),
(2, 1, 'Magdalena', 8, 1.0, 'Empieza con dos contenedores de vida extra, a cambio de un objeto activo inicial más débil.'),
(3, 1, 'Caín', 4, 1.1, 'Menos vida pero más velocidad, y empieza con una llave y una moneda de más.'),
(4, 1, 'Judas', 2, 1.0, 'Muy poca vida inicial, pero empieza con un objeto activo muy potente.'),
(5, 2, 'Kael', 6, 1.0, 'Explorador veterano, estadísticas equilibradas entre las distintas runs.'),
(6, 2, 'Sable', 4, 1.3, 'Ágil pero frágil; compensa la poca vida con mayor velocidad de movimiento.'),
(7, 2, 'Orin', 10, 0.8, 'Mucha vida inicial a cambio de ser el más lento del grupo.'),
(8, 3, 'Mira', 5, 1.1, 'Empieza cada partida con una llave y una moneda extra.'),
(9, 3, 'Dask', 3, 1.2, 'Vida inicial muy baja, pensado para jugadores experimentados.'),
(10, 3, 'Belén', 7, 1.0, 'Personaje equilibrado, recomendado para empezar a jugar.');

INSERT INTO objeto (id, nombre, tipo, rareza, calidad, descripcion) VALUES
(1, 'Corazón de Acero', 'PASIVO', 'RARA', 3, 'Añade un contenedor de vida blindado que absorbe el primer golpe de cada sala.'),
(2, 'Ojo de Cuervo', 'ACTIVO', 'UNICA', 4, 'Lanza una bandada de cuervos en línea recta que atraviesa a los enemigos.'),
(3, 'Vela Negra', 'PASIVO', 'COMUN', 1, 'Reduce ligeramente el daño de las trampas a cambio de una lágrima adicional.'),
(4, 'Llave Oxidada', 'TRINQUETE', 'COMUN', 2, 'Cada 4 salas despejadas, otorga una llave extra.'),
(5, 'Frasco Hirviente', 'ACTIVO', 'RARA', 3, 'Lanza una poción que inflige daño en área y quema a los enemigos cercanos.'),
(6, 'Medalla del Pacto', 'PASIVO', 'UNICA', 4, 'Duplica el daño infligido a cambio de perder un corazón de contenedor.');

INSERT INTO partida (id, personaje_id, semilla, fecha, piso_alcanzado, finalizada, duracion_segundos) VALUES
(1, 1, 'XF3K9QZP', '2026-11-02 18:10:00', 7, TRUE, 1850),
(2, 2, 'AB12CD34', '2026-11-03 19:05:00', 4, FALSE, 620),
(3, 3, 'LUCKYC01', '2026-11-04 20:30:00', 10, TRUE, 2600),
(4, 4, 'DEVL1234', '2026-11-05 21:00:00', 3, FALSE, 400),
(5, 1, 'XF3K9Q99', '2026-11-06 17:45:00', 9, TRUE, 2100),
(6, 2, 'MAGPINK1', '2026-11-07 22:15:00', 6, FALSE, 950),
(7, 5, 'KAEL0007', '2026-11-08 18:40:00', 5, FALSE, 500),
(8, 6, 'SABL0008', '2026-11-09 20:20:00', 8, TRUE, 1700),
(9, 8, 'MIRA0009', '2026-11-10 19:10:00', 2, FALSE, 250),
(10, 9, 'DASK0010', '2026-11-11 21:50:00', 6, TRUE, 1400);

INSERT INTO objeto_recogido (partida_id, objeto_id, piso_recogido, orden) VALUES
(1, 1, 1, 1),
(1, 3, 2, 2),
(1, 5, 4, 3),
(1, 6, 6, 4),
(2, 3, 1, 1),
(2, 4, 3, 2),
(3, 4, 1, 1),
(3, 1, 3, 2),
(3, 2, 5, 3),
(3, 6, 8, 4),
(3, 5, 9, 5),
(4, 3, 1, 1),
(5, 1, 1, 1),
(5, 2, 4, 2),
(5, 6, 7, 3),
(6, 3, 1, 1),
(6, 5, 4, 2),
(6, 1, 5, 3),
(7, 4, 1, 1),
(8, 1, 1, 1),
(8, 5, 3, 2),
(8, 6, 6, 3),
(9, 3, 1, 1),
(10, 2, 2, 1),
(10, 6, 5, 2);
