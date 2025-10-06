-- ========================================
-- SCRIPT COMPLETO: MiniMarket Doña Marta
-- ESTRUCTURA DEL SCRIPT:
-- 1. Limpieza inicial de objetos existentes
-- 2. CASO 1: Creación de tablas con DDL (CREATE TABLE)
-- 3. CASO 1: Definición de claves primarias y foráneas (ALTER TABLE)
-- 4. CASO 2: Modificaciones para reglas de negocio (ALTER TABLE con CHECK/UNIQUE)
-- 5. CASO 3: Creación de secuencias y poblamiento (CREATE SEQUENCE + INSERT)
-- 6. CASO 4: Consultas de recuperación de datos (SELECT con WHERE/ORDER BY)
-- 7. Verificaciones adicionales
-- ========================================
-- CASO 1: CREACIÓN DE TABLAS (DDL)
-- ========================================
-- Orden jerárquico: independientes → dependientes → intersección

-- NIVEL 1: Tablas independientes

CREATE TABLE region (
    id_region NUMBER(4) NOT NULL,
    nom_region VARCHAR2(255) NOT NULL
);

CREATE TABLE categoria (
    id_categoria NUMBER(3) NOT NULL,
    nombre_categoria VARCHAR2(255) NOT NULL
);

CREATE TABLE marca (
    id_marca NUMBER(3) NOT NULL,
    nombre_marca VARCHAR2(25) NOT NULL
);

CREATE TABLE medio_pago (
    id_mpago NUMBER(3) NOT NULL,
    nombre_mpago VARCHAR2(50) NOT NULL
);

-- AFP: IDENTITY inicia 210, incrementa 6
CREATE TABLE afp (
    id_afp NUMBER(5) GENERATED ALWAYS AS IDENTITY (START WITH 210 INCREMENT BY 6),
    nom_afp VARCHAR2(255) NOT NULL
);

-- SALUD: usará secuencia (creada después)
CREATE TABLE salud (
    id_salud NUMBER(4) NOT NULL,
    nom_salud VARCHAR2(40) NOT NULL
);

-- NIVEL 2: Tablas con 1 FK

CREATE TABLE comuna (
    id_comuna NUMBER(4) NOT NULL,
    nom_comuna VARCHAR2(100) NOT NULL,
    cod_region NUMBER(4) NOT NULL
);

CREATE TABLE proveedor (
    id_proveedor NUMBER(5) NOT NULL,
    nombre_proveedor VARCHAR2(150) NOT NULL,
    rut_proveedor VARCHAR2(10) NOT NULL,
    telefono VARCHAR2(10),
    email VARCHAR2(200),
    direccion VARCHAR2(200),
    cod_comuna NUMBER(4) NOT NULL
);

-- EMPLEADO: usará secuencia (creada después)
CREATE TABLE empleado (
    id_empleado NUMBER(4) NOT NULL,
    rut_empleado VARCHAR2(10) NOT NULL,
    nombre_empleado VARCHAR2(25) NOT NULL,
    apellido_paterno VARCHAR2(25) NOT NULL,
    apellido_materno VARCHAR2(25) NOT NULL,
    fecha_contratacion DATE NOT NULL,
    sueldo_base NUMBER(10) NOT NULL,
    bono_jefatura NUMBER(10),
    activo CHAR(1) DEFAULT 'S' NOT NULL,
    tipo_empleado VARCHAR2(25),
    cod_empleado NUMBER(4),  -- FK autorreferencia (jefe)
    cod_salud NUMBER(4) NOT NULL,
    cod_afp NUMBER(5) NOT NULL
);

-- NIVEL 3: Especializaciones y productos

-- Especialización de empleado
CREATE TABLE vendedor (
    id_empleado NUMBER(4) NOT NULL,
    comision_venta NUMBER(5,2) NOT NULL
);

CREATE TABLE administrativo (
    id_empleado NUMBER(4) NOT NULL
);

