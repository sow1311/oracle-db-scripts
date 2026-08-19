CREATE TABLE [dbo].[PLANNED_ADMIT] (
    [PLANNED_ADMIT_NO]              FLOAT (53)    NOT NULL,
    [PATIENT_ID]                    FLOAT (53)    NOT NULL,
    [CONSULTANT_ID]                 VARCHAR (10)  NOT NULL,
    [BED_CLASS]                     FLOAT (53)    NULL,
    [PLANNED_ADMIT_DATE]            DATETIME2 (0) NULL,
    [STATUS]                        CHAR (1)      NOT NULL,
    [EST_DISCHARGE_DATE]            DATETIME2 (0) NULL,
    [ADMISSION_NO]                  FLOAT (53)    NULL,
    [WORK_ENTITY]                   FLOAT (53)    NULL,
    [TEAM_ID]                       FLOAT (53)    NULL,
    [AMEND_BY_USER]                 FLOAT (53)    NOT NULL,
    [AMEND_LAST_DATE]               DATETIME2 (0) NOT NULL,
    [TREATMENT_WAIT_LIST_ID]        FLOAT (53)    NOT NULL,
    [PREOP_DATE]                    DATETIME2 (0) NULL,
    [OUTCOME_CODE]                  FLOAT (53)    NULL,
    [AMEND_BY_MODULE]               VARCHAR (10)  NULL,
    [OPERATION_DATE]                DATETIME2 (0) NULL,
    [CREATED_DATE]                  DATETIME2 (0) NULL,
    [CREATED_BY_USER]               FLOAT (53)    NULL,
    [CANCELLED_DATE]                DATETIME2 (0) NULL,
    [BED_LOCATION]                  VARCHAR (15)  NULL,
    [OFFER_DATE]                    DATETIME2 (0) NULL,
    [AGREED_DATE]                   DATETIME2 (0) NULL,
    [OPERATION_MICROSESSION]        FLOAT (53)    NULL,
    [OPERATION_BOOKED_FLAG]         CHAR (1)      NULL,
    [ORIGINAL_PATIENT_ID]           FLOAT (53)    NULL,
    [OFFER_OUTCOME]                 FLOAT (53)    NULL,
    [TREATED_IND]                   CHAR (1)      NULL,
    [AGREED_FLAG]                   VARCHAR (1)   NULL,
    [BOOKING_TYPE]                  FLOAT (53)    NULL,
    [DECISION_TO_CANCEL]            DATETIME2 (0) NULL,
    [INVITATION_STAGE]              VARCHAR (1)   NULL,
    [INVITATION_DATE]               DATETIME2 (0) NULL,
    [INVITATION_RESPONSE_DATE]      DATETIME2 (0) NULL,
    [INVITATION_RESP_EXPECTED_DATE] DATETIME2 (0) NULL,
    [INVITATION_OUTCOME]            FLOAT (53)    NULL,
    [CREATED_TIMESTAMP]             DATETIME2 (6) NULL,
    [MULTI_BOOKING_ID]              FLOAT (53)    NULL,
    [ADDITIONAL_BED_CLASS]          FLOAT (53)    NULL,
    [ADDITIONAL_BED_DAYS_REQUIRED]  FLOAT (53)    NULL,
    [ADDITIONAL_BED_START_DATE]     DATETIME2 (0) NULL,
    CONSTRAINT [SYS_C0023273] PRIMARY KEY CLUSTERED ([PLANNED_ADMIT_NO] ASC)
);


GO
CREATE NONCLUSTERED INDEX [PLANNED_ADMIT_IDX1]
    ON [dbo].[PLANNED_ADMIT]([PLANNED_ADMIT_DATE] ASC);


GO
CREATE NONCLUSTERED INDEX [PLANNED_ADMIT_IDX2]
    ON [dbo].[PLANNED_ADMIT]([EST_DISCHARGE_DATE] ASC);


GO
CREATE NONCLUSTERED INDEX [PLANNED_ADMIT_IDX4]
    ON [dbo].[PLANNED_ADMIT]([ADMISSION_NO] ASC);


GO
CREATE NONCLUSTERED INDEX [PLANNED_ADMIT_IDX6]
    ON [dbo].[PLANNED_ADMIT]([STATUS] ASC, [WORK_ENTITY] ASC, [BED_CLASS] ASC)
    INCLUDE ([PLANNED_ADMIT_NO], [PLANNED_ADMIT_DATE], [PATIENT_ID], [TREATMENT_WAIT_LIST_ID]);


GO
CREATE NONCLUSTERED INDEX [PLANNED_ADMIT_IDX7]
    ON [dbo].[PLANNED_ADMIT]([OPERATION_DATE] ASC);


GO
CREATE NONCLUSTERED INDEX [PLANNED_ADMIT_IDX8]
    ON [dbo].[PLANNED_ADMIT]([MULTI_BOOKING_ID] ASC);


