DROP DATABASE IF EXISTS BIBLIOTECA_DB;
CREATE DATABASE BIBLIOTECA_DB;
USE BIBLIOTECA_DB;

CREATE TABLE AUTOR (
    id_autor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    nacionalidad VARCHAR(60),
    fecha_nacimiento DATE,
    UNIQUE (nombre)
);

CREATE TABLE EDITORIAL (
    id_editorial INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL,
    pais VARCHAR(80),
    telefono VARCHAR(20),
    UNIQUE (nombre)
);

CREATE TABLE CATEGORIA (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    descripcion VARCHAR(150),
    UNIQUE (nombre)
);

CREATE TABLE USUARIO (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    correo VARCHAR(100) NOT NULL,
    fecha_registro DATE,
    estado VARCHAR(20) DEFAULT 'ACTIVO',
    UNIQUE (correo)
);

CREATE TABLE LIBRO (
    id_libro INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(120) NOT NULL,
    id_autor INT,
    id_editorial INT,
    anio_publicacion INT,
    isbn VARCHAR(20),
    paginas INT,
    idioma VARCHAR(40),
    FOREIGN KEY (id_autor) REFERENCES AUTOR(id_autor),
    FOREIGN KEY (id_editorial) REFERENCES EDITORIAL(id_editorial),
    UNIQUE (isbn)
);

CREATE TABLE LIBRO_CATEGORIA (
    id_libro_categoria INT AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT,
    id_libro INT,
    FOREIGN KEY (id_categoria) REFERENCES CATEGORIA(id_categoria),
    FOREIGN KEY (id_libro) REFERENCES LIBRO(id_libro),
    UNIQUE (id_categoria, id_libro)
);

CREATE TABLE PRESTAMO (
    id_prestamo INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT,
    fecha_prestamo DATE,
    estado VARCHAR(20) DEFAULT 'ACTIVO',
    FOREIGN KEY (id_usuario) REFERENCES USUARIO(id_usuario)
);

CREATE TABLE DETALLE_PRESTAMO (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_prestamo INT,
    id_libro INT,
    fecha_prestamo DATE,
    fecha_devolucion DATE,
    estado VARCHAR(20) DEFAULT 'PENDIENTE',
    FOREIGN KEY (id_prestamo) REFERENCES PRESTAMO(id_prestamo),
    FOREIGN KEY (id_libro) REFERENCES LIBRO(id_libro)
);

CREATE INDEX idx_libro_autor ON LIBRO(id_autor);
CREATE INDEX idx_libro_editorial ON LIBRO(id_editorial);
CREATE INDEX idx_prestamo_usuario ON PRESTAMO(id_usuario);
CREATE INDEX idx_detalle_libro ON DETALLE_PRESTAMO(id_libro);

INSERT INTO AUTOR (nombre, nacionalidad, fecha_nacimiento) VALUES
('Gabriel García Márquez', 'Colombia', '1927-03-06'),
('J.K. Rowling', 'Reino Unido', '1965-07-31'),
('George Orwell', 'Reino Unido', '1903-06-25'),
('Mario Vargas Llosa', 'Perú', '1936-03-28');

INSERT INTO EDITORIAL (nombre, pais, telefono) VALUES
('Penguin Random House', 'USA', '11111111'),
('Bloomsbury', 'Reino Unido', '22222222'),
('Planeta', 'España', '33333333');

INSERT INTO CATEGORIA (nombre, descripcion) VALUES
('Novela', 'Narrativa extensa'),
('Fantasía', 'Elementos mágicos'),
('Distopía', 'Sociedades ficticias'),
('Drama', 'Contenido emocional');

INSERT INTO USUARIO (nombre, correo, fecha_registro) VALUES
('Juan Pérez', 'juan@email.com', '2024-01-10'),
('Ana López', 'ana@email.com', '2024-02-15'),
('Carlos Ruiz', 'carlos@email.com', '2024-03-01');

INSERT INTO LIBRO (titulo, id_autor, id_editorial, anio_publicacion, isbn, paginas, idioma) VALUES
('Cien Años de Soledad', 1, 3, 1967, 'ISBN001', 400, 'Español'),
('Harry Potter y la Piedra Filosofal', 2, 2, 1997, 'ISBN002', 350, 'Inglés'),
('1984', 3, 1, 1949, 'ISBN003', 300, 'Inglés'),
('La Ciudad y los Perros', 4, 3, 1963, 'ISBN004', 320, 'Español');

INSERT INTO LIBRO_CATEGORIA (id_categoria, id_libro) VALUES
(1,1),(4,1),
(2,2),
(3,3),
(1,4),(4,4);

INSERT INTO PRESTAMO (id_usuario, fecha_prestamo) VALUES
(1,'2024-03-01'),
(2,'2024-03-05'),
(1,'2024-03-10');

INSERT INTO DETALLE_PRESTAMO (id_prestamo, id_libro, fecha_prestamo, fecha_devolucion) VALUES
(1,1,'2024-03-01','2024-03-10'),
(1,2,'2024-03-01',NULL),
(2,3,'2024-03-05','2024-03-12'),
(3,4,'2024-03-10',NULL);

INSERT INTO LIBRO (titulo, id_autor, id_editorial, anio_publicacion, isbn, paginas, idioma)
VALUES ('Libro Fantasma', 1, 1, 2020, 'ISBN999', 100, 'Español');

SELECT L.titulo, A.nombre AS autor, E.nombre AS editorial
FROM LIBRO L
JOIN AUTOR A ON L.id_autor = A.id_autor
JOIN EDITORIAL E ON L.id_editorial = E.id_editorial;

SELECT L.titulo, C.nombre AS categoria
FROM LIBRO L
JOIN LIBRO_CATEGORIA LC ON L.id_libro = LC.id_libro
JOIN CATEGORIA C ON LC.id_categoria = C.id_categoria;

SELECT U.nombre, L.titulo, D.estado
FROM USUARIO U
JOIN PRESTAMO P ON U.id_usuario = P.id_usuario
JOIN DETALLE_PRESTAMO D ON P.id_prestamo = D.id_prestamo
JOIN LIBRO L ON D.id_libro = L.id_libro;

SELECT U.nombre, COUNT(D.id_libro) AS total
FROM USUARIO U
JOIN PRESTAMO P ON U.id_usuario = P.id_usuario
JOIN DETALLE_PRESTAMO D ON P.id_prestamo = D.id_prestamo
GROUP BY U.nombre
ORDER BY total DESC;

SELECT L.titulo
FROM LIBRO L
LEFT JOIN DETALLE_PRESTAMO D ON L.id_libro = D.id_libro
WHERE D.id_libro IS NULL;

SELECT U.nombre, L.titulo
FROM USUARIO U
JOIN PRESTAMO P ON U.id_usuario = P.id_usuario
JOIN DETALLE_PRESTAMO D ON P.id_prestamo = D.id_prestamo
JOIN LIBRO L ON D.id_libro = L.id_libro
WHERE D.fecha_devolucion IS NULL;