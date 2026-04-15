SELECT
    -- Champs d'origine conservés à 100%
    T2."U_beas_belnrid"      AS "N° OF Beas",
    T2."U_beas_belposid"     AS "Pos. OF",
    T1."ItemCode",
    T2."Dscription",
    T4."U_beas_znr"          AS "Laize(mm)",
    T4."SellItem"                AS "Vendu?",
    T2."U_beas_ver"          AS "Version",
    T1."BatchNum"            AS "N° de Lot",
    T3."DistNumber",
    T3."ExpDate"             AS "Date de Péremption",
    T1."Quantity"            AS "Qté Entrée",
    T6."ResourceId"          AS "Machine",
    T4."U_beas_me_verbr"     AS "Unité de stock",
    T4."SalUnitMsr"          AS "Unité de vente",
    T0."DocNum"              AS "N° Entrée SAP",
    T0."DocDate"             AS "Date d'Entrée",
    T2."WhsCode"             AS "Zone",
    T7."U_NAME"              AS "Utilisateur",
    T8."BaseDocNum",
    T9."DocNum"              AS "N° Commande SAP",
    T9."CardName"            AS "Nom Client",
    T10."StreetB",
    T10."ZipCodeB",
    T10."CityB",
    T10."CountryB",

    -- AJOUT : Logique de format automatique
    -- Si pas de client ou pas de format dans OSCN, on force GE0029
    COALESCE(T11."U_ADES_GET", 'GE0029') AS "CodeFormatEtiquette"

FROM OIGN T0
         INNER JOIN IGN1 T2 ON T0."DocEntry" = T2."DocEntry"
         INNER JOIN IBT1 T1 ON T1."BaseEntry" = T0."DocEntry"
    AND T1."BaseLinNum" = T2."LineNum"
    AND T1."BaseType" = 59
         LEFT JOIN OBTN T3 ON T3."ItemCode" = T1."ItemCode"
    AND T3."DistNumber" = T1."BatchNum"
         INNER JOIN OITM T4 ON T4."ItemCode" = T1."ItemCode"

    -- Vos jointures Beas d'origine
         LEFT JOIN BEASV_WORKORDER_ROUTING T6 ON T6."DocEntry" = T2."U_beas_belnrid"
    AND T6."PositionType" = 'master'
         LEFT JOIN OUSR T7 ON T7."USERID" = T0."UserSign"
         LEFT JOIN BEAS_FTPOS T8 ON T8."BELNR_ID" = T2."U_beas_belnrid"
    AND T8."BELPOS_ID" = T2."U_beas_belposid"

    -- Vos liens SAP d'origine (qui fonctionnaient)
         LEFT JOIN ORDR T9 ON T9."DocNum" = T8."BaseDocNum"
         LEFT JOIN RDR12 T10 ON T10."DocEntry" = T9."DocEntry"

    -- AJOUT : Lien pour récupérer le code format chez le client
         LEFT JOIN OSCN T11 ON T11."ItemCode" = T4."ItemCode"
    AND T11."CardCode" = T9."CardCode"

WHERE
    T2."U_beas_belnrid" = {?@OF}
  AND (T1."BatchNum" = '{?@LOT}' OR '{?@LOT}' = '')
  AND T4."SellItem" = 'Y'