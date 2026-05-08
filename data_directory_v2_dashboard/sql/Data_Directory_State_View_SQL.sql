create or replace view data_team.powerbi.vw_data_directory_state as

with

-- filtered master
filtered_master as (
    select
        m.*,
        coalesce(m.primaryaddress_region, m.registeredaddress_region) as region
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS m
    where m.changetype = 'New'
      and (
           (m.filed_iso2 = 'US' and coalesce(m.primaryaddress_region, m.registeredaddress_region) in (
                'AL','AK','AZ','AR','CA','CO','CT','DE','FL','GA','HI','ID','IL','IN','IA','KS',
                'KY','LA','ME','MD','MA','MI','MN','MS','MO','MT','NE','NV','NH','NJ','NM','NY',
                'NC','ND','OH','OK','OR','PA','RI','SC','SD','TN','TX','UT','VT','VA','WA','WV','WI','WY'))
           or
           (m.filed_iso2 = 'CA' and coalesce(m.primaryaddress_region, m.registeredaddress_region) in (
                'AB','BC','MB','NB','NL','NS','ON','PE','QC','SK','NT','NU','YT'))
           or
           (m.filed_iso2 = 'US' and coalesce(m.primaryaddress_region, m.registeredaddress_region) in (
                'PR','VI','GU','MP','AS'))
      )
),

-- master aggregation
agg_master as (
    select 
        filed_iso2,
        region,
        count(*) as record_count,
        sum(case when companystatus = 'Active' then 1 else 0 end) as active_entity_record_count,
        sum(case when companystatus = 'Inactive' then 1 else 0 end) as inactive_entity_record_count,
        sum(case when risk_globalcreditriskscore is not null then 1 else 0 end) as risk_score_count,
        sum(case when primaryaddress_line1 is not null or registeredaddress_line1 is not null then 1 else 0 end) as company_address_count
    from filtered_master
    group by filed_iso2, region
),

agg_officer as (
    select 
        m.filed_iso2,
        m.region,
        count(distinct o.markaazid) as officer_linked_count,
        count(*) as officer_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_OFFICERS_ALIAS o
    join filtered_master m on o.markaazid = m.markaazid
    where o.fullname is not null
    group by m.filed_iso2, m.region
),

agg_hierarchy as (
    select 
        m.filed_iso2,
        m.region,
        count(distinct h.markaazid) as ultimate_parent_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_HIERARCHY_ALIAS h
    join filtered_master m on h.markaazid = m.markaazid
    where h.parenttypecode = 9002
      and h.parentmarkaazid != h.markaazid
    group by m.filed_iso2, m.region
),

agg_branches as (
    select 
        m.filed_iso2,
        m.region,
        count(distinct h.markaazid) as branch_record_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_HIERARCHY_ALIAS h
    join DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS master on h.parentmarkaazid = master.markaazid
    join filtered_master m on h.markaazid = m.markaazid
    where h.parenttypecode = 9000
      and h.parentmarkaazid is not null
      and h.parentmarkaazid != h.markaazid
      and upper(trim(h.companylegalname)) ilike '%' || upper(trim(master.companylegalname)) || '%'
    group by m.filed_iso2, m.region
),

efx_active as (
    select
        filed_iso2,
        region,
        markaazid
    from filtered_master
    where changetype = 'New'
      and firmographics_govermententityindicator is null
      and firmographics_foreignownedentityindicator is null
      and marketability_overallscoreindicator != 'OB'
      and risk_bankruptcyindicator is null
      and risk_outofbusinessindicator is null
      and risk_outofbusinessdate is null
      and firmographics_naicsprimary not in ('611110','813110','813410','611310')
),

cs_active as (
    select
        filed_iso2,
        region,
        markaazid
    from filtered_master
    where provider_creditsafeid is not null
      and companystatus = 'Active'
      and changetype = 'New'
),

active_union as (
    select * from efx_active
    union all
    select * from cs_active
),

agg_active as (
    select
        filed_iso2,
        region,
        count(distinct markaazid) as active_companies
    from active_union
    group by filed_iso2, region
),