CREATE TABLE producto (
    id_producto NUMBER(4) NOT NULL,
    nombre_producto VARCHAR2(100) NOT NULL,
    precio_unitario NUMBER NOT NULL,
    origen_nacional CHAR(1) NOT NULL,
    stock_minimo NUMBER(3) NOT NULL,
    activo CHAR(1) DEFAULT 'S' NOT NULL,
    cod_marca NUMBER(3) NOT NULL,
    cod_categoria NUMBER(3) NOT NULL,
    cod_proveedor NUMBER(5) NOT NULL
);

-- VENTA: IDENTITY inicia 5050, incrementa 3
CREATE TABLE venta (
    id_venta NUMBER(4) GENERATED ALWAYS AS IDENTITY (START WITH 5050 INCREMENT BY 3),
    fecha_venta DATE NOT NULL,
    total_venta NUMBER(10) NOT NULL,
    cod_mpago NUMBER(3) NOT NULL,
    cod_empleado NUMBER(4) NOT NULL
);

-- NIVEL 4: Tabla intersección

CREATE TABLE detalle_venta (
    cod_venta NUMBER(4) NOT NULL,
    cod_producto NUMBER(4) NOT NULL,
    cantidad NUMBER(3) NOT NULL
);

-- ========================================
-- AGREGAR CLAVES PRIMARIAS
-- ========================================

ALTER TABLE region ADD CONSTRAINT region_pk PRIMARY KEY (id_region);
ALTER TABLE categoria ADD CONSTRAINT categoria_pk PRIMARY KEY (id_categoria);
ALTER TABLE marca ADD CONSTRAINT marca_pk PRIMARY KEY (id_marca);
ALTER TABLE medio_pago ADD CONSTRAINT medio_pago_pk PRIMARY KEY (id_mpago);
ALTER TABLE afp ADD CONSTRAINT afp_pk PRIMARY KEY (id_afp);
ALTER TABLE salud ADD CONSTRAINT salud_pk PRIMARY KEY (id_salud);
ALTER TABLE comuna ADD CONSTRAINT comuna_pk PRIMARY KEY (id_comuna);
ALTER TABLE proveedor ADD CONSTRAINT proveedor_pk PRIMARY KEY (id_proveedor);
ALTER TABLE empleado ADD CONSTRAINT empleado_pk PRIMARY KEY (id_empleado);
ALTER TABLE producto ADD CONSTRAINT producto_pk PRIMARY KEY (id_producto);
ALTER TABLE vendedor ADD CONSTRAINT vendedor_pk PRIMARY KEY (id_empleado);
ALTER TABLE administrativo ADD CONSTRAINT administrativo_pk PRIMARY KEY (id_empleado);
ALTER TABLE venta ADD CONSTRAINT venta_pk PRIMARY KEY (id_venta);
ALTER TABLE detalle_venta ADD CONSTRAINT detalle_venta_pk PRIMARY KEY (cod_venta, cod_producto);

-- ========================================
-- AGREGAR CLAVES FORÁNEAS
-- ========================================

-- FK COMUNA
ALTER TABLE comuna ADD CONSTRAINT comuna_region_fk 
    FOREIGN KEY (id_region) REFERENCES region(id_region);

-- FK PROVEEDOR
ALTER TABLE proveedor ADD CONSTRAINT proveedor_comuna_fk 
    FOREIGN KEY (id_comuna, id_region) REFERENCES comuna(id_comuna, id_region);

-- FK EMPLEADO
ALTER TABLE empleado ADD CONSTRAINT empleado_afp_fk 
    FOREIGN KEY (id_afp) REFERENCES afp(id_afp);
    
ALTER TABLE empleado ADD CONSTRAINT empleado_salud_fk 
    FOREIGN KEY (id_salud) REFERENCES salud(id_salud);
    