GO
CREATE NONCLUSTERED INDEX [XIF48PLANNED_ADMIT]
    ON [dbo].[PLANNED_ADMIT]([CONSULTANT_ID] ASC);


GO
CREATE NONCLUSTERED INDEX [XIF49PLANNED_ADMIT]
    ON [dbo].[PLANNED_ADMIT]([PATIENT_ID] ASC);


GO
CREATE NONCLUSTERED INDEX [XIF5PLANNED_ADMIT]
    ON [dbo].[PLANNED_ADMIT]([TREATMENT_WAIT_LIST_ID] ASC);


GO
/*

* Object Name: tr_oasauplanned_admit
* Description: Delete TCI linked bed reservations for patient on admission from TCI or on TCI cancellation
* Created Date: 29-APR-2024
* Author: Steeven
* Form Name: NA
* Modification History:
* Date			Description
* 
*
*/


/*

* Object Name: tr_aud_planned_admit
* Description: 
* Created Date: 31-MAY-2024
* Author: Steeven
* Form Name: NA
* Modification History:
* Date			Description
* 
*
*/

EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_IDX1', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'PLANNED_ADMIT_IDX1';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_IDX2', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'PLANNED_ADMIT_IDX2';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_IDX4', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'PLANNED_ADMIT_IDX4';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_IDX6', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'PLANNED_ADMIT_IDX6';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_IDX7', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'PLANNED_ADMIT_IDX7';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_IDX8', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'PLANNED_ADMIT_IDX8';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.XIF48PLANNED_ADMIT', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'XIF48PLANNED_ADMIT';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.XIF49PLANNED_ADMIT', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'XIF49PLANNED_ADMIT';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.XIF5PLANNED_ADMIT', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'INDEX', @level2name = N'XIF5PLANNED_ADMIT';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_NO', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'PLANNED_ADMIT_NO';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PATIENT_ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'PATIENT_ID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.CONSULTANT_ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'CONSULTANT_ID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.BED_CLASS', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'BED_CLASS';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PLANNED_ADMIT_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'PLANNED_ADMIT_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.STATUS', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'STATUS';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.EST_DISCHARGE_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'EST_DISCHARGE_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.ADMISSION_NO', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'ADMISSION_NO';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.WORK_ENTITY', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'WORK_ENTITY';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.TEAM_ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'TEAM_ID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.AMEND_BY_USER', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'AMEND_BY_USER';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.AMEND_LAST_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'AMEND_LAST_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.TREATMENT_WAIT_LIST_ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'TREATMENT_WAIT_LIST_ID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.PREOP_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'PREOP_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.OUTCOME_CODE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'OUTCOME_CODE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.AMEND_BY_MODULE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'AMEND_BY_MODULE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.OPERATION_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'OPERATION_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.CREATED_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'CREATED_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.CREATED_BY_USER', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'CREATED_BY_USER';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.CANCELLED_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'CANCELLED_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.BED_LOCATION', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'BED_LOCATION';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.OFFER_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'OFFER_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.AGREED_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'AGREED_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.OPERATION_MICROSESSION', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'OPERATION_MICROSESSION';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.OPERATION_BOOKED_FLAG', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'OPERATION_BOOKED_FLAG';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.ORIGINAL_PATIENT_ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'ORIGINAL_PATIENT_ID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.OFFER_OUTCOME', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'OFFER_OUTCOME';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.TREATED_IND', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'TREATED_IND';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.AGREED_FLAG', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'AGREED_FLAG';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.BOOKING_TYPE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'BOOKING_TYPE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.DECISION_TO_CANCEL', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'DECISION_TO_CANCEL';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.INVITATION_STAGE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'INVITATION_STAGE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.INVITATION_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'INVITATION_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.INVITATION_RESPONSE_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'INVITATION_RESPONSE_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.INVITATION_RESP_EXPECTED_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'INVITATION_RESP_EXPECTED_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.INVITATION_OUTCOME', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'INVITATION_OUTCOME';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.CREATED_TIMESTAMP', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'CREATED_TIMESTAMP';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.MULTI_BOOKING_ID', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'MULTI_BOOKING_ID';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.ADDITIONAL_BED_CLASS', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'ADDITIONAL_BED_CLASS';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.ADDITIONAL_BED_DAYS_REQUIRED', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'ADDITIONAL_BED_DAYS_REQUIRED';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.ADDITIONAL_BED_START_DATE', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'COLUMN', @level2name = N'ADDITIONAL_BED_START_DATE';


GO
EXECUTE sp_addextendedproperty @name = N'MS_SSMA_SOURCE', @value = N'OASIS.PLANNED_ADMIT.SYS_C0023273', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'PLANNED_ADMIT', @level2type = N'CONSTRAINT', @level2name = N'SYS_C0023273';

