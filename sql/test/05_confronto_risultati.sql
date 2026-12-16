/* 05 - TEST: confronta _ORIG e _TEST di ogni dimensione.
   Database: Dedar_DWH. Solo letture.
   Confronta le colonne che la procedura scrive, cioè quelle della tabella sorgente: eventuali colonne
   della destinazione che la procedura non tocca (es. chiavi IDENTITY generate dal DWH) sono escluse,
   perché per le righe nuove possono avere valori diversi tra le due copie anche se tutto è corretto.
   Esito atteso: righe uguali e 0 differenze in entrambi i sensi per tutte e 4 le dimensioni.
   Se ci sono differenze, prima di tutto verificare che lo Stage non sia cambiato tra le due esecuzioni del 04. */

DECLARE @casi TABLE (schema_src sysname, tab_src sysname, tab_dst sysname);
INSERT @casi VALUES
 ('prod_stg', 'DimSalesHeaderOrder',   'DimSalesHeaderOrder'),
 ('prod_stg', 'DimSalesHeaderInvoice', 'DimSalesHeaderInvoice'),
 ('prod_app', 'DimAccountCategoryPL',  'DimAccountCategoryPL'),
 ('prod_stg', 'DimCurrency',           'DimCurrency');

DECLARE @ss sysname, @ts sysname, @td sysname, @cols nvarchar(max), @sql nvarchar(max);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT schema_src, tab_src, tab_dst FROM @casi;
OPEN c; FETCH NEXT FROM c INTO @ss, @ts, @td;
WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT @cols = STRING_AGG(CAST(QUOTENAME(COLUMN_NAME) AS nvarchar(max)), ',') WITHIN GROUP (ORDER BY ORDINAL_POSITION)
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_SCHEMA = @ss AND TABLE_NAME = @ts;

    SET @sql = N'
    SELECT ''' + @td + N''' AS dimensione,
           (SELECT COUNT(*) FROM prod_dwh.' + QUOTENAME(@td + '_ORIG') + N') AS righe_orig,
           (SELECT COUNT(*) FROM prod_dwh.' + QUOTENAME(@td + '_TEST') + N') AS righe_test,
           (SELECT COUNT(*) FROM (SELECT ' + @cols + N' FROM prod_dwh.' + QUOTENAME(@td + '_ORIG') + N'
                                  EXCEPT
                                  SELECT ' + @cols + N' FROM prod_dwh.' + QUOTENAME(@td + '_TEST') + N') x) AS solo_in_orig,
           (SELECT COUNT(*) FROM (SELECT ' + @cols + N' FROM prod_dwh.' + QUOTENAME(@td + '_TEST') + N'
                                  EXCEPT
                                  SELECT ' + @cols + N' FROM prod_dwh.' + QUOTENAME(@td + '_ORIG') + N') x) AS solo_in_test;';
    EXEC sp_executesql @sql;
    FETCH NEXT FROM c INTO @ss, @ts, @td;
END
CLOSE c; DEALLOCATE c;
