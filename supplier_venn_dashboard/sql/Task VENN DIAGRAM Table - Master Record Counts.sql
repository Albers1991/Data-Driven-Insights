create or replace task data_team.powerbi.supplier_venn_diagram_master_task
warehouse = DATA_TEAM_AD_HOC
schedule = 'USING CRON 0 2 5 * * America/Chicago'  -- 2 AM CST on the 5th of each month
as

create or replace table data_team.powerbi.supplier_venn_diagram as

with row_flags as (
    select
        filed_iso2,
        case when provider_creditsafeid_all is not null and provider_creditsafeid_all != '' then 1 else 0 end as CS,
        case when provider_equifaxid is not null and provider_equifaxid != '' then 1 else 0 end as EFX,
        case when provider_opencorporateid is not null and provider_opencorporateid != '' then 1 else 0 end as OC,
        companystatus
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS
    where changetype != 'Merged'
      and filed_iso2 is not null
)
select
    filed_iso2,
    CS,
    EFX,
    OC,
    companystatus,
    count(*) as TOTAL_RECORDS
from row_flags
group by filed_iso2, CS, EFX, OC, companystatus
order by filed_iso2, CS desc, EFX desc, OC desc;