efx_inactive as (
    select
        filed_iso2,
        region,
        markaazid
    from filtered_master
    where changetype = 'New'
      and firmographics_govermententityindicator is null
      and firmographics_foreignownedentityindicator is null
      and (
            marketability_overallscoreindicator = 'OB'
            or risk_bankruptcyindicator is not null
            or risk_outofbusinessindicator is not null
            or risk_outofbusinessdate is null
      )
      and firmographics_naicsprimary not in ('611110','813110','813410','611310')
),

cs_inactive as (
    select
        filed_iso2,
        region,
        markaazid
    from filtered_master
    where provider_creditsafeid is not null
      and companystatus = 'Inactive'
      and changetype = 'New'
),

inactive_union as (
    select * from efx_inactive
    union all
    select * from cs_inactive
),

agg_inactive as (
    select
        filed_iso2,
        region,
        count(distinct markaazid) as inactive_companies
    from inactive_union
    group by filed_iso2, region
),

agg_registered as (
    select filed_iso2,
           coalesce(primaryaddress_region, registeredaddress_region) as region,
            count(*) as registered_company_count
    from filtered_master
    where changetype = 'New'
      and nationalid is not null
    group by filed_iso2, coalesce(primaryaddress_region, registeredaddress_region)
),

agg_unregistered as (
    select 
        filed_iso2,
        coalesce(primaryaddress_region, registeredaddress_region) as region,
        count(*) as unregistered_company_count
    from filtered_master
    where changetype = 'New'
      and nationalid is null
    group by filed_iso2, coalesce(primaryaddress_region, registeredaddress_region)
)

select 
    coalesce(amstr.filed_iso2,'') as country_code,
    coalesce(amstr.region,'') as region,
    coalesce(iso.country_name,'') as country,
    coalesce(con.continent,'') as continent,

    case
        when amstr.filed_iso2 = 'CA' then 'Canada'
        when amstr.filed_iso2 = 'US' and amstr.region in ('PR','VI','GU','MP','AS') then 'US Territories'
        when amstr.filed_iso2 = 'US' then 'United States'
    end as type,
    
    coalesce(amstr.company_address_count,0) as company_address_count,
    coalesce(amstr.record_count,0) as record_count,
    coalesce(amstr.active_entity_record_count,0) as active_entity_record_count,
    coalesce(amstr.inactive_entity_record_count,0) as inactive_entity_record_count,
    
    coalesce(ofc.officer_count,0) as officer_count,
    coalesce(ofc.officer_linked_count,0) as company_count_with_officer_data,
    
    coalesce(brnch.branch_record_count,0) as branch_records,
    coalesce(hier.ultimate_parent_count,0) as ultimate_parent_count,
    
    coalesce(amstr.risk_score_count,0) as risk_score_count,

    coalesce(reg.registered_company_count, 0) as registered_company_count,
    coalesce(unreg.unregistered_company_count, 0) as unregistered_company_count,

    coalesce(
        case 
            when amstr.filed_iso2 = 'CA' then amstr.active_entity_record_count
            else agg_act.active_companies
        end
    ,0) - coalesce(brnch.branch_record_count,0) as active_companies,
    coalesce(
        case 
            when amstr.filed_iso2 = 'CA' then amstr.inactive_entity_record_count
            else inv.inactive_companies
        end
    ,0) as inactive_company_count

from agg_master amstr
left join agg_officer ofc 
    on amstr.filed_iso2 = ofc.filed_iso2 
    and amstr.region = ofc.region
left join agg_hierarchy hier 
    on amstr.filed_iso2 = hier.filed_iso2 
    and amstr.region = hier.region
left join agg_branches brnch 
    on amstr.filed_iso2 = brnch.filed_iso2 
    and amstr.region = brnch.region
left join agg_active agg_act
    on amstr.filed_iso2 = agg_act.filed_iso2
    and amstr.region = agg_act.region
left join agg_inactive inv
    on amstr.filed_iso2 = inv.filed_iso2
    and amstr.region = inv.region
left join agg_registered reg
    on amstr.filed_iso2 = reg.filed_iso2
    and amstr.region = reg.region
left join agg_unregistered unreg
    on amstr.filed_iso2 = unreg.filed_iso2
    and amstr.region = unreg.region
left join markaaz_ingestion.code_tables.lkp_iso iso 
    on amstr.filed_iso2 = iso.iso2
left join markaaz_ingestion.code_tables.continent con 
    on amstr.filed_iso2 = con.iso2;