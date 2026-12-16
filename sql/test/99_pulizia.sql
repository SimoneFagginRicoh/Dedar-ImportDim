/* 99 - TEST: pulizia a fine test. Database: Dedar_DWH.
   Elimina procedura _TEST, copie _ORIG/_TEST e righe di log scritte dal test.
   Le tabelle di produzione e la procedura di produzione non vengono toccate. */

DROP PROCEDURE IF EXISTS prod_dwh.sp_Update_IncrementalImport_Dim_TEST;

DROP TABLE IF EXISTS prod_dwh.DimSalesHeaderOrder_ORIG,   prod_dwh.DimSalesHeaderOrder_TEST;
DROP TABLE IF EXISTS prod_dwh.DimSalesHeaderInvoice_ORIG, prod_dwh.DimSalesHeaderInvoice_TEST;
DROP TABLE IF EXISTS prod_dwh.DimAccountCategoryPL_ORIG,  prod_dwh.DimAccountCategoryPL_TEST;
DROP TABLE IF EXISTS prod_dwh.DimCurrency_ORIG,           prod_dwh.DimCurrency_TEST;
-- solo se è stato fatto il 06
DROP TABLE IF EXISTS prod_dwh.DimBOM_TEST, prod_dwh.DimProductVariant_TEST, prod_dwh.DimProductionHeaderOrder_TEST;

DELETE FROM prod_log.Log_Procedure
WHERE ProcedureName = 'sp_Update_IncrementalImport_Dim'
  AND (TableName LIKE '%[_]ORIG' OR TableName LIKE '%[_]TEST');
