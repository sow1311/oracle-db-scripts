USE [PASCGZDB]
GO
/****** Object:  StoredProcedure [dbo].[sp_get_patient_details]    Script Date: 1/20/26 11:35:19 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/*
* Object Name: [dbo].[sp_get_patient_details]
* Description: Get Patient Details
* Created Date: 24-JUL-2023
* Author: Steeven
* Form Name: PAT1000
* Modification History:
* Date			ModifiedBy		Description
* 23-JUL-2024	Steeven			Added Staff Details
* 26-JUL-2024	Hamzath			Added Logic for Merged and Master Flags
* 29-JUL-2024	Steeven			Updated Staff Details section to populate staff name, CCG, CCG SHA
* 02-AUG-2024	Steeven			Updated the logic in Staff Section to show multiple Staff Names
* 02-AUG-2024	Srinivasu S		Updated the logic in Addresses section to show permanent and temporary address single time
								and ORDER BY clause added in Admission Details section.
* 06-AUG-2024	Steeven			Updated the logic for status field to reflect the correct value for Decease patient
* 08-AUG-2024	Steeven			Reverted the change done for Status field.
* 16-AUG-2024	Steeven			Added logic for Alias Flag.
* 29-AUG-2024	Steeven			Added StaffId Column, fixed casenote raised flag isse fixed
* 03-OCT-2024	Steeven			GP Active Flag issue fix 
* 07-OCT-2024	Steeven			Added order by caluse for RTTP Details section 
* 18-OCT-2024	Steeven			Modified the Include Date parmater in get_casenote_details function from NULL to 'Y' - 8825059
* 19-MAR-2025	Steeven			8899533 - Issue Fix for Folder Icon
* 22-May-2025	Subhradeep		Sending New Patient_id In the response
* 17-Sep-2025	Steeven			BugFix: 9160777 - Handled NULLs for GP Name Field.
* 06-Oct-2025	Parvesh			Sending extra field for pathway records
*/
ALTER PROCEDURE [dbo].[sp_get_patient_details]      
(    
	@patient_id int,
	@hospital_id_global int, 
	@work_entity int
)    
AS     
BEGIN    
	DECLARE    
		@perm_dor varchar(100) ,     
		@perm_ccg varchar(100) ,    
		@temp_dor varchar(100) ,     
		@temp_ccg varchar(100) ,    
		@cnt_dor varchar(100) ,     
		@cnt_ccg varchar(100) ,    
		@gp_ccg varchar(100),    
		@ccgsha varchar(100),     
		@hospital_id int,     
		@pathwayid varchar(20),     
		@pathwaycode varchar(20),    
		@Hosp#       varchar(20),    
		@casenoteflag  char(1),    
		@mailaddress  char(10),    
		@contractaddress char(10),  
		@staff_id varchar(10),
		@v_patient_ids_id int
 
	EXECUTE dbo.get_pathwayid_code @patient_id, @pathwayid OUTPUT, @pathwaycode OUTPUT 
	
	IF EXISTS (SELECT 1 FROM patient_ids WHERE patient_id = @patient_id AND id_type_code = 
											(SELECT registration_id_type_code FROM work_entity_data WHERE work_entity = @work_entity))

		SET @v_patient_ids_id = (SELECT TOP 1 patient_ids_id FROM patient_ids where patient_id = @patient_id AND id_type_code = 
									(SELECT registration_id_type_code FROM work_entity_data WHERE work_entity = @work_entity)
										ORDER BY main_id_flag DESC, volume_seq DESC)
	ELSE 
		SET @v_patient_ids_id = (SELECT TOP 1 patient_ids_id FROM dbo.patient_ids WHERE patient_id=@patient_id AND id_type_code = 10114
										ORDER BY main_id_flag DESC, volume_seq DESC)
   
	--SELECT @Hosp# = dbo.get_casenote_details((SELECT patient_ids_id FROM dbo.patient_ids WHERE patient_id=@patient_id AND casenote_raised_flag = 'Y'), 'IDNUMBER+LOCN',getdate(),'NORMAL', NULL)    
	--SELECT @Hosp# = dbo.get_casenote_details((SELECT TOP 1 patient_ids_id FROM dbo.patient_ids WHERE patient_id=@patient_id AND id_type_code = 10114 order by main_id_flag desc, volume_seq desc), 'IDNUMBER+LOCN',getdate(),'NORMAL', 'Y')    
	SELECT @Hosp# = dbo.get_casenote_details(@v_patient_ids_id, 'IDNUMBER+LOCN',getdate(),'NORMAL', 'Y')    
    
	IF (@Hosp# IS NULL)  
		SET @casenoteflag = NULL
	ELSE     
		--SET @casenoteflag = (SELECT TOP 1 casenote_raised_flag FROM patient_ids WHERE patient_id=@patient_id AND ID_number in (SELECT TOP 1 value FROM  string_split(@Hosp#,'[')) AND id_type_code = 10114 order by main_id_flag desc, volume_seq desc)    
		SET @casenoteflag = (SELECT casenote_raised_flag FROM patient_ids WHERE patient_ids_id=@v_patient_ids_id)
	--END    
	--ELSE    
	--BEGIN    
	--	SELECT  @casenoteflag='N'    
	--END    
    

	SELECT    
		cd_status.description AS Status,     
		cd_n.description AS Nationality ,     
		--dbo.get_casenote_details((SELECT patient_ids_id FROM dbo.patient_ids WHERE patient_id=pm.patient_id AND casenote_raised_flag = 'Y'), 'IDNUMBER+LOCN',getdate(),'NORMAL', NULL) AS HospitalCaseNotesLoc,     
		--dbo.get_casenote_details((SELECT TOP 1 patient_ids_id FROM dbo.patient_ids WHERE patient_id=@patient_id AND id_type_code = 10114 ORDER BY main_id_flag DESC, volume_seq desc), 'IDNUMBER+LOCN',GETDATE(),'NORMAL', 'Y') AS HospitalCaseNotesLoc,     
		dbo.get_casenote_details(@v_patient_ids_id, 'IDNUMBER+LOCN',GETDATE(),'NORMAL', 'Y') AS HospitalCaseNotesLoc,     
		@pathwaycode AS PathwayCode,    
		@pathwayid AS PathwayId,     
		dbo.get_formated_nhs_number(pm.patient_id, dbo.get_default('IDNUMBERRETURNED', @hospital_id_global, DEFAULT, DEFAULT, DEFAULT)) AS NHSNumber, 
		dbo.user_code(9, dbo.get_default('IDNUMBERRETURNED', @hospital_id_global, DEFAULT, DEFAULT, DEFAULT)) AS IDNumberLabel,
		(SELECT TOP 1 ACTIVE_FLAG FROM PATIENT_PREGNANCY_MASTER WHERE patient_id=@patient_id) AS MaternityFlag,    
		@casenoteflag AS CaseNoteFlag,    
		Pm.SEX AS Gender , 
		CASE WHEN ISNULL(dbo.GET_DEPARTMENT_IDS_ID(@work_entity, @patient_id), dbo.GET_REGISTRATION_IDS_ID(@work_entity, @patient_id))  !=  
		dbo.GET_REGISTRATION_IDS_ID(@work_entity, @patient_id) THEN dbo.GET_DEPARTMENT_IDS_ID(@work_entity, @patient_id) ELSE dbo.GET_REGISTRATION_IDS_ID(@work_entity, @patient_id)  END AS PatientIdsId,
		IIF(EXISTS(	SELECT 1 
					FROM patient_master a
					JOIN patient_master b 
					ON a.new_patient_id = b.patient_id					
					WHERE a.patient_id = @patient_id), 1, 0) AS MergedFlag,
		IIF(EXISTS(	SELECT 1
					FROM patient_master 
					WHERE new_patient_id = @patient_id), 1, 0) AS MasterFlag,
		IIF(EXISTS(	SELECT 1
					FROM patient_names
					WHERE patient_id = @patient_id
					AND active_flag = 'Y'
					GROUP BY patient_id
					HAVING count(*) > 1), 1, 0) AS AliasFlag,
		IIF(EXISTS(	SELECT 1
					FROM   check_list_master        chk
						  ,check_list_answer_master ans
					WHERE  chk.check_list_category = 'P'
					AND    chk.check_list_type = ans.check_list_type
					AND    ans.context_key = CAST(@patient_id AS VARCHAR)), 1, 0) AS DatasetFlag
		,pm.NEW_PATIENT_ID as NewPatientId
	FROM 	dbo.patient_master AS pm LEFT OUTER JOIN dbo.codes AS cd_status on pm.status = cd_status.user_code     
	LEFT OUTER JOIN dbo.codes cd_n ON cd_n.code=pm.nationality_code    
	WHERE cd_status.code_type=273     
	AND pm.patient_id = @patient_id 
	
    
	/* Start: Addresses */    
	SELECT     
	address_type AS AddressType,    
	address_1 AS Line1,     
	address_2 AS Line2,     
	address_3 AS Line3,     
	address_4 AS Line4,    
	post_code AS Postcode,    
	cd.description AS Country,     
	dbo.get_patient_telecomms(@patient_id,'HTEL', NULL) AS Home,    
	PERMISSION_TO_PHONE_FLAG AS PermissionToPhone,     
	PERMISSION_TO_LEAVE_MSGS AS PermissionToLeaveMessage,     
	PERMISSION_TO_CONTACT_FLAG AS PermissionToContact,     
	cd_moc.description AS MethodOfCommunication,    
	ISNULL(MAILING_ADDRESS,'N') AS MailingAddressIndicator,    
	ISNULL(CONTRACT_FLAG,'N')   AS ContractAddressIndicator     
	FROM dbo.patient_contacts pc 
	LEFT OUTER JOIN dbo.codes cd ON pc.country_code = cd.code    
	LEFT OUTER JOIN dbo.patient_master pm on pm.patient_id=pc.patient_id     
	LEFT OUTER JOIN dbo.codes cd_moc on pm.preferred_communication_code = cd_moc.code    
	WHERE pc.patient_id = @patient_id    
		 AND contact_type IN    
		   (SELECT code    
			FROM dbo.codes    
			WHERE prog_code = 1    
			AND code_type = 18)
			AND ((pc.address_type='P' 
			AND pc.PATIENT_CONTACT_ID IN(SELECT TOP 1 PATIENT_CONTACT_ID FROM PATIENT_CONTACTS 
			WHERE PATIENT_ID = PC.PATIENT_ID AND ADDRESS_TYPE=PC.ADDRESS_TYPE
			AND contact_type IN (SELECT code FROM dbo.codes WHERE prog_code = 1 AND code_type = 18) AND APPLIES_END IS NULL)) 
			OR (pc.address_type='C' 
			AND pc.PATIENT_CONTACT_ID IN(SELECT TOP 1 PATIENT_CONTACT_ID FROM PATIENT_CONTACTS 
			WHERE PATIENT_ID = PC.PATIENT_ID AND ADDRESS_TYPE=PC.ADDRESS_TYPE
			AND contact_type IN (SELECT code FROM dbo.codes WHERE prog_code = 1 AND code_type = 18) ORDER BY ISNULL(APPLIES_END,'') DESC)))
	ORDER BY pc.address_type DESC
    
	/* End: Addresses */    
    
    
    
	/* Start: Contacts Tab */    
    
	--Contacts dor, ccg    
	EXECUTE dbo.get_address_codes @patient_id, 'P', @cnt_dor OUTPUT, @cnt_ccg OUTPUT    
    	
	SELECT    
		SUBSTRING(ISNULL(UPPER(name_family),'')+', ' + ISNULL(dbo.sql_Initcap(dbo.get_code(title)),'')    
		   +' '+ISNULL(dbo.Sql_Initcap(name_1),'')    
		   +' '+ISNULL(SUBSTRING(name_2,1,1),'')    
		   +' '+ISNULL(SUBSTRING(name_3,1,1),'')    
		   +'['+ISNULL(SUBSTRING(dbo.get_description_using_code(RELATIONSHIP),1,20),'')+']',1,80) AS Relationship,    
		address_1 AS Line1,     
		address_2 AS Line2,     
		address_3 AS Line3,    
		address_4 AS Line4,    
		post_code AS Postcode,     
		cd.description AS Country,    
		phone_1 AS Home, @cnt_dor AS DOR, @cnt_ccg AS CCG,    
		ISNULL(MAILING_ADDRESS,'N') AS MailingAddressIndicator,    
		ISNULL(CONTRACT_FLAG,'N')   AS ContractAddressIndicator,
		APPLIES_START AS AppliesStart
	FROM dbo.patient_contacts pc 
	LEFT OUTER JOIN dbo.codes cd ON pc.country_code = cd.code    
	LEFT OUTER JOIN dbo.codes rl ON rl.code = pc.relationship   
	WHERE contact_type IN    
				  (SELECT code    
				   FROM dbo.codes    
				   WHERE isnull(prog_code,0) != 1  --user_code='NK'    
					 AND code_type = 18)    
	AND patient_id = @patient_id
	ORDER BY isnull(pc.applies_end,'4000-01-01') desc, isnull(rl.prog_code,0) desc, pc.applies_start desc;
	    
	/* End: Contacts Tab */    
    

	--perm dor, ccg    
	EXECUTE dbo.get_address_codes @patient_id, 'P', @perm_dor OUTPUT, @perm_ccg OUTPUT    
	--Temp dor, ccg    
	EXECUTE dbo.get_address_codes @patient_id, 'C', @temp_dor OUTPUT, @temp_ccg OUTPUT    
		
		
	SELECT  @perm_dor AS PERMDOR,@temp_dor AS TEMPDOR,@perm_ccg AS PERMCCG, @temp_ccg AS TEMPCCG    
		
	EXECUTE dbo.sp_get_ccg_sha @patient_id, @gp_ccg OUTPUT, @ccgsha OUTPUT    
	--Select @gp_ccg AS GP_CCG, @ccgsha AS CCGSHA    
		
	/* Start: GP Tab */    
	SELECT     
	ISNULL(g.gp_name_family, '') + ' ' + ISNULL(g.gp_name_1, '') AS GP,    
	gp.practice_name AS Practice,    
	gp.address_1 AS Line1,    
	gp.address_2 AS Line2,    
	gp.address_3 AS Line3,    
	gp.post_code AS PostCode,    
	gp.telephone_no AS Phone,    
	gp.practice_id AS PracticeID,    
	g.email_address AS Email,    
	g.phone_1 AS Phone1,    
	g.phone_2 AS Phone2,    
	g.phone_3 AS Phone3,    
	g.phone_4 AS Phone4,    
	g.phone_5 AS Phone5,    
	g.phone_6 AS Phone6,    
	g.phone_7 AS Phone7,    
	g.phone_8 AS Phone8,    
	@gp_ccg AS CCG,@ccgsha AS CCGSHA,    
	SUBSTRING (dbo.user_code (242, g.gp_type), 1, 80)  AS Type,    
	p.GP_ID   AS GPId,    
	gp.GP_PRACTICE_CODE As PracticeCode,    
	gp.PRACTICE_TYPE AS RecordType,    
	g.STAFF_ID AS StaffId , 
	(SELECT ISNULL(
		(SELECT TOP 1 active_flag
			FROM   gp_prac_link gpl
			WHERE  gpl.gp_id=p.GP_ID
			AND    gpl.practice_id=gp.practice_id 
			AND    CAST(GETDATE() AS DATE) BETWEEN CAST(ISNULL(gpl.applies_start,DATEADD(DAY, -1, GETDATE())) AS DATE) AND CAST(ISNULL(gpl.applies_end, DATEADD(DAY, 1, GETDATE())) AS DATE)
			AND    active_flag = 'Y'), 
		'N')
		) AS GpActiveFlag
	FROM    
	dbo.patient_master p,    
	dbo.gp_master g,    
	dbo.gp_practice_master gp    
	WHERE p.gp_id=g.gp_id    
	AND p.practice_id=gp.practice_id    
	AND p.patient_id = @patient_id    
		
		
		
	/* End: GP Tab */    
		
	/* Start: Admission Details */    
	SELECT @hospital_id = hospital_id FROM dbo.patient_ad WHERE patient_id = @patient_id    
		
	SELECT a.description AS Ward    
	,b.description AS Room    
	,c.bed_location AS Bed    
	,c.start_date AS DateInLocation    
	,dbo.get_hospital_desc(@hospital_id) AS HospitalName    
	,pad.ADMISSION_NO  AS AdmisssionID  
	,admit_date AS AdmissionDatesFrom     
	,PHYSICAL_DISCHARGE_DATE AS AdmissionDatesTo     
	,cd.description AS DischargedTo    
	,ri.inst_name AS Location    
	,s.full_name_cui AS LastConsultant     
	,spec.description AS Specialty     
	FROM   dbo.work_entity_view a    
	INNER JOIN dbo.bed_details c on a.work_entity = c.work_entity    
	LEFT OUTER JOIN dbo.room_master b on  c.room_no = b.room_no    
	LEFT OUTER JOIN dbo.patient_ad pad on pad.admission_no = c.admission_no    
	LEFT OUTER JOIN dbo.codes cd on cd.code = pad.discharge_to    
	LEFT OUTER JOIN dbo.referral_institutions ri on ri.institution_id = pad.discharge_location    
	LEFT OUTER JOIN dbo.patient_care_episodes care on care.care_episode_id = c.care_episode_id    
	LEFT OUTER JOIN dbo.staff_details_view s on s.staff_id = care.consultant_code    
	LEFT OUTER JOIN dbo.codes spec on spec.code = care.specialty_code    
	WHERE pad.patient_id = @patient_id    
	AND c.current_record IN ('D', 'Y')
	ORDER BY pad.ADMIT_DATE DESC;     
		
		
	/* End: Admission Details */    
		
		
	/* Start : PathwayID Details */    
		
	SELECT 
	rttp.pathway_id AS PathwayID
	,rttp.pathway_start_date AS StartDate     
	,rttp.Description AS Description 
	,dbo.get_code(rttp.pathway_coded_desc_code) AS CodedDescription 
	,rttp.PATHWAY_SPECIALTY AS Speciality     
	,rttp.PATHWAY_END_DATE AS EndDate
	,dbo.get_code(rttp.PATHWAY_STATUS) AS PathwayStatus
	FROM   referral_to_treat_pathways rttp         
	WHERE  rttp.patient_id = @patient_id    
	/*AND    rttp.pathway_start_date =      
	(SELECT max(rttp1.pathway_start_date)    
	FROM  appointment_referrals ar,    
	referral_to_treat_pathways rttp1    
	WHERE ar.patient_id = rttp1.patient_id    
	AND ar.referral_to_treat_pathway_id  = rttp1.referral_to_treat_pathway_id    
	AND rttp1.patient_id = @patient_id ); */ 	
	ORDER BY rttp.pathway_start_date
		
	 /* End : Pathway ID Details */    
	 
	
	/* Start: Staff Details */
	
	SET @staff_id = 
		(SELECT top 1 SM.staff_id
			FROM dbo.PATIENT_STAFF_LINKS  AS PSL, dbo.STAFF_MASTER  AS SM
			WHERE 
			PSL.STAFF_ID = SM.STAFF_ID AND 
			PSL.PATIENT_ID = @patient_id AND 
			CAST(SYSDATETIME() AS DATE) BETWEEN CAST(ISNULL(PSL.APPLIES_START, SYSDATETIME()) AS DATE) AND CAST(ISNULL(DATEADD(D, 1, PSL.APPLIES_END), SYSDATETIME()) AS DATE)
			ORDER BY psl.applies_start DESC ) 
	
	SELECT 
		s.StaffId,
		s.StaffName, 
		c.Line1, 
		c.Line2, 
		c.Line3, 
		c.PostCode, 
		c.Phone1, 
		c.Phone2, 
		c.Phone3, 
		@gp_ccg AS CCG,
		@ccgsha AS CCGSHA
	FROM 
    (SELECT 
        StaffId, 
        SUBSTRING(dbo.oasis_package_get_staff_name(StaffId), 1, 80) AS StaffName
		FROM (
		SELECT SM.staff_id StaffId
			FROM dbo.PATIENT_STAFF_LINKS  AS PSL, dbo.STAFF_MASTER  AS SM
			WHERE 
			PSL.STAFF_ID = SM.STAFF_ID AND 
			PSL.PATIENT_ID = @patient_id AND 
			CAST(SYSDATETIME() AS DATE) BETWEEN CAST(ISNULL(PSL.APPLIES_START, SYSDATETIME()) AS DATE) AND 
			CAST(ISNULL(DATEADD(D, 1, PSL.APPLIES_END), SYSDATETIME()) AS DATE)) a
    ) s
	LEFT OUTER JOIN 
    (SELECT 
        @staff_id AS StaffId,
        address_1 AS Line1,
        address_2 AS Line2,
        address_3 AS Line3,
        post_code AS PostCode,
        phone_1 AS Phone1,
        phone_2 AS Phone2,
        phone_3 AS Phone3
    FROM 
        staff_contacts t1
    JOIN 
        codes t2 ON t1.contact_type = t2.code
    WHERE 
        t1.staff_id = @staff_id
        AND t2.prog_code = 1                                           
        AND CAST(GETDATE() AS DATE) BETWEEN CAST(t1.applies_start AS DATE) AND CAST(ISNULL(t1.applies_end, GETDATE()) AS DATE)
    ) c
	ON 
    s.StaffId = c.StaffId
	
	/* End: Staff Details*/  
 
END
