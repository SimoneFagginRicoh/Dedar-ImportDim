/* prod_dwh.sp_Update_IncrementalImport_Dim - versione modificata (proposta del 16/12/2026, NON ancora rilasciata)
   Unica modifica: la tabella sorgente viene letta una volta sola in #stg. Vedi README.md e docs/rilascio.md.
   Le righe originali sono commentate con [prima del 20261216]; la versione completa originale è in sql/originale/. */
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




ALTER procedure [prod_dwh].[sp_Update_IncrementalImport_Dim] 
 @SchemaSource varchar(50)
 ,@TableSource varchar(50)
 ,@Schemadestination  varchar(50)
 ,@TableDestination  varchar(50)
 ,@Debug int = 0
as


----------------------------------------------------------------------------
--------------------------------DEBUG --------------------------------------
----------------------------------------------------------------------------

 --DECLARE @SchemaSource varchar(50)
 --DECLARE @TableSource  varchar(50)
 --DECLARE @SchemaDestination varchar(50)
 --DECLARE @TableDestination  varchar(50)
 --DECLARE @Debug INT

 --SET @SchemaSource = 'prod_stg'
 --SET  @TableSource = 'DimCustomer'
 --SET @SchemaDestination = 'prod_dwh'
 --SET  @TableDestination = 'DimCustomer'
 --SET  @Debug = 0

----------------------------------------------------------------------------
----------------------------------------------------------------------------
----------------------------------------------------------------------------


declare @tablekey nvarchar(max) = ''
declare @sql nvarchar(max) = ''
declare @SQlUpdate nvarchar(max) = ''
declare @SQlInsert nvarchar(max) = ''
declare @UpdateColumns nvarchar(max) = ''
declare @InsertColumnsDwh nvarchar(max) = ''
declare @InsertColumnsStg nvarchar(max) = ''
declare @sqlInsertLog varchar(max) = ''
-- SF 20261216 lettura unica dello Stage: copia locale della tabella sorgente, usata sia dall'UPDATE sia dall'INSERT
declare @SQlCopy nvarchar(max) = ''






IF @TableSource <> ''
BEGIN 
	SELECT 
		@UpdateColumns = @UpdateColumns +',' +'['+ COLUMN_NAME +'] = dim_stg.['+ COLUMN_NAME +']' +char(13)
		,@InsertColumnsDwh =  @InsertColumnsDwh+',' +'['+ COLUMN_NAME +']'  +char(13)
		,@InsertColumnsStg =  @InsertColumnsStg+',' +'dim_stg.[' + COLUMN_NAME   +']'+char(13) 
	FROM INFORMATION_SCHEMA.COLUMNS
	WHERE TABLE_NAME = @tableSource and TABLE_SCHEMA = @SchemaSource

	-- SF 20261216 lettura unica dello Stage: la tabella sorgente (per prod_stg è una tabella esterna verso Dedar_Stage)
	--             viene letta una volta sola e copiata in #stg. Prima veniva letta due volte, una per l'UPDATE
	--             e una per l'INSERT. #stg è una tabella temporanea di sessione: le dimensioni che ADF carica
	--             in parallelo hanno ognuna la propria #stg e non si danno fastidio. Nessun indice su #stg:
	--             se Hash_PK fosse un tipo non indicizzabile (max o > 900 byte) la CREATE INDEX farebbe fallire
	--             il caricamento; le statistiche automatiche di #stg bastano all'ottimizzatore.
	SET @SQlCopy = 'SELECT * INTO #stg FROM ' + @schemasource +'.'+ @tablesource +char(13)

	SET @SQlUpdate = 'UPDATE dim_dwh ' +char(13)
				 + 'SET '+char(13)
				 + substring(@UpdateColumns,2,len(@UpdateColumns))
				 +'FROM ' + @schemadestination +'.'+@tabledestination +' dim_dwh' +char(13)
				 -- SF 20261216 lettura unica dello Stage: l'UPDATE legge da #stg invece che dalla tabella sorgente
				 -- [prima del 20261216] +'INNER JOIN '+ @schemasource +'.'+  @tablesource +'  dim_stg '+ char(13)
				 +'INNER JOIN #stg dim_stg '+ char(13)
				 +'ON dim_dwh.Hash_PK = dim_stg.Hash_PK'



	SET @SQlInsert = 'INSERT INTO ' + @schemadestination +'.'+@tabledestination +char(13)
				 + '('+char(13)
				 + substring(@InsertColumnsDwh,2,len(@InsertColumnsDwh)) 
				 +')'+char(13)
				 +'SELECT '+char(13)
				 + substring(@InsertColumnsStg,2,len(@InsertColumnsStg)) 
				 -- SF 20261216 lettura unica dello Stage: l'INSERT legge da #stg invece che dalla tabella sorgente
				 -- [prima del 20261216] +'FROM ' + @schemasource +'.'+  @tablesource+' dim_stg' +char(13)
				 +'FROM #stg dim_stg' +char(13)
				 +'LEFT JOIN '+ @schemadestination +'.'+  @tabledestination +'  dim_dwh '+ char(13)
				 +'ON dim_dwh.Hash_PK = dim_stg.Hash_PK'+ char(13)
				 +'WHERE dim_dwh.Hash_PK IS NULL'

	
	SET @sqlInsertLog = CONCAT(
	'INSERT INTO [prod_log].[Log_Procedure] ([ProcedureName],[TableName],[StartTime]) VALUES (''sp_Update_IncrementalImport_Dim'',''' , @tabledestination , ''', getdate())')

	-- SF 20261216 lettura unica dello Stage: la copia in #stg va in testa allo stesso batch dinamico di UPDATE e INSERT,
	--             così la tabella temporanea è visibile a entrambi. In fondo al batch la DROP esplicita di #stg
	--             (se il batch va in errore prima, SQL Server la elimina comunque a fine EXEC)
	-- [prima del 20261216] SET @sql = @SQlUpdate +char(13)+@SQlInsert +char(13)+ @sqlInsertLog
	SET @sql = @SQlCopy +char(13)+ @SQlUpdate +char(13)+@SQlInsert +char(13)+ @sqlInsertLog +char(13)+ 'DROP TABLE IF EXISTS #stg'
	IF @Debug = 1
		PRINT(@sql)
	ELSE
		EXEC(@sql)

END



GO
