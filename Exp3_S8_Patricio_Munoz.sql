/*Instrucciones de ejecución:
   -----------------------------------------------
   Bloque 1 -> Conectarse como ADMIN y ejecutar
   Bloque 2 -> Conectarse como PRY2205_USER1 y ejecutar el script del modelo
               (PRY2205_Exp3_S8_CreaEsquemaPoblado__forma_A__2.sql)
   Bloque 3 -> Conectarse como PRY2205_USER1 y ejecutar
   Bloque 4 -> Conectarse como ADMIN y ejecutar
   Bloque 5 -> Conectarse como PRY2205_USER2 y ejecutar
   Bloque 6 -> Conectarse como PRY2205_USER1 y ejecutar
   ============================================================================ */
 
 
/* ============================================================================
   BLOQUE 1 - CASO 1: USUARIOS, ROLES Y PRIVILEGIOS DE SISTEMA
   Conexion: ADMIN
   ============================================================================ */
 
-- --------------------------------------------------------
-- 1.1 Creacion de usuarios
-- --------------------------------------------------------
 
-- PRY2205_USER1: propietario del esquema (owner de tablas), resuelve el Caso 3
CREATE USER PRY2205_USER1
    IDENTIFIED BY Duoc2025#1
    DEFAULT TABLESPACE USERS
    TEMPORARY TABLESPACE TEMP
    QUOTA UNLIMITED ON USERS;
 
-- PRY2205_USER2: desarrollador de consultas, resuelve el Caso 2
CREATE USER PRY2205_USER2
    IDENTIFIED BY Duoc2025#2
    DEFAULT TABLESPACE USERS
    TEMPORARY TABLESPACE TEMP
    QUOTA UNLIMITED ON USERS;
 
-- --------------------------------------------------------
-- 1.2 Creacion de roles
-- Justificacion: el uso de roles permite administrar los
-- privilegios de forma centralizada. Si el perfil de un
-- usuario cambia, basta modificar el rol sin tocar cada
-- usuario individualmente (principio de menor privilegio).
-- --------------------------------------------------------
 
-- Rol para el propietario del esquema: crear objetos y gestionarlos
CREATE ROLE PRY2205_ROL_D;
 
-- Rol para el desarrollador de consultas: acceso restringido a datos
CREATE ROLE PRY2205_ROL_P;
 
-- --------------------------------------------------------
-- 1.3 Privilegios de sistema al ROL_D
-- Necesarios para que USER1 cree y gestione todos los objetos del esquema
-- --------------------------------------------------------
GRANT CREATE SESSION        TO PRY2205_ROL_D;
GRANT CREATE TABLE          TO PRY2205_ROL_D;
GRANT CREATE INDEX          TO
pry2205_rol_d;

GRANT
    CREATE VIEW
TO pry2205_rol_d;

GRANT
    CREATE SYNONYM
TO pry2205_rol_d;

GRANT
    CREATE PUBLIC SYNONYM
TO pry2205_rol_d;
 
-- --------------------------------------------------------
-- 1.4 Privilegios de sistema al ROL_P
-- Necesarios para que USER2 cree vistas, perfiles y usuarios.
-- No se otorga CREATE PUBLIC SYNONYM: USER2 accede a las tablas
-- exclusivamente a traves de los sinonimos publicos de USER1
-- (principio de menor privilegio aplicado).
-- --------------------------------------------------------
GRANT
    CREATE SESSION
TO pry2205_rol_p;

GRANT
    CREATE VIEW
TO pry2205_rol_p;

GRANT
    CREATE PROFILE
TO pry2205_rol_p;

GRANT
    CREATE USER
TO pry2205_rol_p;
 
-- --------------------------------------------------------
-- 1.5 Asignacion de roles a usuarios
-- --------------------------------------------------------
GRANT pry2205_rol_d TO pry2205_user1;

GRANT pry2205_rol_p TO pry2205_user2;
 
 
/* ============================================================================
   BLOQUE 2 - POBLAR EL ESQUEMA
   Conexion: PRY2205_USER1
   Ejecutar el script: PRY2205_Exp3_S8_CreaEsquemaPoblado__forma_A__2.sql
   ============================================================================ */
 
 