ALTER TABLE empleado ADD CONSTRAINT empleado_comuna_fk 
    FOREIGN KEY (id_comuna, id_region) REFERENCES comuna(id_comuna, id_region);
    
ALTER TABLE empleado ADD CONSTRAINT empleado_jefe_fk 
    FOREIGN KEY (id_jefe) REFERENCES empleado(id_empleado);

-- FK PRODUCTO
ALTER TABLE producto ADD CONSTRAINT producto_categoria_fk 
    FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria);
    
ALTER TABLE producto ADD CONSTRAINT producto_marca_fk 
    FOREIGN KEY (id_marca) REFERENCES marca(id_marca);
    
ALTER TABLE producto ADD CONSTRAINT producto_origen_fk 
    FOREIGN KEY (id_origen) REFERENCES origen(id_origen);
    
ALTER TABLE producto ADD CONSTRAINT producto_formato_fk 
    FOREIGN KEY (id_formato) REFERENCES formato(id_formato);
    
ALTER TABLE producto ADD CONSTRAINT producto_proveedor_fk 
    FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor);

-- FK VENDEDOR
ALTER TABLE vendedor ADD CONSTRAINT vendedor_empleado_fk 
    FOREIGN KEY (id_empleado) REFERENCES empleado(id_empleado);

-- FK VENTA
ALTER TABLE venta ADD CONSTRAINT venta_vendedor_fk 
    FOREIGN KEY (id_empleado_vendedor) REFERENCES vendedor(id_empleado);
    
ALTER TABLE venta ADD CONSTRAINT venta_medio_pago_fk 
    FOREIGN KEY (id_medio_pago) REFERENCES medio_pago(id_medio_pago);

-- FK DETALLE_VENTA
ALTER TABLE detalle_venta ADD CONSTRAINT detalle_venta_venta_fk 
    FOREIGN KEY (id_venta) REFERENCES venta(id_venta);
    
ALTER TABLE detalle_venta ADD CONSTRAINT detalle_venta_producto_fk 
    FOREIGN KEY (id_producto) REFERENCES producto(id_producto);

-- ========================================
-- CASO 2: REGLAS DE NEGOCIO (ALTER TABLE)
-- ========================================

-- Sueldo mínimo >= $400,000
ALTER TABLE empleado ADD CONSTRAINT empleado_sueldo_min_ck 
    CHECK (sueldo_base >= 400000);

-- Comisión entre 0% y 25%
ALTER TABLE vendedor ADD CONSTRAINT vendedor_comision_ck 
    CHECK (comision_venta BETWEEN 0 AND 0.25);

-- Stock mínimo >= 3 unidades
ALTER TABLE producto ADD CONSTRAINT producto_stock_min_ck 
    CHECK (stock_minimo >= 3);

-- Email único por proveedor
ALTER TABLE proveedor ADD CONSTRAINT proveedor_email_un 
    UNIQUE (email);

-- Nombre de marca único
ALTER TABLE marca ADD CONSTRAINT marca_nombre_un 
    UNIQUE (nombre_marca);

-- Cantidad de venta >= 1
ALTER TABLE detalle_venta ADD CONSTRAINT detalle_venta_cantidad_ck 
    CHECK (cantidad >= 1);

-- ========================================
-- CASO 3: SECUENCIAS Y POBLAMIENTO
-- ========================================

-- Secuencia SALUD: inicia 2050, incrementa 10
CREATE SEQUENCE seq_salud
    START WITH 2050
    INCREMENT BY 10
    NOCYCLE;

-- Secuencia EMPLEADO: inicia 750, incrementa 3
CREATE SEQUENCE seq_empleado
    START WITH 750
    INCREMENT BY 3
    NOCYCLE;

-- ========================================
-- POBLAMIENTO: orden según integridad referencial
-- ========================================

