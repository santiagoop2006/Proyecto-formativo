SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

CREATE SCHEMA IF NOT EXISTS `vitalboost` DEFAULT CHARACTER SET utf8mb4 ;
USE `vitalboost` ;

-- 1. Usuarios
CREATE TABLE IF NOT EXISTS `vitalboost`.`Usuarios` (
  `id_usuario` INT(11) NOT NULL AUTO_INCREMENT,
  `nombre_completo` VARCHAR(100) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `fecha_nacimiento` DATE NOT NULL,
  `tipo_sangre` ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
  `alergias_conocidas` TEXT NOT NULL,
  `fecha_registro` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (`id_usuario`),
  UNIQUE INDEX `email` (`email` ASC))
ENGINE = InnoDB;

-- 2. Centros_medicos (CORREGIDO: id_usuario_referencia ahora permite NULL para el SET NULL)
CREATE TABLE IF NOT EXISTS `vitalboost`.`Centros_medicos` (
  `id_centro` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_referencia` INT(11) NULL, 
  `nombre_centro` VARCHAR(150) NOT NULL,
  `direccion` TEXT NOT NULL,
  `telefono_urgencias` VARCHAR(20) NULL DEFAULT NULL,
  `latitud` DECIMAL(10,8) NOT NULL,
  `longitud` DECIMAL(11,8) NOT NULL,
  PRIMARY KEY (`id_centro`),
  INDEX `fk_centros_usuarios_idx` (`id_usuario_referencia` ASC),
  CONSTRAINT `fk_centros_usuarios`
    FOREIGN KEY (`id_usuario_referencia`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE SET NULL)
ENGINE = InnoDB;

-- 3. Citas_medicas
CREATE TABLE IF NOT EXISTS `vitalboost`.`Citas_medicas` (
  `id_cita` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` INT(11) NOT NULL,
  `especialidad` VARCHAR(100) NOT NULL,
  `fecha_cita` DATETIME NOT NULL,
  `lugar_cita` TEXT NOT NULL,
  `estado_cita` ENUM('Pendiente', 'Asistida', 'Cancelada') NOT NULL DEFAULT 'Pendiente',
  PRIMARY KEY (`id_cita`),
  INDEX `fk_citas_usuarios_idx` (`id_usuario` ASC),
  CONSTRAINT `fk_citas_usuarios`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE CASCADE)
ENGINE = InnoDB;

-- 4. Contactos_emergencia
CREATE TABLE IF NOT EXISTS `vitalboost`.`Contactos_emergencia` (
  `id_contacto` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` INT(11) NOT NULL,
  `nombre_contacto` VARCHAR(100) NOT NULL,
  `parentesco` VARCHAR(50) NOT NULL,
  `telefono` VARCHAR(20) NOT NULL,
  PRIMARY KEY (`id_contacto`),
  INDEX `fk_contactos_usuarios_idx` (`id_usuario` ASC),
  CONSTRAINT `fk_contactos_usuarios`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE CASCADE)
ENGINE = InnoDB;

-- 5. Evidencias_medicas
CREATE TABLE IF NOT EXISTS `vitalboost`.`Evidencias_medicas` (
  `id_evidencia` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` INT(11) NOT NULL,
  `url_archivo` VARCHAR(255) NOT NULL,
  `descripcion_archivo` TEXT NOT NULL,
  `tipo_archivo` ENUM('Imagen', 'Video', 'Audio') NOT NULL,
  `fecha_subida` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (`id_evidencia`),
  INDEX `fk_evidencias_usuarios_idx` (`id_usuario` ASC),
  CONSTRAINT `fk_evidencias_usuarios`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE CASCADE)
ENGINE = InnoDB;

-- 6. Protocolos_auxilios
CREATE TABLE IF NOT EXISTS `vitalboost`.`Protocolos_auxilios` (
  `id_protocolo` INT(11) NOT NULL AUTO_INCREMENT,
  `tipo_emergencia` VARCHAR(100) NOT NULL,
  `pasos_a_seguir` TEXT NOT NULL,
  `advertencia_roja` TEXT NOT NULL,
  PRIMARY KEY (`id_protocolo`))
ENGINE = InnoDB;

