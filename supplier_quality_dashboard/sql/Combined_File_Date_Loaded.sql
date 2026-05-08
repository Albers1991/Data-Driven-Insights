create or replace view MARKAAZ_INGESTION.POWERBI.VW_SUPPLIER_FILES (
    FILE_NAME,
    FILE_DATE_LOADED,
    TABLE_NAME,
    RECORD_COUNT,
    SUPPLIER_CODE
) as

select 
    file_name, 
    file_date_loaded,
    'CS_CS01V2_COMPANY_SUMMARY' as table_name, 
    count(*) as record_count, 
    'CS' as supplier_code
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CS01V2_COMPANY_SUMMARY
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_CS01_COMPANY_SUMMARY', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CS01_COMPANY_SUMMARY
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_CSA01V2_ADDITIONAL_INFORMATION', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSA01V2_ADDITIONAL_INFORMATION
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_CSA01_ADDITIONAL_INFORMATION', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSA01_ADDITIONAL_INFORMATION
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_CSDR01_DIRECTORS', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSDR01_DIRECTORS
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_CSM01_CONTACT_INFORMATION', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSM01_CONTACT_INFORMATION
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_CSR01_CREDIT_SCORE_LIMIT', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSR01_CREDIT_SCORE_LIMIT
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_CSKF01_KEY_FINANCIALS', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSKF01_KEY_FINANCIALS
group by file_name, file_date_loaded

-- ✅ NEW TABLES START HERE

union all

select
    file_name,
    file_date_loaded,
    'CS_CSDR01_AB_DIRECTORS',
    count(*),
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSDR01_AB
group by file_name, file_date_loaded

union all

select
    file_name,
    file_date_loaded,
    'CS_CSR01_AB_CREDIT_SCORE',
    count(*),
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_CSR01_AB
group by file_name, file_date_loaded

-- ✅ EXISTING NON-CS TABLES CONTINUE

union all

select 
    file_name, 
    file_date_loaded,
    'EFX_CFN_PARTITION' as table_name, 
    count(*) as record_count, 
    'EFX' as supplier_code
from MARKAAZ_INGESTION.EQUIFAX_INGESTION.EFX_CFN_PARTITION
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'EFX_GLOBAL_FILE_PARTITION', 
    count(*), 
    'EFX'
from MARKAAZ_INGESTION.EQUIFAX_INGESTION.EFX_GLOBAL_FILE_PARTITION
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'EFX_MDS_TAXID_PARTITION', 
    count(*), 
    'EFX'
from MARKAAZ_INGESTION.EQUIFAX_INGESTION.EFX_MDS_TAXID_PARTITION
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'OC_ADDITIONAL_IDENTIFIERS' as table_name, 
    count(*) as record_count, 
    'OC' as supplier_code
from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.OC_ADDITIONAL_IDENTIFIERS
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'OC_ALTERNATIVE_NAMES', 
    count(*), 
    'OC'
from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.OC_ALTERNATIVE_NAMES
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'OC_COMPANIES', 
    count(*), 
    'OC'
from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.OC_COMPANIES
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'OC_NONREG_ADDRESSES', 
    count(*), 
    'OC'
from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.OC_NONREG_ADDRESSES
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'OC_OFFICERS', 
    count(*), 
    'OC'
from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.OC_OFFICERS
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_GRP_GLOBAL_GROUP_STRUCTURE', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_GRP_GLOBAL_GROUP_STRUCTURE
group by file_name, file_date_loaded

union all

select 
    file_name, 
    file_date_loaded,
    'CS_GRP_NON_GLOBAL_STRUCTURE', 
    count(*), 
    'CS'
from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.CS_GRP_NON_GLOBAL_STRUCTURE
group by file_name, file_date_loaded;