-- Tablas independientes
INSERT INTO region VALUES (1, 'Tarapacá');
INSERT INTO region VALUES (2, 'Antofagasta');
INSERT INTO region VALUES (3, 'Atacama');
INSERT INTO region VALUES (4, 'Coquimbo');
INSERT INTO region VALUES (5, 'Valparaíso');
INSERT INTO region VALUES (6, 'Metropolitana');
INSERT INTO region VALUES (7, 'O''Higgins');
INSERT INTO region VALUES (8, 'Maule');

INSERT INTO comuna VALUES (101, 'Arica', 1);
INSERT INTO comuna VALUES (201, 'Antofagasta', 2);
INSERT INTO comuna VALUES (501, 'Valparaíso', 5);
INSERT INTO comuna VALUES (502, 'Viña del Mar', 5);
INSERT INTO comuna VALUES (601, 'Santiago', 6);
INSERT INTO comuna VALUES (602, 'Las Condes', 6);
INSERT INTO comuna VALUES (603, 'Providencia', 6);

INSERT INTO categoria VALUES (1, 'Abarrotes');
INSERT INTO categoria VALUES (2, 'Lácteos');
INSERT INTO categoria VALUES (3, 'Bebidas');
INSERT INTO categoria VALUES (4, 'Aseo');
INSERT INTO categoria VALUES (5, 'Snacks');

INSERT INTO marca VALUES (1, 'Nestlé');
INSERT INTO marca VALUES (2, 'Soprole');
INSERT INTO marca VALUES (3, 'Coca-Cola');
INSERT INTO marca VALUES (4, 'Colún');
INSERT INTO marca VALUES (5, 'Carozzi');

INSERT INTO medio_pago VALUES (1, 'Efectivo');
INSERT INTO medio_pago VALUES (2, 'Débito');
INSERT INTO medio_pago VALUES (3, 'Crédito');
INSERT INTO medio_pago VALUES (4, 'Transferencia');

-- AFP: usa IDENTITY automático
INSERT INTO afp (nom_afp) VALUES ('AFP Capital');
INSERT INTO afp (nom_afp) VALUES ('AFP Cuprum');
INSERT INTO afp (nom_afp) VALUES ('AFP Habitat');
INSERT INTO afp (nom_afp) VALUES ('AFP Modelo');
INSERT INTO afp (nom_afp) VALUES ('AFP PlanVital');
INSERT INTO afp (nom_afp) VALUES ('AFP Provida');
INSERT INTO afp (nom_afp) VALUES ('AFP Uno');

-- SALUD: usa secuencia seq_salud
INSERT INTO salud VALUES (seq_salud.NEXTVAL, 'Fonasa A');
INSERT INTO salud VALUES (seq_salud.NEXTVAL, 'Fonasa B');
INSERT INTO salud VALUES (seq_salud.NEXTVAL, 'Fonasa C');
INSERT INTO salud VALUES (seq_salud.NEXTVAL, 'Fonasa D');
INSERT INTO salud VALUES (seq_salud.NEXTVAL, 'Isapre Banmédica');
INSERT INTO salud VALUES (seq_salud.NEXTVAL, 'Isapre Colmena');
INSERT INTO salud VALUES (seq_salud.NEXTVAL, 'Isapre Consalud');

INSERT INTO proveedor VALUES (1, 'Distribuidora Central Ltda.', '76543210-5', '223456789', 
    'ventas@central.cl', 'Av. Libertador 1234', 601);
INSERT INTO proveedor VALUES (2, 'Comercial del Sur SpA', '76234567-8', '322345678', 
    'contacto@delsur.cl', 'Los Aromos 567', 501);
INSERT INTO proveedor VALUES (3, 'Alimentos Frescos SA', '76567890-1', '223567890', 
    'info@alimentosfrescos.cl', 'Las Flores 890', 602);
INSERT INTO proveedor VALUES (4, 'Bebidas y Más Ltda.', '76456789-2', '322456789', 
    'ventas@bebidasymas.cl', 'El Bosque 345', 502);

