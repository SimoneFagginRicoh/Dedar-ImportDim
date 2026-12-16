/* 04 - TEST: esegue procedura attuale e procedura modificata sulle copie e misura i tempi.
   Database: Dedar_DWH. Scrive solo le tabelle _ORIG/_TEST e due righe a testa in prod_log.Log_Procedure.
   QUANDO: in un momento in cui ADF non sta ricaricando lo Stage (es. fuori dalle finestre Hot/Afternoon),
           così le due procedure leggono gli stessi dati.
   Ordine: per ogni dimensione prima la procedura attuale, poi la modificata (stessa fotografia dello Stage
           salvo modifiche in mezzo). I tempi finiscono nella tabella #tempi, mostrata alla fine. */

IF OBJECT_ID('tempdb..#tempi') IS NOT NULL DROP TABLE #tempi;
CREATE TABLE #tempi (dimensione varchar(100), versione varchar(10), secondi int);

DECLARE @t0 datetime2;

/* DimSalesHeaderOrder */
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim      'prod_stg', 'DimSalesHeaderOrder',  'prod_dwh', 'DimSalesHeaderOrder_ORIG';
INSERT #tempi VALUES ('DimSalesHeaderOrder', 'attuale', DATEDIFF(second, @t0, SYSDATETIME()));
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimSalesHeaderOrder',  'prod_dwh', 'DimSalesHeaderOrder_TEST';
INSERT #tempi VALUES ('DimSalesHeaderOrder', 'modificata', DATEDIFF(second, @t0, SYSDATETIME()));

/* DimSalesHeaderInvoice: le due sorgenti che in produzione scrivono nella stessa destinazione */
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim      'prod_stg', 'DimSalesHeaderInvoice', 'prod_dwh', 'DimSalesHeaderInvoice_ORIG';
EXEC prod_dwh.sp_Update_IncrementalImport_Dim      'prod_stg', 'DimHeaderAdjustments',  'prod_dwh', 'DimSalesHeaderInvoice_ORIG';
INSERT #tempi VALUES ('DimSalesHeaderInvoice (2 sorgenti)', 'attuale', DATEDIFF(second, @t0, SYSDATETIME()));
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimSalesHeaderInvoice', 'prod_dwh', 'DimSalesHeaderInvoice_TEST';
EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimHeaderAdjustments',  'prod_dwh', 'DimSalesHeaderInvoice_TEST';
INSERT #tempi VALUES ('DimSalesHeaderInvoice (2 sorgenti)', 'modificata', DATEDIFF(second, @t0, SYSDATETIME()));

/* DimAccountCategoryPL: sorgente locale prod_app */
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim      'prod_app', 'DimAccountCategoryPL', 'prod_dwh', 'DimAccountCategoryPL_ORIG';
INSERT #tempi VALUES ('DimAccountCategoryPL', 'attuale', DATEDIFF(second, @t0, SYSDATETIME()));
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_app', 'DimAccountCategoryPL', 'prod_dwh', 'DimAccountCategoryPL_TEST';
INSERT #tempi VALUES ('DimAccountCategoryPL', 'modificata', DATEDIFF(second, @t0, SYSDATETIME()));

/* DimCurrency: dimensione piccola */
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim      'prod_stg', 'DimCurrency', 'prod_dwh', 'DimCurrency_ORIG';
INSERT #tempi VALUES ('DimCurrency', 'attuale', DATEDIFF(second, @t0, SYSDATETIME()));
SET @t0 = SYSDATETIME();
EXEC prod_dwh.sp_Update_IncrementalImport_Dim_TEST 'prod_stg', 'DimCurrency', 'prod_dwh', 'DimCurrency_TEST';
INSERT #tempi VALUES ('DimCurrency', 'modificata', DATEDIFF(second, @t0, SYSDATETIME()));

SELECT * FROM #tempi ORDER BY dimensione, versione;
