/* Query di diagnostica usate il 16/12/2026 durante il caricamento lento di DimSalesHeaderOrder.
   Database: Dedar_DWH. Solo letture. Utili se il caricamento delle dimensioni si blocca di nuovo. */

/* 1. Cosa sta girando: blocchi, attese, CPU, statement corrente.
      Lanciarla due volte a un minuto di distanza: se cpu_s e logical_reads crescono sta lavorando,
      se restano fermi con un'attesa LCK_M_% è bloccata (vedi blocking_session_id). */
SELECT  r.session_id,
        r.blocking_session_id,
        r.status,
        r.command,
        r.wait_type,
        r.wait_time / 1000          AS wait_s,
        r.total_elapsed_time / 1000 AS elapsed_s,
        r.cpu_time / 1000           AS cpu_s,
        r.logical_reads,
        r.row_count,
        s.program_name,
        s.login_name,
        SUBSTRING(t.text, r.statement_start_offset / 2 + 1,
                  (CASE WHEN r.statement_end_offset = -1 THEN DATALENGTH(t.text)
                        ELSE r.statement_end_offset END - r.statement_start_offset) / 2 + 1) AS statement_corrente,
        OBJECT_NAME(t.objectid, t.dbid) AS oggetto
FROM sys.dm_exec_requests r
JOIN sys.dm_exec_sessions s ON s.session_id = r.session_id
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.session_id <> @@SPID
ORDER BY r.total_elapsed_time DESC;

/* 2. Avanzamento operatore per operatore della query in corso (sostituire 134 con il session_id trovato sopra).
      Remote Query = lettura della tabella esterna dallo Stage. */
SELECT node_id, physical_operator_name, row_count, estimate_row_count
FROM sys.dm_exec_query_profiles
WHERE session_id = 134
ORDER BY node_id;

/* 3. Righe in Stage e in DWH per una dimensione. */
SELECT (SELECT COUNT(*) FROM prod_stg.DimSalesHeaderOrder) AS righe_stage,
       (SELECT COUNT(*) FROM prod_dwh.DimSalesHeaderOrder) AS righe_dwh;

/* 4. Indici sulla tabella DWH (il 16/12 DimSalesHeaderOrder non ne aveva: è un heap). */
SELECT i.name, i.type_desc, c.name AS colonna
FROM sys.indexes i
JOIN sys.index_columns ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.object_id = OBJECT_ID('prod_dwh.DimSalesHeaderOrder');

/* 5. Dimensione delle tabelle Dim del DWH (stima dello spazio che occupa la copia in #stg). */
SELECT t.name AS tabella,
       SUM(ps.row_count) AS righe,
       SUM(ps.reserved_page_count) * 8 / 1024 AS mb
FROM sys.dm_db_partition_stats ps
JOIN sys.tables t ON t.object_id = ps.object_id
WHERE SCHEMA_NAME(t.schema_id) = 'prod_dwh' AND t.name LIKE 'Dim%' AND ps.index_id IN (0,1)
GROUP BY t.name
ORDER BY mb DESC;

/* 6. Spazio massimo di tempdb. */
SELECT SUM(CAST(max_size AS bigint)) * 8 / 1024 AS tempdb_max_mb
FROM tempdb.sys.database_files
WHERE type_desc = 'ROWS' AND max_size > 0;
