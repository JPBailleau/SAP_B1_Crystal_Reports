SELECT
    T2."U_beas_belnrid" AS "N° OF Beas",
    T2."U_beas_belposid" AS "Pos. OF",
    T1."ItemCode",
    T2."Dscription",
    T4."U_beas_znr" AS "Laize(mm)",
    T4."ItmsGrpCod" AS "Groupe Article",
    T2."U_beas_ver" AS "Version",
    T1."BatchNum" AS "N° de Lot",
    -- Ajout du statut du lot ici
    CASE T3."Status"
        WHEN 0 THEN 'Libre'
        WHEN 1 THEN 'Non accessible'
        WHEN 2 THEN 'Bloqué'
        ELSE 'Inconnu'
        END AS "Statut Lot",
    T3."ExpDate" AS "Date de Péremption",
    T6."ResourceId" AS "Machine",
    T4."U_beas_me_verbr" AS "Unité de stock",
    T1."Quantity" AS "Qté Entrée",
    T0."DocNum" AS "N° Entrée SAP",
    T0."DocDate" AS "Date d'Entrée",
    T2."WhsCode" AS "Zone",
    T7."U_NAME"

FROM OIGN T0
         INNER JOIN IBT1 T1 ON T0."DocEntry" = T1."BaseEntry" AND T1."BaseType" = 59
         INNER JOIN IGN1 T2 ON T0."DocEntry" = T2."DocEntry" AND T1."BaseLinNum" = T2."LineNum"
         LEFT JOIN OBTN T3 ON T1."BatchNum" = T3."DistNumber" AND T1."ItemCode" = T3."ItemCode"
         INNER JOIN OITM T4 ON T3."ItemCode" = T4."ItemCode"
         INNER JOIN BEASV_WORKORDER_POS T5 ON T2."U_beas_belnrid" = T5."DocEntry"
         INNER JOIN BEASV_WORKORDER_ROUTING T6 ON T2."U_beas_belnrid" = T6."DocEntry"
         LEFT JOIN OUSR T7 ON T0."UserSign" = T7."USERID"

WHERE
    T1."BatchNum" = '100/10/0003'
  AND T6."PositionType"='master'
  AND T4."ItmsGrpCod" IN (105,116)