/* ============================================================================
   BLOQUE 3 - CASO 1 (continuacion): SINONIMOS
   Conexion: PRY2205_USER1
   ============================================================================ */
 
-- --------------------------------------------------------
-- 3.1 Sinonimos PUBLICOS
-- Justificacion: se usan sinonimos publicos cuando MULTIPLES
-- usuarios (en este caso USER1 y USER2) necesitan acceder a
-- los mismos objetos sin especificar el esquema propietario.
-- USER2 usara estos sinonimos en la vista VW_RECALCULO_COSTOS.
-- --------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM syn_bono_consulta FOR pry2205_user1.bono_consulta;

CREATE OR REPLACE PUBLIC SYNONYM syn_paciente FOR pry2205_user1.paciente;

CREATE OR REPLACE PUBLIC SYNONYM syn_salud FOR pry2205_user1.salud;

CREATE OR REPLACE PUBLIC SYNONYM syn_sistema_salud FOR pry2205_user1.sistema_salud;

CREATE OR REPLACE PUBLIC SYNONYM syn_medico FOR pry2205_user1.medico;

CREATE OR REPLACE PUBLIC SYNONYM syn_cargo FOR pry2205_user1.cargo;

CREATE OR REPLACE PUBLIC SYNONYM syn_unidad_consulta FOR pry2205_user1.unidad_consulta;

CREATE OR REPLACE PUBLIC SYNONYM syn_especialidad_medica FOR pry2205_user1.especialidad_medica;

CREATE OR REPLACE PUBLIC SYNONYM syn_det_especialidad_med FOR pry2205_user1.det_especialidad_med;

CREATE OR REPLACE PUBLIC SYNONYM syn_pagos FOR pry2205_user1.pagos;

CREATE OR REPLACE PUBLIC SYNONYM syn_pct_descto_adulto_mayor FOR pry2205_user1.pct_descto_adulto_mayor;

CREATE OR REPLACE PUBLIC SYNONYM syn_cant_bonos_pac_annio FOR pry2205_user1.cant_bonos_pacientes_annio;
 
-- --------------------------------------------------------
-- 3.2 Sinonimos PRIVADOS de PRY2205_USER1
-- Justificacion: se usan sinonimos privados cuando SOLO el
-- propietario del esquema necesita alias internos propios.
-- Permiten a USER1 referenciar sus tablas con nombres cortos
-- dentro de su propio esquema, sin exponerlos a otros usuarios.
-- --------------------------------------------------------
CREATE OR REPLACE SYNONYM mibono FOR pry2205_user1.bono_consulta;

CREATE OR REPLACE SYNONYM mipac FOR pry2205_user1.paciente;

CREATE OR REPLACE SYNONYM misal FOR pry2205_user1.salud;

CREATE OR REPLACE SYNONYM miss FOR pry2205_user1.sistema_salud;

CREATE OR REPLACE SYNONYM mimed FOR pry2205_user1.medico;

CREATE OR REPLACE SYNONYM micar FOR pry2205_user1.cargo;

CREATE OR REPLACE SYNONYM miuc FOR pry2205_user1.unidad_consulta;

CREATE OR REPLACE SYNONYM miesp FOR pry2205_user1.especialidad_medica;

CREATE OR REPLACE SYNONYM midet FOR pry2205_user1.det_especialidad_med;

CREATE OR REPLACE SYNONYM mipag FOR pry2205_user1.pagos;
 
 
/* ============================================================================
   BLOQUE 4 - CASO 1 (continuacion): PRIVILEGIOS DE OBJETO
   Conexion: ADMIN
   Se otorgan al ROL_P (no al usuario) para centralizar la gestion.
   Solo las tablas estrictamente necesarias para VW_RECALCULO_COSTOS:
     BONO_CONSULTA  -> fecha, hora y costo de la consulta
     PACIENTE       -> datos del paciente y su sal_id
     SALUD          -> tramo de salud y tipo_sal_id
     SISTEMA_SALUD  -> tipo: FONASA ('F') o ISAPRE ('I')
   ============================================================================ */