-- 7. Historial_chatbot (CORREGIDO: id_protocolo ahora permite NULL)
CREATE TABLE IF NOT EXISTS `vitalboost`.`Historial_chatbot` (
  `id_consulta` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` INT(11) NOT NULL,
  `id_protocolo` INT(11) NULL,
  `consulta_usuario` TEXT NOT NULL,
  `respuesta_bot` TEXT NOT NULL,
  `nivel_urgencia` ENUM('Bajo', 'Medio', 'Alto', 'Critico') NOT NULL,
  `fecha_consulta` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (`id_consulta`),
  INDEX `fk_chatbot_usuarios_idx` (`id_usuario` ASC),
  INDEX `fk_chatbot_protocolo_idx` (`id_protocolo` ASC),
  CONSTRAINT `fk_chatbot_protocolo`
    FOREIGN KEY (`id_protocolo`)
    REFERENCES `vitalboost`.`Protocolos_auxilios` (`id_protocolo`)
    ON DELETE SET NULL,
  CONSTRAINT `fk_chatbot_usuarios`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE CASCADE)
ENGINE = InnoDB;

-- 8. Lineas_emergencia (CORREGIDO: id_usuario_consulta ahora permite NULL)
CREATE TABLE IF NOT EXISTS `vitalboost`.`Lineas_emergencia` (
  `id_linea` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario_consulta` INT(11) NULL,
  `nombre_servicio` VARCHAR(100) NOT NULL,
  `numero_contacto` VARCHAR(20) NOT NULL,
  `tipo_servicio` ENUM('Médico', 'Psicológico', 'General') NOT NULL,
  PRIMARY KEY (`id_linea`),
  INDEX `fk_lineas_usuarios_idx` (`id_usuario_consulta` ASC),
  CONSTRAINT `fk_lineas_usuarios`
    FOREIGN KEY (`id_usuario_consulta`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE SET NULL)
ENGINE = InnoDB;

-- 9. Medicamentos
CREATE TABLE IF NOT EXISTS `vitalboost`.`Medicamentos` (
  `id_medicamento` INT(11) NOT NULL AUTO_INCREMENT,
  `nombre_comun` VARCHAR(100) NOT NULL,
  `uso_para` TEXT NOT NULL,
  `indicaciones` TEXT NOT NULL,
  `contraindicaciones` TEXT NOT NULL,
  `advertencia_critica` TEXT NOT NULL,
  PRIMARY KEY (`id_medicamento`))
ENGINE = InnoDB;

-- 10. Registro_toma_medicamentos (CORREGIDO: id_medicamento ahora permite NULL)
CREATE TABLE IF NOT EXISTS `vitalboost`.`Registro_toma_medicamentos` (
  `id_registro` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` INT(11) NOT NULL,
  `id_medicamento` INT(11) NULL,
  `nombre_sustancia_manual` VARCHAR(100) NOT NULL,
  `dosis_tomada` VARCHAR(50) NOT NULL,
  `hora_toma` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (`id_registro`),
  INDEX `fk_registro_usuarios_idx` (`id_usuario` ASC),
  INDEX `fk_registro_medicamento_idx` (`id_medicamento` ASC),
  CONSTRAINT `fk_registro_medicamento`
    FOREIGN KEY (`id_medicamento`)
    REFERENCES `vitalboost`.`Medicamentos` (`id_medicamento`)
    ON DELETE SET NULL,
  CONSTRAINT `fk_registro_usuarios`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE CASCADE)
ENGINE = InnoDB;

-- 11. Signos_vitales
CREATE TABLE IF NOT EXISTS `vitalboost`.`Signos_vitales` (
  `id_signo` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` INT(11) NOT NULL,
  `frecuencia_cardiaca` INT(11) NOT NULL,
  `presion_arterial` VARCHAR(20) NOT NULL,
  `saturacion_oxigeno` INT(11) NOT NULL,
  `temperatura` DECIMAL(4,2) NOT NULL,
  `fecha_registro` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (`id_signo`),
  INDEX `fk_signos_usuarios_idx` (`id_usuario` ASC),
  CONSTRAINT `fk_signos_usuarios`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE CASCADE)
ENGINE = InnoDB;

-- 12. Triaje_inicial
CREATE TABLE IF NOT EXISTS `vitalboost`.`Triaje_inicial` (
  `id_triaje` INT(11) NOT NULL AUTO_INCREMENT,
  `id_usuario` INT(11) NOT NULL,
  `nivel_dolor_escala` INT(11) NOT NULL,
  `sintoma_principal` VARCHAR(255) NOT NULL,
  `estado_consciencia` TINYINT(1) NOT NULL DEFAULT 1,
  `fecha_triaje` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP(),
  PRIMARY KEY (`id_triaje`),
  INDEX `fk_triaje_usuarios_idx` (`id_usuario` ASC),
  CONSTRAINT `fk_triaje_usuarios`
    FOREIGN KEY (`id_usuario`)
    REFERENCES `vitalboost`.`Usuarios` (`id_usuario`)
    ON DELETE CASCADE)
ENGINE = InnoDB;

SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;