-- EMPLEADO: usa secuencia seq_empleado
INSERT INTO empleado VALUES (seq_empleado.NEXTVAL, '12345678-9', 'MARTA', 'GONZÁLEZ', 'SILVA',
    TO_DATE('01/01/2010', 'DD/MM/YYYY'), 850000, 150000, 'S', 'VENDEDOR', NULL, 2050, 210);

INSERT INTO empleado VALUES (seq_empleado.NEXTVAL, '23456789-0', 'JUAN', 'PÉREZ', 'LÓPEZ',
    TO_DATE('15/03/2015', 'DD/MM/YYYY'), 550000, NULL, 'S', 'VENDEDOR', 750, 2060, 216);

INSERT INTO empleado VALUES (seq_empleado.NEXTVAL, '34567890-1', 'JOSÉ', 'FERNÁNDEZ', 'ROJAS',
    TO_DATE('20/06/2018', 'DD/MM/YYYY'), 650000, 80000, 'S', 'VENDEDOR', 750, 2070, 222);

INSERT INTO empleado VALUES (seq_empleado.NEXTVAL, '45678901-2', 'MARÍA', 'RAMÍREZ', 'CASTRO',
    TO_DATE('10/09/2016', 'DD/MM/YYYY'), 700000, 100000, 'S', 'VENDEDOR', 750, 2080, 228);

INSERT INTO empleado VALUES (seq_empleado.NEXTVAL, '56789012-3', 'LUIS', 'MORALES', 'NÚÑEZ',
    TO_DATE('01/02/2020', 'DD/MM/YYYY'), 450000, NULL, 'S', 'ADMINISTRATIVO', 756, 2090, 234);

INSERT INTO empleado VALUES (seq_empleado.NEXTVAL, '67890123-4', 'ANA', 'SOTO', 'VARGAS',
    TO_DATE('15/05/2017', 'DD/MM/YYYY'), 780000, 120000, 'S', 'ADMINISTRATIVO', 750, 2100, 240);

-- Especializaciones
INSERT INTO vendedor VALUES (750, 0.15);
INSERT INTO vendedor VALUES (753, 0.10);
INSERT INTO vendedor VALUES (756, 0.20);
INSERT INTO vendedor VALUES (759, 0.12);

INSERT INTO administrativo VALUES (762);
INSERT INTO administrativo VALUES (765);

-- Productos
INSERT INTO producto VALUES (1001, 'Leche Entera 1L', 990, 'S', 10, 'S', 2, 2, 1);
INSERT INTO producto VALUES (1002, 'Arroz Grado 1 1kg', 1290, 'S', 15, 'S', 5, 1, 1);
INSERT INTO producto VALUES (1003, 'Coca Cola 1.5L', 1590, 'N', 20, 'S', 3, 3, 4);
INSERT INTO producto VALUES (1004, 'Detergente en Polvo 1kg', 2990, 'S', 5, 'S', 1, 4, 2);
INSERT INTO producto VALUES (1005, 'Papas Fritas 150g', 1190, 'S', 25, 'S', 5, 5, 3);
INSERT INTO producto VALUES (1006, 'Yogurt Natural 1L', 1450, 'S', 12, 'S', 4, 2, 1);
INSERT INTO producto VALUES (1007, 'Fideos Spaghetti 400g', 890, 'S', 30, 'S', 5, 1, 1);

-- VENTA: usa IDENTITY automático
INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado) 
    VALUES (TO_DATE('01/10/2025', 'DD/MM/YYYY'), 15500, 1, 750);

INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado) 
    VALUES (TO_DATE('02/10/2025', 'DD/MM/YYYY'), 8950, 2, 753);

INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado) 
    VALUES (TO_DATE('03/10/2025', 'DD/MM/YYYY'), 12380, 3, 756);

INSERT INTO venta (fecha_venta, total_venta, cod_mpago, cod_empleado) 
    VALUES (TO_DATE('04/10/2025', 'DD/MM/YYYY'), 6700, 1, 759);