GRANT SELECT ON pry2205_user1.bono_consulta TO pry2205_rol_p;

GRANT SELECT ON pry2205_user1.paciente TO pry2205_rol_p;

GRANT SELECT ON pry2205_user1.salud TO pry2205_rol_p;

GRANT SELECT ON pry2205_user1.sistema_salud TO pry2205_rol_p;
 
 
/* ============================================================================
   BLOQUE 5 - CASO 2: VISTA VW_RECALCULO_COSTOS
   Conexion: PRY2205_USER2
 
   Requerimientos:
   - Consultas del ANNO ANTERIOR al de ejecucion (fecha parametrica)
   - Realizadas DESPUES de las 17:15 hrs
   - Pacientes de FONASA (tipo_sal_id='F') o ISAPRE (tipo_sal_id='I')
   - Reajuste: costo entre $15.000-$25.000 -> +15%
               costo mayor a $25.000       -> +20%
               resto                       -> sin reajuste
   - Acceso a tablas EXCLUSIVAMENTE por sinonimos publicos del Bloque 3
   - Incluye: funciones de fila, JOINs y subconsulta
   ============================================================================ */

CREATE OR REPLACE VIEW pry2205_user2.vw_recalculo_costos AS
    SELECT
        to_char(bc.fecha_bono, 'DD/MM/YYYY') AS "FECHA BONO",
        TRIM(to_char(pac.pac_run, '99,999,999'))
        || '-'
           || pac.dv_run                        AS "RUT PACIENTE",
        initcap(pac.pnombre)
        ||
        CASE
            WHEN pac.snombre IS NOT NULL THEN
                    ' ' || initcap(pac.snombre)
            ELSE
                ''
        END
        || ' '
           || initcap(pac.apaterno)
              || ' '
                 || initcap(pac.amaterno)             AS "NOMBRE PACIENTE",
        initcap(ss.descripcion)              AS "SISTEMA SALUD",
        bc.hr_consulta                       AS "HORA CONSULTA",
        to_char(bc.costo, 'FM$9,999,999')    AS "COSTO ORIGINAL",
        CASE
            WHEN bc.costo BETWEEN 15000 AND 25000 THEN
                '15%'
            WHEN bc.costo > 25000                 THEN
                '20%'
            ELSE
                'Sin reajuste'
        END                                  AS "% REAJUSTE",
        to_char(
            round(
                CASE
                    WHEN bc.costo BETWEEN 15000 AND 25000 THEN
                        bc.costo * 1.15
                    WHEN bc.costo > 25000 THEN
                        bc.costo * 1.20
                    ELSE bc.costo
                END
            ),
            'FM$9,999,999'
        )                                    AS "COSTO REAJUSTADO"
    FROM
             syn_bono_consulta bc
        JOIN syn_paciente      pac ON pac.pac_run = bc.pac_run
        JOIN syn_salud         sal ON sal.sal_id = pac.sal_id
        JOIN syn_sistema_salud ss ON ss.tipo_sal_id = sal.tipo_sal_id
    WHERE
    -- Filtro parametrico: ano anterior al de ejecucion (sin fechas fijas)
            EXTRACT(YEAR FROM bc.fecha_bono) = EXTRACT(YEAR FROM sysdate) - 1
    -- Solo consultas despues de las 17:15 hrs
        AND TO_DATE(bc.hr_consulta, 'HH24:MI') > TO_DATE('17:15', 'HH24:MI')
    -- Pacientes de FONASA o ISAPRE (subconsulta)
            AND sal.tipo_sal_id IN (
            SELECT
                ss2.tipo_sal_id
            FROM
                syn_sistema_salud ss2
            WHERE
                ss2.tipo_sal_id IN ( 'F', 'I' )
        )
    ORDER BY
        bc.fecha_bono ASC,
        pac.pac_run ASC;
 
 
