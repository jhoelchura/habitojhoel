-- ============================================================
-- ESTRUCTURA DE TABLAS (PostgreSQL) - Proyecto Control de Habitos
-- ============================================================

CREATE TABLE habitos (
    id_habito SERIAL PRIMARY KEY,
    nombre_habito VARCHAR(150) NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    duracion VARCHAR(50)
);

CREATE TABLE periodos (
    id_periodo SERIAL PRIMARY KEY,
    id_habito INTEGER NOT NULL REFERENCES habitos(id_habito),
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    tipo_periodo VARCHAR(20) NOT NULL CHECK (tipo_periodo IN ('Semanal','Mensual')),
    titulo VARCHAR(200),
    meta TEXT
);

CREATE TABLE registro_diario (
    id_registro SERIAL PRIMARY KEY,
    id_habito INTEGER NOT NULL REFERENCES habitos(id_habito),
    id_periodo INTEGER NOT NULL REFERENCES periodos(id_periodo),
    fecha DATE NOT NULL,
    cumplido VARCHAR(20) NOT NULL CHECK (cumplido IN ('Cumplido','No cumplido')),
    UNIQUE (id_habito, fecha)
);

CREATE TABLE control_avance (
    id_avance SERIAL PRIMARY KEY,
    id_periodo INTEGER NOT NULL REFERENCES periodos(id_periodo),
    dias_cumplidos INTEGER NOT NULL,
    dias_totales INTEGER NOT NULL,
    aprendizaje TEXT,
    comentario_avance TEXT,
    UNIQUE (id_periodo)
);

CREATE VIEW vista_habito AS
SELECT
    h.nombre_habito,
    h.hora_inicio,
    h.hora_fin,
    h.duracion,
    p.titulo,
    p.tipo_periodo,
    p.fecha_inicio AS periodo_inicio,
    p.fecha_fin AS periodo_fin,
    r.fecha,
    r.cumplido,
    ca.dias_cumplidos,
    ca.dias_totales,
    ca.aprendizaje,
    ca.comentario_avance
FROM registro_diario r
JOIN habitos h ON h.id_habito = r.id_habito
JOIN periodos p ON p.id_periodo = r.id_periodo
LEFT JOIN control_avance ca ON ca.id_periodo = p.id_periodo;


-- ============================================================
-- DATOS DE EJEMPLO (tu habito real de lectura)
-- ============================================================

INSERT INTO habitos (nombre_habito, hora_inicio, hora_fin, duracion)
VALUES ('Leer un libro', '20:00', '20:20', '20 min');

INSERT INTO periodos (id_habito, fecha_inicio, fecha_fin, tipo_periodo, titulo, meta)
SELECT id_habito, '2026-08-17', '2026-08-23', 'Semanal', 'El Arbol que Llora Sangre', '20 min diarios sin fallar'
FROM habitos WHERE nombre_habito = 'Leer un libro'
UNION ALL
SELECT id_habito, '2026-08-24', '2026-08-31', 'Semanal', 'El Arbol que Llora Sangre', '20 min diarios sin fallar'
FROM habitos WHERE nombre_habito = 'Leer un libro';

-- Registro diario: encuentra automaticamente el periodo correcto
-- segun la fecha (no hace falta saber el id_periodo a mano)
INSERT INTO registro_diario (id_habito, id_periodo, fecha, cumplido)
SELECT h.id_habito, p.id_periodo, f.fecha, 'Cumplido'
FROM habitos h
JOIN (VALUES
    ('2026-08-17'),('2026-08-18'),('2026-08-19'),('2026-08-20'),
    ('2026-08-21'),('2026-08-22'),('2026-08-23'),
    ('2026-08-24'),('2026-08-25'),('2026-08-26'),('2026-08-27'),
    ('2026-08-28'),('2026-08-29')
) AS f(fecha) ON TRUE
JOIN periodos p ON p.id_habito = h.id_habito
    AND f.fecha::date BETWEEN p.fecha_inicio AND p.fecha_fin
WHERE h.nombre_habito = 'Leer un libro';

INSERT INTO control_avance (id_periodo, dias_cumplidos, dias_totales, aprendizaje, comentario_avance)
SELECT id_periodo, 7, 7,
       'Aprendi a mantener constancia incluso los fines de semana',
       'Semana perfecta, sin fallar ningun dia'
FROM periodos WHERE fecha_inicio = '2026-08-17';


-- ============================================================
-- 1) REGISTRO DE DATOS (INSERT) - ejemplos para el formulario
-- ============================================================

-- Registrar un habito nuevo
-- (variables del formulario: nombre_habito, hora_inicio, hora_fin, duracion)
INSERT INTO habitos (nombre_habito, hora_inicio, hora_fin, duracion)
VALUES ('Hacer estiramiento', '06:30', '06:45', '15 min');

-- Registrar un periodo/meta para un habito
-- (variables del formulario: nombre_habito, fecha_inicio, fecha_fin, tipo_periodo, titulo, meta)
INSERT INTO periodos (id_habito, fecha_inicio, fecha_fin, tipo_periodo, titulo, meta)
SELECT id_habito, '2026-09-01', '2026-09-07', 'Semanal', 'Rutina matutina', 'Estirar sin fallar 15 min diarios'
FROM habitos WHERE nombre_habito = 'Hacer estiramiento';

-- Registrar el cumplimiento de un dia especifico
-- (variables del formulario: nombre_habito, fecha, cumplido)
-- El id_periodo se encuentra solo, comparando la fecha con los rangos ya guardados
INSERT INTO registro_diario (id_habito, id_periodo, fecha, cumplido)
SELECT h.id_habito, p.id_periodo, '2026-08-30', 'Cumplido'
FROM habitos h
JOIN periodos p ON p.id_habito = h.id_habito
    AND DATE '2026-08-30' BETWEEN p.fecha_inicio AND p.fecha_fin
WHERE h.nombre_habito = 'Leer un libro';

-- Registrar el control de avance al terminar un periodo
-- (variables del formulario: nombre_habito, fecha_inicio_periodo,
--  dias_cumplidos, dias_totales, aprendizaje, comentario_avance)
INSERT INTO control_avance (id_periodo, dias_cumplidos, dias_totales, aprendizaje, comentario_avance)
SELECT p.id_periodo, 6, 8, 'Aprendi que leer de noche me ayuda a dormir mejor', 'Casi perfecto, solo fallo un dia'
FROM periodos p
JOIN habitos h ON h.id_habito = p.id_habito
WHERE h.nombre_habito = 'Leer un libro' AND p.fecha_inicio = '2026-08-24';


-- ============================================================
-- 2) CONSULTAS O FILTROS REQUERIDOS (SELECT)
-- ============================================================

-- Buscar por nombre de habito (variable del formulario: buscar_habito)
SELECT * FROM vista_habito
WHERE nombre_habito ILIKE '%leer%'
ORDER BY fecha;

-- Filtrar por rango de fechas (variables del formulario: buscar_fecha_inicio, buscar_fecha_fin)
SELECT * FROM vista_habito
WHERE fecha BETWEEN '2026-08-17' AND '2026-08-23'
ORDER BY fecha;

-- Ver el resumen de avance de cada periodo (sin ver dia por dia)
SELECT h.nombre_habito, p.titulo, p.fecha_inicio, p.fecha_fin,
       ca.dias_cumplidos, ca.dias_totales, ca.aprendizaje, ca.comentario_avance
FROM periodos p
JOIN habitos h ON h.id_habito = p.id_habito
LEFT JOIN control_avance ca ON ca.id_periodo = p.id_periodo
ORDER BY p.fecha_inicio;