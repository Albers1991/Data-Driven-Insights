create or replace view DATA_TEAM.POWERBI.VW_SUPPLIER_TOTAL_INVALIDS as

select 
    file_name,
    file_date_loaded,
    sum(total_invalid) as total_invalid_count
from (
    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.V_CS_CS01V2_COMPANY_SUMMARY_VALIDATION_AGG
    where file_date_loaded > (current_date - 90)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.V_CS_CSA01V2_ADDITIONAL_INFORMATION_AGG
    where file_date_loaded > (current_date - 90)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.V_CS_CSDR01_DIRECTORS_AGG
    where file_date_loaded > (current_date - 90)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.V_CS_CSM01_CONTACT_INFORMATION_AGG
    where file_date_loaded > (current_date - 90)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.CREDITSAFE_INGESTION.V_CS_CSR01_CREDIT_SCORE_LIMIT_AGG
    where file_date_loaded > (current_date - 90)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.EQUIFAX_INGESTION.V_EFX_CFN_VALIDATION_AGG
    where file_date_loaded > (current_date - 40)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.EQUIFAX_INGESTION.V_EFX_GLOBAL_FILE_VALIDATION_AGG
    where file_date_loaded > (current_date - 40)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.EQUIFAX_INGESTION.V_EFX_MDS_TAXID_PARTITION_VALIDATION_AGG
    where file_date_loaded > (current_date - 40)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.V_OC_ADDITIONAL_IDENTIFIERS_AGG
    where file_date_loaded > (current_date - 10)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.V_OC_ALTERNATIVE_NAMES_VALIDATION_AGG
    where file_date_loaded > (current_date - 10)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.V_OC_COMPANIES_VALIDATION_AGG
    where file_date_loaded > (current_date - 10)

    union all

    select file_name, file_date_loaded, total_invalid
    from MARKAAZ_INGESTION.OPENCORPORATES_INGESTION.V_OC_NONREG_ADDRESSES_VALIDATION_AGG
    where file_date_loaded > (current_date - 10)
) sub
group by file_name, file_date_loaded;
