/* 06 - TEST (facoltativo): controllo di tempdb con più dimensioni grandi in parallelo.
   Come si usa: aprire 4 finestre SSMS su Dedar_DWH e lanciare in ognuna, quasi insieme, una delle EXEC qui sotto
   (le copie _TEST vanno create prima con lo stesso schema del 03). In una quinta finestra lanciare più volte
   la query di monitoraggio in fondo.
   Esito atteso: tempdb usato nell'ordine di qualche centinaio di MB fino a ~2 GB, contro un massimo di 384 GB. */

-- finestra 1
-- EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimSalesHeaderOrder',      'prod_dwh', 'DimSalesHeaderOrder_TEST';
-- finestra 2
-- EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimBOM',                   'prod_dwh', 'DimBOM_TEST';
-- finestra 3
-- EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimProductVariant',        'prod_dwh', 'DimProductVariant_TEST';
-- finestra 4
-- EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimProductionHeaderOrder', 'prod_dwh', 'DimProductionHeaderOrder_TEST';

-- monitoraggio (quinta finestra)
SELECT su.session_id,
       (su.user_objects_alloc_page_count - su.user_objects_dealloc_page_count) * 8 / 1024 AS tempdb_oggetti_utente_mb,
       (su.internal_objects_alloc_page_count - su.internal_objects_dealloc_page_count) * 8 / 1024 AS tempdb_interni_mb
FROM sys.dm_db_session_space_usage su
WHERE su.user_objects_alloc_page_count > 0 OR su.internal_objects_alloc_page_count > 0
ORDER BY tempdb_oggetti_utente_mb DESC;
