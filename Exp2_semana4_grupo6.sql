--INFORME 1 - Listado de Trabajadores
SELECT
  UPPER(TRIM(t.nombre || ' ' || t.appaterno || ' ' || NVL(t.apmaterno,''))) AS "Nombre Completo Trabajador",
  TO_CHAR(t.numrut,'FM99G999G999') || '-' || t.dvrut AS "Rut Trabajador",
  UPPER(NVL(tt.desc_categoria,'SIN CARGO')) AS "Tipo trabajador",
  UPPER(NVL(cc.nombre_ciudad,'SIN CIUDAD')) AS "Ciudad Trabajador",
  TO_CHAR(ROUND(t.sueldo_base),'FM$9G999G999') AS "Sueldo Base"
FROM trabajador t
LEFT JOIN tipo_trabajador tt ON t.id_categoria_t = tt.id_categoria
LEFT JOIN comuna_ciudad cc ON t.id_ciudad = cc.id_ciudad
WHERE NVL(t.sueldo_base,0) BETWEEN 650000 AND 3000000
ORDER BY cc.nombre_ciudad DESC, t.sueldo_base ASC;

-----------------------------------------------------------------------------
-- INFORME Caso 2 - Listado Cajeros
SELECT
    SUBSTR(TO_CHAR(t.numrut), 1, LENGTH(TO_CHAR(t.numrut)) - 6) || '.' ||
    SUBSTR(TO_CHAR(t.numrut), LENGTH(TO_CHAR(t.numrut)) - 5, 3) || '.' ||
    SUBSTR(TO_CHAR(t.numrut), LENGTH(TO_CHAR(t.numrut)) - 2, 3) || '-' ||
    t.dvrut AS "RUT Trabajador",

    UPPER(t.nombre || ' ' || t.appaterno) AS "Nombre Trabajador",
    COUNT(tc.nro_ticket) AS "Total Tickets",
    TO_CHAR(SUM(tc.monto_ticket), 'FM$9G999G999') AS "Total Vendido",
    TO_CHAR(SUM(ct.valor_comision), 'FM$9G999G999') AS "Comisión Total",
    UPPER(tt.desc_categoria) AS "Tipo Trabajador",
    UPPER(cc.nombre_ciudad) AS "Ciudad Trabajador"

FROM trabajador t
JOIN tickets_concierto tc 
    ON tc.numrut_t = t.numrut
JOIN comisiones_ticket ct 
    ON ct.nro_ticket = tc.nro_ticket
JOIN tipo_trabajador tt 
    ON tt.id_categoria = t.id_categoria_t
JOIN comuna_ciudad cc 
    ON cc.id_ciudad = t.id_ciudad

WHERE t.numrut IN (12456905,12113369,12642309,12648200,11670042)

GROUP BY 
    t.numrut, t.dvrut,
    t.nombre, t.appaterno,
    tt.desc_categoria,
    cc.nombre_ciudad

ORDER BY SUM(tc.monto_ticket) DESC;

-------------------------------------------------------------------------
-- INFORME 3 - Listado Bonificaciones
SELECT
    TO_CHAR(t.numrut, 'FM999G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') AS "RUT Trabajador",
    INITCAP(t.nombre || ' ' || t.appaterno) AS "Trabajador Nombre",
    EXTRACT(YEAR FROM t.fecing) AS "Año Ingreso",
    (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) AS "Años Antigüedad",
    (SELECT COUNT(af.numrut_carga) FROM asignacion_familiar af WHERE af.numrut_t = t.numrut) AS "Num. Cargas Familiares",
    INITCAP(s.nombre_isapre) AS "Nombre Isapre",
    TO_CHAR(t.sueldo_base, 'L999G999G999', 'NLS_NUMERIC_CHARACTERS='',.''') AS "Sueldo Base",
    CASE
        WHEN UPPER(s.nombre_isapre) = 'FONASA'
        -- Valor positivo: con signo de pesos ($)
        THEN TO_CHAR(ROUND(t.sueldo_base * 0.01), 'L999G999', 'NLS_NUMERIC_CHARACTERS='',.''')
        ELSE LPAD(TO_CHAR(0), 18, ' ') 
    END AS "Bono Fonasa",
    TO_CHAR(
        CASE
            WHEN (EXTRACT(YEAR FROM SYSDATE) - EXTRACT(YEAR FROM t.fecing)) <= 10
                 THEN ROUND(t.sueldo_base * 0.10)
            ELSE ROUND(t.sueldo_base * 0.15)
        END,
        'L999G999G999', 'NLS_NUMERIC_CHARACTERS='',.'''
    ) AS "Bono Antigüedad",
    INITCAP(a.nombre_afp) AS "Nombre AFP",
    INITCAP(eciv.desc_estcivil) AS "Estado Civil"

FROM trabajador t
JOIN isapre s ON t.cod_isapre = s.cod_isapre
JOIN afp a ON t.cod_afp = a.cod_afp
JOIN est_civil ec ON t.numrut = ec.numrut_t
JOIN estado_civil eciv ON ec.id_estcivil_est = eciv.id_estcivil

WHERE (ec.fecter_estcivil IS NULL OR ec.fecter_estcivil > SYSDATE)

ORDER BY t.numrut ASC;

