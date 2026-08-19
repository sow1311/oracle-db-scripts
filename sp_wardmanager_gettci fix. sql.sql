/************************************************************************************                   
* Object Name: sp_wardmanager_gettci                         
* Description: Gettci list details      
* Created Date:09-08-2024                         
* Author: M Tohid                       
* Form Name:Ward Manager                          
* Modification History:                          
*  Date                    Modified By          Description   
   1/Oct/2024               M Tohid             Consultant and PatientName column fix
************************************************************************************/ 
CREATE   PROCEDURE [dbo].[sp_wardmanager_gettci]  
(   
   @p_patient_id INT= NULL,        
   @p_work_entity INT = NULL,        
   @p_hospital_id  INT = 1,      
   @p_user_id INT    
)        
AS BEGIN        
 Declare @vn_check_period INT ,        
    @vc_we_cond NVARCHAR (300),        
    @vc_select NVARCHAR(MAX),        
    @v_job_id INT        
        
 SET @vn_check_period  = dbo.get_default('CHK.WTLST.PERIOD',@p_hospital_id, NULL, NULL, NULL)        
         
 IF  @vn_check_period IS NOT NULL        
  AND @p_hospital_id  IS NOT NULL        
 BEGIN        
        
   IF @p_work_entity IS NULL        
   BEGIN        
   SET @vc_we_cond =        
     ' AND (pa.work_entity IS NULL AND we.work_entity IN (SELECT top 1 work_entity from work_entity_data order by work_entity desc)        
    OR        
    we.work_entity                 = pa.work_entity)'        
   END        
   ELSE        
   BEGIN        
   SET @vc_we_cond =        
     ' AND pa.work_entity = @p_work_entity_param        
    AND we.work_entity = pa.work_entity'        
   END        
        
   IF @p_patient_id IS NULL        
   BEGIN        
        
   SET @v_job_id = dbo.GET_JOB_ID()        

   -- Session-local temp table: avoids the cross-session data clash / lock contention that the        
   -- previous shared dbo.GTT_WARDMAN_TCI table caused under concurrent load (root cause of 0-row results)        
   IF OBJECT_ID('tempdb..#WARDMAN_TCI') IS NOT NULL DROP TABLE #WARDMAN_TCI        

   CREATE TABLE #WARDMAN_TCI        
   (        
       twl_treatment_wait_list_id FLOAT (53) NULL,        
       twl_treatment_code         FLOAT (53) NULL,        
       twl_specialty_code         FLOAT (53) NULL,        
       twl_management_code        FLOAT (53) NULL,        
       twl_consultant_id          VARCHAR (10) NULL,        
       pa_planned_admit_date      DATETIME2 (0) NULL,        
       pa_planned_admit_no        FLOAT (53) NULL,        
       pa_work_entity             FLOAT (53) NULL,        
       pa_status                  CHAR (1) NULL,        
       pm_patient_id              FLOAT (53) NULL,        
       pm_status                  CHAR (1) NULL,        
       pm_sex                     CHAR (1) NULL,        
       pm_date_of_birth           DATETIME2 (0) NULL,        
       pm_pat_family_prefix       VARCHAR (6) NULL,        
       pm_pat_name_family         VARCHAR (40) NULL,        
       pm_pat_name_1              VARCHAR (40) NULL,        
       pm_title                   FLOAT (53) NULL,        
       we_work_entity             FLOAT (53) NULL,        
       we_description             VARCHAR (80) NULL,        
       forename_sdx               CHAR (4) NULL,        
       surname_sdx                CHAR (4) NULL        
   )        
   CREATE NONCLUSTERED INDEX IX_WARDMAN_TCI_TEMP ON #WARDMAN_TCI(forename_sdx, surname_sdx, pa_planned_admit_no, pm_patient_id)        

   SET @vc_select = CONCAT('INSERT INTO #WARDMAN_TCI        
          (twl_treatment_wait_list_id        
          ,twl_treatment_code        
          ,twl_specialty_code        
          ,twl_management_code        
          ,twl_consultant_id        
          ,pa_planned_admit_date        
          ,pa_planned_admit_no        
          ,pa_work_entity        
          ,pa_status        
          ,pm_patient_id        
          ,pm_status        
          ,pm_sex        
          ,pm_date_of_birth        
          ,pm_pat_family_prefix        
          ,pm_pat_name_family        
          ,pm_pat_name_1        
          ,pm_title        
          ,we_work_entity        
          ,we_description        
          ,forename_sdx        
          ,surname_sdx        
          )        
          SELECT twl.treatment_wait_list_id        
          ,twl.treatment_code        
          ,twl.specialty_code        
          ,twl.management_code        
          ,twl.consultant_id        
          ,pa.planned_admit_date        
          ,pa.planned_admit_no        
          ,pa.work_entity        
          ,pa.status        
          ,pm.patient_id        
          ,pm.status        
          ,pm.sex        
          ,pm.date_of_birth        
          ,pm.pat_family_prefix        
          ,pm.pat_name_family        
          ,pm.pat_name_1        
          ,pm.title        
          ,we.work_entity        
          ,we.description        
          ,ISNULL(SOUNDEX(pm.pat_name_1),''~'')        
          ,ISNULL(SOUNDEX(pm.pat_name_family),''~'')        
          FROM planned_admit       pa        
           ,treatment_wait_list twl        
           ,patient_master      pm        
           ,work_entity_data       we        
          WHERE pa.status                  = ''L''        
          AND pa.planned_admit_date BETWEEN DATEADD(DAY, -@p_check_period_param, GETDATE())        
                AND DATEADD(DAY, @p_check_period_param, GETDATE())'        
          ,        
         @vc_we_cond        
          ,        
        ' AND twl.hospital_id            = @p_hospital_id_param        
          AND twl.treatment_wait_list_id = pa.treatment_wait_list_id        
          AND pm.patient_id= pa.patient_id ORDER BY pa.planned_admit_date ')        

    EXEC sp_executesql @vc_select,        
        N'@p_check_period_param INT, @p_hospital_id_param INT, @p_work_entity_param INT',        
        @p_check_period_param = @vn_check_period,        
        @p_hospital_id_param  = @p_hospital_id,        
        @p_work_entity_param  = @p_work_entity        
        
    SELECT tci.pa_planned_admit_date AS PlannedAdmitDate        
        ,cd1.description Specialty        
        ,CONCAT(sm.staff_name_family, ' ', dbo.INITCAP(sm.staff_name_1),' ', substring(sm.staff_name_2,1,1),' ',substring(sm.staff_name_3,1,1)) Consultant        
        ,tm.Treatment_Code Treatment        
        ,cd2.description Management        
        ,tci.pa_planned_admit_no PlannedAdmitNo        
        ,tci.twl_treatment_wait_list_id TreatmentWaitListId        
        ,CASE WHEN TRIM(tci.pm_pat_family_prefix) IS NULL      
					AND  TRIM(tci.pm_pat_name_family) IS NULL        
					AND  TRIM(tci.pm_pat_name_1) IS NULL        
				THEN        
					'Unknown'        
				ELSE        
					CONCAT(
						UPPER(ISNULL(tci.pm_pat_family_prefix,'') + ISNULL(tci.pm_pat_name_family, '')) ,
						', ',
						dbo.INITCAP(tci.pm_pat_name_1),
						' (', 
						dbo.INITCAP(ISNULL(cd_t.description,'Unknown')), '.' ,')')
		END PatientName       
        ,substring(dbo.user_code(273,tci.pm_status),1,80) Status        
        ,tci.pm_sex Sex        
        ,replace(Convert(varchar,tci.pm_date_of_birth,106),' ','-') AS DateOfBirth --, 'DD-Mon-YYYY HH24:MI:SS') date_of_birth        
        ,substring(dbo.get_crn(tci.pm_patient_id),1,30) AS HospitalNumber        
        ,addr.PatientAddress        
        ,tci.pm_patient_id AS PatientId        
        ,tci.pa_work_entity AS PatientWorkEntity        
        ,CASE WHEN tci.pa_work_entity IS NULL THEN NULL ELSE tci.we_work_entity END AS PatientWorkEntity        
        ,CASE WHEN tci.pa_work_entity IS NULL THEN NULL ELSE tci.we_description END AS PatientWard        
        ,tci.forename_sdx AS ForenameSDX        
        ,tci.surname_sdx AS SurnameSDX        
        ,tci.similar_name_YN AS SimilarNameYN        
        --,dbo.log_patient_view(p_patient_id      => tci.pm_patient_id        
             -- ,p_user_id         => oaslogon_package.get_user_id        
             -- ,p_datetime        => sysdate        
             -- ,p_module          => vc_amend_module        
             -- ,p_amend_by_module => vc_amend_module) audit_module --Srikanth N TFS 5799027        
      FROM (SELECT DISTINCT t1.twl_treatment_wait_list_id        
         ,t1.twl_treatment_code        
         ,t1.twl_specialty_code        
         ,t1.twl_management_code        
         ,t1.twl_consultant_id        
         ,t1.pa_planned_admit_date        
         ,t1.pa_planned_admit_no        
         ,t1.pa_work_entity        
         ,t1.pa_status        
         ,t1.pm_patient_id        
         ,t1.pm_status        
         ,t1.pm_sex        
         ,t1.pm_date_of_birth        
         ,t1.pm_pat_family_prefix        
         ,t1.pm_pat_name_family        
         ,t1.pm_pat_name_1        
         ,t1.pm_title        
         ,t1.we_work_entity        
         ,t1.we_description        
         ,t1.forename_sdx        
         ,t1.surname_sdx        
         ,CASE WHEN t1.forename_sdx <> '~' AND t1.surname_sdx <> '~'        
            AND COUNT(*) OVER (PARTITION BY t1.forename_sdx, t1.surname_sdx) > 1        
            THEN 'Y'        
            ELSE 'N'        
          END                 similar_name_YN        
       FROM #WARDMAN_TCI t1        
     ) tci        
     LEFT JOIN codes               cd_t ON tci.pm_title            = cd_t.code        
     LEFT JOIN codes               cd1 ON tci.twl_specialty_code  = cd1.code        
     LEFT JOIN codes               cd2 ON tci.twl_management_code = cd2.code        
     LEFT JOIN staff_master        sm ON tci.twl_consultant_id   = sm.staff_id        
     LEFT JOIN treatment_master    tm ON  tci.twl_treatment_code  = tm.treatment_code        
     OUTER APPLY (        
        SELECT TOP 1        
           SUBSTRING(        
              ISNULL(pc.ADDRESS_1,'') + ' ' + ISNULL(pc.ADDRESS_2,'') + ' ' +        
              ISNULL(pc.ADDRESS_3,'') + ' ' + ISNULL(pc.ADDRESS_4,'') + ' ' +        
              ISNULL(pc.POST_CODE,''), 1, 80) AS PatientAddress        
        FROM dbo.PATIENT_CONTACTS pc        
        INNER JOIN dbo.CODES c_addr ON pc.CONTACT_TYPE = c_addr.CODE AND c_addr.PROG_CODE = 1        
        WHERE pc.PATIENT_ID = tci.pm_patient_id        
        AND GETDATE() BETWEEN pc.APPLIES_START AND ISNULL(pc.APPLIES_END, GETDATE())        
        ORDER BY ISNULL(pc.MAILING_ADDRESS, 'N') DESC, ISNULL(pc.ADDRESS_TYPE, 'P') ASC        
     ) addr        
    ORDER BY tci.pa_planned_admit_date asc; 
	
			INSERT  INTO  dbo.PATIENT_VIEW_AUDIT(        
				PATIENT_ID,         
				USER_ID,         
				DATETIME_VIEWED,         
				MODULE,         
				AMEND_BY_MODULE,         
				AMEND_LAST_DATE,         
				AMEND_BY_USER,         
				JOB_ID)        
				SELECT        
				   tci.pm_patient_id ,         
				   @p_user_id,         
				   GETDATE(),         
				   '$JGETTCI',         
				   '$JGETTCI',         
				   GETDATE(),         
				   @p_user_id,         
				   @v_job_id FROM  #WARDMAN_TCI tci      
        
		END        
		ELSE         
		BEGIN        
		   SET @vc_select = CONCAT('SELECT pa.planned_admit_date AS PlannedAdmitDate,        
				  cd1.description AS Speciality,        
				  sm.staff_name_family+'' ''+ dbo.initcap(sm.staff_name_1)+'' ''+substring(sm.staff_name_2, 1, 1)+'' ''+substring(sm.staff_name_3, 1, 1) AS Consultant,        
				  tm.Treatment_code AS Treatment,        
				  cd2.description AS Management,        
				  pa.planned_admit_no AS PlannedAdmitNo,        
				  twl.treatment_wait_list_id AS TreatmentWaitListId,        
				  dbo.get_pat_name(pm.patient_id) AS PatientName,        
				  SUBSTRING(dbo.user_code(273,pm.status),1,80) AS Status,        
				  pm.sex AS Sex,        
				  pm.date_of_birth AS DateOfBirth,        
				  SUBSTRING(dbo.get_crn(pm.patient_id),1,30) HospitalNumber,        
				  SUBSTRING(dbo.get_patient_address(pm.patient_id),1,80) PatientAdress,        
				  pm.patient_id AS PatientId ,        
				  CASE WHEN pa.work_entity IS NULL THEN NULL ELSE we.work_entity END PatientWorkEntity,        
				  CASE WHEN pa.work_entity IS NULL THEN NULL ELSE we.description END PatientWard,        
				  ISNULL(SOUNDEX(pm.pat_name_1),''~'') AS ForenameSDX,        
				  ISNULL(SOUNDEX(pm.pat_name_family),''~'') AS SurnameSDX,        
				  ''Y''  AS SimilarNameYN        
			 FROM patient_master pm        
			   LEFT JOIN planned_admit pa ON pm.patient_id = pa.patient_id        
			   LEFT JOIN treatment_wait_list twl ON  twl.treatment_wait_list_id = pa.treatment_wait_list_id        
			   LEFT JOIN WORK_ENTITY_DATA we ON we.work_entity = pa.work_entity        
			   LEFT JOIN codes cd1 ON cd1.code = twl.specialty_code        
			   LEFT JOIN codes cd2 ON cd2.code = twl.management_code        
			   LEFT JOIN staff_master sm ON sm.staff_id = twl.consultant_id        
			   LEFT JOIN treatment_master tm ON tm.treatment_code = twl.treatment_code        
			 WHERE pm.patient_id = @p_patient_id_param        
			   AND         
			   twl.hospital_id = @p_hospital_id_param        
			   AND pa.status = ''L''        
			   AND pa.planned_admit_date BETWEEN DATEADD(DAY, -@p_check_period_param, GETDATE())        
					 AND DATEADD(DAY, @p_check_period_param, GETDATE())        
			  ', @vc_we_cond ,        
			  ' ORDER BY pa.planned_admit_date ')        
        
			EXEC sp_executesql @vc_select,        
				N'@p_patient_id_param INT, @p_hospital_id_param INT, @p_check_period_param INT, @p_work_entity_param INT',        
				@p_patient_id_param   = @p_patient_id,        
				@p_hospital_id_param  = @p_hospital_id,        
				@p_check_period_param = @vn_check_period,        
				@p_work_entity_param  = @p_work_entity        
        
	   END        
	 END        
	ELSE        
	BEGIN        
		select - 1        
	END        
END
