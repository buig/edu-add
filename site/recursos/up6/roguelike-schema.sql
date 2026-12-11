CREATE DATABASE IF NOT EXISTS `roguelike` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */;
USE `roguelike`;

-- ---------------------------------------------------------------------------------
-- juego (1) ---1:N--> personaje (1) ---1:N--> partida (1) ---N:M (con atributos)--> objeto
--                                                            a través de objeto_recogido
-- ---------------------------------------------------------------------------------

DROP TABLE IF EXISTS `objeto_recogido`;
DROP TABLE IF EXISTS `partida`;
DROP TABLE IF EXISTS `objeto`;
DROP TABLE IF EXISTS `personaje`;
DROP TABLE IF EXISTS `juego`;

CREATE TABLE `juego` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `titulo` VARCHAR(100) NOT NULL,
  `anio_lanzamiento` INT NOT NULL,
  `estudio` VARCHAR(100) NOT NULL,
  `descripcion` TEXT,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_juego_titulo` (`titulo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `personaje` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `juego_id` INT NOT NULL,
  `nombre` VARCHAR(50) NOT NULL,
  `vida_inicial` INT NOT NULL,
  `velocidad` DECIMAL(3,1) NOT NULL,
  `descripcion` TEXT,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_personaje_nombre` (`nombre`),
  KEY `juego_id` (`juego_id`),
  CONSTRAINT `fk_personaje_juego` FOREIGN KEY (`juego_id`) REFERENCES `juego` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `objeto` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `nombre` VARCHAR(80) NOT NULL,
  `tipo` ENUM('PASIVO','ACTIVO','TRINQUETE') NOT NULL,
  `rareza` ENUM('COMUN','RARA','UNICA','ESPECIAL') NOT NULL,
  `calidad` TINYINT NOT NULL,
  `descripcion` TEXT,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_objeto_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `partida` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `personaje_id` INT NOT NULL,
  `semilla` VARCHAR(20) NOT NULL,
  `fecha` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `piso_alcanzado` INT NOT NULL DEFAULT 1,
  `finalizada` BOOLEAN NOT NULL DEFAULT FALSE,
  `duracion_segundos` INT DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_partida_semilla` (`semilla`),
  KEY `personaje_id` (`personaje_id`),
  CONSTRAINT `fk_partida_personaje` FOREIGN KEY (`personaje_id`) REFERENCES `personaje` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Tabla intermedia de la relación N:M (con atributos propios: piso_recogido, orden)
CREATE TABLE `objeto_recogido` (
  `partida_id` INT NOT NULL,
  `objeto_id` INT NOT NULL,
  `piso_recogido` INT NOT NULL,
  `orden` INT NOT NULL,
  PRIMARY KEY (`partida_id`, `objeto_id`),
  KEY `objeto_id` (`objeto_id`),
  CONSTRAINT `fk_recogido_partida` FOREIGN KEY (`partida_id`) REFERENCES `partida` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_recogido_objeto` FOREIGN KEY (`objeto_id`) REFERENCES `objeto` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