/* ============================================================================
   BLOQUE 6 - CASO 3: VISTA Y OPTIMIZACION
   Conexion: PRY2205_USER1
   ============================================================================ */
 
-- --------------------------------------------------------
-- 3.1 Vista VW_AUM_MEDICO_X_CARGO
-- Medicos que atienden pacientes (cargo contiene "ATEN"):
--   car_id 300 = 'Medico atencion adulto'
--   car_id 400 = 'Medico atencion ambulatoria'
--   car_id 800 = 'Medico atencOn urgencia' (error tipografico en datos)
-- Simula aumento de sueldo del 15%, ordenado de mayor a menor.
-- --------------------------------------------------------

CREATE OR REPLACE VIEW pry2205_user1.vw_aum_medico_x_cargo AS
    SELECT
        TRIM(to_char(med.rut_med, '99,999,999'))
        || '-'
           || med.dv_run                             AS "RUT MEDICO",
        initcap(med.pnombre)
        ||
        CASE
            WHEN med.snombre IS NOT NULL THEN
                    ' ' || initcap(med.snombre)
            ELSE
                ''
        END
        || ' '
           || initcap(med.apaterno)
              || ' '
                 || initcap(med.amaterno)                  AS "NOMBRE MEDICO",
        initcap(car.nombre)                       AS "CARGO",
        to_char(med.fecha_contrato, 'DD/MM/YYYY') AS "FECHA CONTRATO",
        to_char(med.sueldo_base, 'FM$9,999,999')  AS "SUELDO BASE",
        to_char(
            round(med.sueldo_base * 1.15),
            'FM$9,999,999'
        )                                         AS "SUELDO AUMENTADO",
        to_char(
            round(med.sueldo_base * 0.15),
            'FM$9,999,999'
        )                                         AS "MONTO AUMENTO"
    FROM
             syn_medico med
        JOIN syn_cargo car ON car.car_id = med.car_id
    WHERE
    -- UPPER() para insensibilidad a mayusculas y tildes
    -- '%ATEN%' cubre: atencion, atencion ambulatoria y el error tipografico "atencOn"
        upper(car.nombre) LIKE '%ATEN%'
    ORDER BY
        round(med.sueldo_base * 1.15) DESC;
 
-- --------------------------------------------------------
-- 3.2 Indices para optimizar VW_AUM_MEDICO_X_CARGO
--
-- Ejecutar EXPLAIN PLAN antes y despues para comparar:
--   EXPLAIN PLAN FOR SELECT * FROM PRY2205_USER1.VW_AUM_MEDICO_X_CARGO;
--   SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
--
-- Antes: TABLE ACCESS FULL en MEDICO y CARGO
-- Despues: INDEX RANGE SCAN / INDEX FAST FULL SCAN
-- --------------------------------------------------------
 
-- Indice 1: sobre UPPER(CARGO.NOMBRE)
-- Tipo: function-based index
-- Optimiza: WHERE UPPER(CAR.NOMBRE) LIKE '%ATEN%'
CREATE INDEX pry2205_user1.idx_cargo_nombre_upper ON
    pry2205_user1.cargo ( upper(nombre) );
 
-- Indice 2: sobre MEDICO.CAR_ID (clave foranea)
-- Optimiza: JOIN entre MEDICO y CARGO por CAR_ID
CREATE INDEX pry2205_user1.idx_medico_car_id ON
    pry2205_user1.medico (
        car_id
    );
 
-- Indice 3: sobre MEDICO.SUELDO_BASE DESC
-- Optimiza: ORDER BY ROUND(SUELDO_BASE * 1.15) DESC
CREATE INDEX pry2205_user1.idx_medico_sueldo_desc ON
    pry2205_user1.medico (
        sueldo_base
        DESC
    );
 
-- Si el optimizador no utiliza los indices, forzar estadisticas:
-- EXEC DBMS_STATS.GATHER_TABLE_STATS('PRY2205_USER1', 'MEDICO');
-- EXEC DBMS_STATS.GATHER_TABLE_STATS('PRY2205_USER1', 'CARGO');