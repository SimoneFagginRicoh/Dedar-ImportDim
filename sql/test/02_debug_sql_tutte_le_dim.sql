/* 02 - TEST: stampa lo SQL generato dalla procedura _TEST per TUTTE le dimensioni attive, senza eseguire nulla.
   Database: Dedar_DWH. Scritture: nessuna (@Debug = 1 fa solo PRINT).
   Cosa controllare nei Messaggi:
     - per ogni dimensione c'è il blocco "SELECT * INTO #stg FROM <schema>.<tabella>" seguito da UPDATE e INSERT che leggono da #stg;
     - nessun errore di sintassi o di oggetto mancante.
   Nota: PRINT tronca a 4000 caratteri, quindi per le dimensioni con molte colonne la fine dell'INSERT può non vedersi.
   Succede già con la procedura attuale, non dipende dalla modifica. */

DECLARE @s varchar(50), @ts varchar(50), @d varchar(50), @td varchar(50);

DECLARE c CURSOR LOCAL FAST_FORWARD FOR
    SELECT SchemaSource, TableSource, SchemaDestination, TableDestination
    FROM prod_cfg.ETLStageImport
    WHERE TableType = 'DIM' AND EnableImport = 'Y'
    ORDER BY TableSource;

OPEN c;
FETCH NEXT FROM c INTO @s, @ts, @d, @td;
WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT '==================== ' + @s + '.' + @ts + ' -> ' + @d + '.' + @td;
    EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST
         @SchemaSource = @s, @TableSource = @ts, @Schemadestination = @d, @TableDestination = @td, @Debug = 1;
    FETCH NEXT FROM c INTO @s, @ts, @d, @td;
END
CLOSE c;
DEALLOCATE c;