-- Detalle de ventas
INSERT INTO detalle_venta VALUES (5050, 1001, 5);
INSERT INTO detalle_venta VALUES (5050, 1002, 3);
INSERT INTO detalle_venta VALUES (5050, 1005, 4);

INSERT INTO detalle_venta VALUES (5053, 1003, 2);
INSERT INTO detalle_venta VALUES (5053, 1004, 1);
INSERT INTO detalle_venta VALUES (5053, 1001, 2);

INSERT INTO detalle_venta VALUES (5056, 1002, 5);
INSERT INTO detalle_venta VALUES (5056, 1003, 3);

INSERT INTO detalle_venta VALUES (5059, 1006, 2);
INSERT INTO detalle_venta VALUES (5059, 1007, 4);

COMMIT;

-- ========================================
-- CASO 4: RECUPERACIÓN DE DATOS (INFORMES)
-- ========================================

-- INFORME 1: Simulación de bonos de empleados activos
-- Lista empleados activos con bono asignado, mostrando salario simulado
SELECT 
    id_empleado AS "IDENTIFICADOR",
    nombre_empleado || ' ' || apellido_paterno || ' ' || apellido_materno AS "NOMBRE COMPLETO",
    sueldo_base AS "SALARIO",
    bono_jefatura AS "BONIFICACION",
    sueldo_base + bono_jefatura AS "SALARIO SIMULADO"
FROM empleado
WHERE activo = 'S' 
  AND bono_jefatura IS NOT NULL
ORDER BY sueldo_base + bono_jefatura DESC, apellido_paterno DESC;

-- INFORME 2: Simulación de aumento del 8% para sueldos entre 550,000 y 800,000
-- Lista empleados en rango de sueldo especificado con aumento simulado
SELECT 
    nombre_empleado || ' ' || apellido_paterno || ' ' || apellido_materno AS "EMPLEADO",
    sueldo_base AS "SUELDO",
    '8%' AS "POSIBLE AUMENTO",
    ROUND(sueldo_base * 1.08, 0) AS "SALARIO SIMULADO"
FROM empleado
WHERE sueldo_base BETWEEN 550000 AND 800000
ORDER BY sueldo_base ASC;

-- ========================================
-- CONSULTAS DE VERIFICACIÓN ADICIONALES
-- ========================================

-- Verificar registros insertados por tabla
SELECT 'REGION' AS TABLA, COUNT(*) AS REGISTROS FROM region
UNION ALL
SELECT 'COMUNA', COUNT(*) FROM comuna
UNION ALL
SELECT 'CATEGORIA', COUNT(*) FROM categoria
UNION ALL
SELECT 'MARCA', COUNT(*) FROM marca
UNION ALL
SELECT 'MEDIO_PAGO', COUNT(*) FROM medio_pago
UNION ALL
SELECT 'AFP', COUNT(*) FROM afp
UNION ALL
SELECT 'SALUD', COUNT(*) FROM salud
UNION ALL
SELECT 'PROVEEDOR', COUNT(*) FROM proveedor
UNION ALL
SELECT 'EMPLEADO', COUNT(*) FROM empleado
UNION ALL
SELECT 'VENDEDOR', COUNT(*) FROM vendedor
UNION ALL
SELECT 'PRODUCTO', COUNT(*) FROM producto
UNION ALL
SELECT 'VENTA', COUNT(*) FROM venta
UNION ALL
SELECT 'DETALLE_VENTA', COUNT(*) FROM detalle_venta
ORDER BY TABLA;

-- Verificar valores actuales de secuencias
SELECT seq_salud.CURRVAL AS "Último valor SALUD" FROM dual;
SELECT seq_empleado.CURRVAL AS "Último valor EMPLEADO" FROM dual;

-- ========================================
-- FIN DEL SCRIPT
-- ========================================