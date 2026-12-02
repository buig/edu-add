-- import-starwars.sql
-- Datos de ejemplo para el esquema `starwars` (stawars_schema.sql).
-- Orden de inserción respetando las claves ajenas: planets -> characters/affiliations/films -> character_affiliations/character_films -> deaths

USE `starwars`;

-- Planetas
INSERT INTO planets (id, name, climate, terrain, population) VALUES
(1, 'Tatooine', 'arid', 'desert', 200000),
(2, 'Alderaan', 'temperate', 'grasslands, mountains', 2000000000),
(3, 'Naboo', 'temperate', 'grassy hills, swamps, forests, mountains', 4500000000),
(4, 'Coruscant', 'temperate', 'cityscape, mountains', 1000000000000),
(5, 'Dagobah', 'murky', 'swamp, jungles', 0),
(6, 'Kamino', 'temperate', 'ocean', 1000000000),
(7, 'Corellia', 'temperate', 'plains, urban, hills, forests', 3000000000),
(8, 'Stewjon', 'temperate', 'grass', 0),
(9, 'Desconocido', NULL, NULL, NULL);

-- Personajes
INSERT INTO characters (id, name, height, mass, hair_color, skin_color, eye_color, birth_year, gender, planet_id) VALUES
(1, 'Luke Skywalker', 172, 77, 'blond', 'fair', 'blue', '19BBY', 'male', 1),
(2, 'Leia Organa', 150, 49, 'brown', 'light', 'brown', '19BBY', 'female', 2),
(3, 'Han Solo', 180, 80, 'brown', 'fair', 'brown', '29BBY', 'male', 7),
(4, 'Anakin Skywalker', 188, 84, 'blond', 'fair', 'blue', '41.9BBY', 'male', 1),
(5, 'Obi-Wan Kenobi', 182, 77, 'auburn', 'fair', 'blue-gray', '57BBY', 'male', 8),
(6, 'Padmé Amidala', 165, 45, 'brown', 'light', 'brown', '46BBY', 'female', 3),
(7, 'Yoda', 66, 17, 'white', 'green', 'brown', '896BBY', 'male', 9),
(8, 'Mace Windu', 188, 84, 'none', 'dark', 'brown', '72BBY', 'male', 4);

-- Afiliaciones
INSERT INTO affiliations (id, affiliation) VALUES
(1, 'Jedi'),
(2, 'Sith'),
(3, 'Alianza Rebelde'),
(4, 'Imperio Galáctico');

-- Películas
INSERT INTO films (id, episode, title) VALUES
(1, 'Episode I', 'La amenaza fantasma'),
(2, 'Episode II', 'El ataque de los clones'),
(3, 'Episode III', 'La venganza de los Sith'),
(4, 'Episode IV', 'Una nueva esperanza'),
(5, 'Episode V', 'El imperio contraataca'),
(6, 'Episode VI', 'El retorno del Jedi');

-- Afiliaciones de cada personaje
INSERT INTO character_affiliations (id_character, id_affiliation) VALUES
(1, 1), (1, 3),   -- Luke: Jedi, Alianza Rebelde
(2, 3),           -- Leia: Alianza Rebelde
(3, 3),           -- Han Solo: Alianza Rebelde
(4, 1),           -- Anakin: Jedi
(5, 1),           -- Obi-Wan: Jedi
(7, 1),           -- Yoda: Jedi
(8, 1);           -- Mace Windu: Jedi

-- Apariciones de cada personaje en cada película
INSERT INTO character_films (id_character, id_film) VALUES
(1, 4), (1, 5), (1, 6),
(2, 4), (2, 5), (2, 6),
(3, 4), (3, 5), (3, 6),
(4, 1), (4, 2), (4, 3),
(5, 1), (5, 2), (5, 3), (5, 4),
(6, 1), (6, 2), (6, 3),
(7, 1), (7, 2), (7, 3), (7, 5), (7, 6),
(8, 1), (8, 2), (8, 3);

-- Muertes
INSERT INTO deaths (id, id_character, id_killer, id_film) VALUES
(1, 6, 4, 3),   -- Padmé muere, asesinada (indirectamente) por Anakin, en el Episodio III
(2, 5, 4, 4),   -- Obi-Wan muere a manos de Anakin (Darth Vader), en el Episodio IV
(3, 8, 4, 3);   -- Mace Windu muere a manos de Anakin, en el Episodio III
