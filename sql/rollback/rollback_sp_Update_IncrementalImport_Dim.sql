/* ROLLBACK - riporta prod_dwh.sp_Update_IncrementalImport_Dim alla versione in produzione al 16/12/2026.
   Identico a sql/originale/ tranne CREATE -> ALTER. Database: Dedar_DWH. Non tocca tabelle né dati. */
/****** Object:  StoredProcedure [prod_dwh].[sp_Update_IncrementalImport_Dim]    Script Date: 16/12/2026 16:22:11 ******/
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






IF @TableSource <> ''
BEGIN 
	SELECT 
		@UpdateColumns = @UpdateColumns +',' +'['+ COLUMN_NAME +'] = dim_stg.['+ COLUMN_NAME +']' +char(13)
		,@InsertColumnsDwh =  @InsertColumnsDwh+',' +'['+ COLUMN_NAME +']'  +char(13)
		,@InsertColumnsStg =  @InsertColumnsStg+',' +'dim_stg.[' + COLUMN_NAME   +']'+char(13) 
	FROM INFORMATION_SCHEMA.COLUMNS
	WHERE TABLE_NAME = @tableSource and TABLE_SCHEMA = @SchemaSource

	SET @SQlUpdate = 'UPDATE dim_dwh ' +char(13)
				 + 'SET '+char(13)
				 + substring(@UpdateColumns,2,len(@UpdateColumns))
				 +'FROM ' + @schemadestination +'.'+@tabledestination +' dim_dwh' +char(13)
				 +'INNER JOIN '+ @schemasource +'.'+  @tablesource +'  dim_stg '+ char(13)
				 +'ON dim_dwh.Hash_PK = dim_stg.Hash_PK'



	SET @SQlInsert = 'INSERT INTO ' + @schemadestination +'.'+@tabledestination +char(13)
				 + '('+char(13)
				 + substring(@InsertColumnsDwh,2,len(@InsertColumnsDwh)) 
				 +')'+char(13)
				 +'SELECT '+char(13)
				 + substring(@InsertColumnsStg,2,len(@InsertColumnsStg)) 
				 +'FROM ' + @schemasource +'.'+  @tablesource+' dim_stg' +char(13)
				 +'LEFT JOIN '+ @schemadestination +'.'+  @tabledestination +'  dim_dwh '+ char(13)
				 +'ON dim_dwh.Hash_PK = dim_stg.Hash_PK'+ char(13)
				 +'WHERE dim_dwh.Hash_PK IS NULL'

	
	SET @sqlInsertLog = CONCAT(
	'INSERT INTO [prod_log].[Log_Procedure] ([ProcedureName],[TableName],[StartTime]) VALUES (''sp_Update_IncrementalImport_Dim'',''' , @tabledestination , ''', getdate())')

	SET @sql = @SQlUpdate +char(13)+@SQlInsert +char(13)+ @sqlInsertLog
	IF @Debug = 1
		PRINT(@sql)
	ELSE
		EXEC(@sql)

END



GO
