create or replace view data_team.powerbi.vw_data_directory as
with agg_master as (
    select 
        filed_iso2,
        count(*) as record_count,
        sum(case when companystatus = 'Active' then 1 else 0 end) as active_entity_record_count,
        sum(case when companystatus = 'Inactive' then 1 else 0 end) as inactive_entity_record_count,
        sum(case when risk_globalcreditriskscore is not null then 1 else 0 end) as risk_score_count,
        sum(case when primaryaddress_line1 is not null or registeredaddress_line1 is not null then 1 else 0 end) as company_address_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS
    where changetype = 'New'
    group by filed_iso2
),

agg_officer as (
    select 
        filed_iso2,
        count(distinct markaazid) as officer_linked_count,
        count(*) as officer_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_OFFICERS_ALIAS
    where fullname is not null
    group by filed_iso2
),

agg_hierarchy as (
    select 
        filed_iso2,
        count(distinct markaazid) as ultimate_parent_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_HIERARCHY_ALIAS
    where parenttypecode = 9002
      and parentmarkaazid != markaazid
    group by filed_iso2
),

agg_branches as (
    select 
        h.filed_iso2,
        count(distinct h.markaazid) as branch_record_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_HIERARCHY_ALIAS h
    join DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS m
      on h.parentmarkaazid = m.markaazid
    where h.parenttypecode = 9000
      and h.parentmarkaazid is not null
      and h.parentmarkaazid != h.markaazid
      and upper(trim(h.companylegalname)) ilike '%' || upper(trim(m.companylegalname)) || '%'
    group by h.filed_iso2
),

agg_unregistered as (
    select filed_iso2,
           count(*) as unregistered_company_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS
    where changetype = 'New'
      and nationalid is null
    group by filed_iso2
),

agg_registered as (
    select filed_iso2,
           count(*) as registered_company_count
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS
    where changetype = 'New'
      and nationalid is not null
    group by filed_iso2
),

-- efx active companies using master table
efx_active as (
  select
    m.filed_iso2 as filed_iso2,
    m.markaazid
  from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS m
  where m.changetype = 'New'
    and m.firmographics_govermententityindicator is null
    and m.firmographics_foreigngoverntmententityindicator is null
    and m.marketability_overallscoreindicator != 'OB'
    and m.risk_bankruptcyindicator is null
    and m.risk_outofbusinessindicator is null
    and m.risk_outofbusinessdate is null
    and m.firmographics_naicsprimary not in ('611110','813110','813410','611310')
    and m.filed_iso2 in ('CA','US','BR','GB','FR','DE','PL','RU','NL','BE','RO','SE','UA','HU','BG','NO','CZ','CH','FI','NZ','AT','RS','SK','HR','IE','EE','LT','SI','CY','LV','BA','BY','MD','IS','LU','MK')
),

-- creditsafe active companies
cs_active as (
  select
    m.filed_iso2 as filed_iso2,
    m.markaazid
  from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS m
  where m.provider_creditsafeid is not null
    and m.companystatus = 'Active'
    and m.changetype = 'New'
    and m.filed_iso2 in ('JP','KH','MY','TH','MM','LA','VN','IT')
),

-- union the active records
active_union as (
  select * from efx_active
  union all
  select * from cs_active
),

-- aggregate active companies
agg_active as (
  select
    filed_iso2,
    count(distinct markaazid) as active_companies
  from active_union
  group by filed_iso2
),

--efx inactive companies
efx_inactive as (
    select
        filed_iso2,
        markaazid
    from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS
    where changetype = 'New'
      and FIRMOGRAPHICS_GOVERMENTENTITYINDICATOR is null
      and FIRMOGRAPHICS_FOREIGNGOVERNTMENTENTITYINDICATOR is null
      and (
            MARKETABILITY_OVERALLSCOREINDICATOR = 'OB'
            or RISK_BANKRUPTCYINDICATOR is not null
            or RISK_OUTOFBUSINESSINDICATOR is not null
            or RISK_OUTOFBUSINESSDATE is not null
      )
      and FIRMOGRAPHICS_NAICSPRIMARY not in ('611110','813110','813410','611310')
      and filed_iso2 in ('CA', 'US', 'BR', 'GB', 'FR', 'DE', 'PL', 'IT', 'RU', 'NL', 'BE', 'RO', 'SE', 'UA', 'HU', 'BG', 'NO', 'CZ', 'CH', 'FI', 'NZ', 'AT', 'RS', 'SK', 'HR', 'IE', 'EE', 'LT', 'SI', 'CY', 'LV', 'BA', 'BY', 'MD', 'IS', 'LU', 'MK')
),

-- creditsafe inactive companies
cs_inactive as (
  select
    m.filed_iso2 as filed_iso2,
    m.markaazid
  from DATA_TEAM.POWERBI.MERGE_PROSPECTING_MASTER_ALIAS m
  where m.provider_creditsafeid is not null
    and m.companystatus = 'Inactive'
    and m.changetype = 'New'
    and m.filed_iso2 in ('JP','KH','MY','TH','MM','LA','VN')
),

-- union the inactive records
inactive_union as (
  select * from efx_inactive
  union all
  select * from cs_inactive
),

-- aggregate inactive companies
agg_inactive as (
  select
    filed_iso2,
    count(distinct markaazid) as inactive_companies
  from inactive_union
  group by filed_iso2
)

select 
    amstr.filed_iso2 as country_code,
    iso.country_name as country,
    con.continent as continent,

    -- Company Address Count Override
    case amstr.filed_iso2
        when 'CN' then 48937092
        when 'ES' then 3391550
        when 'VN' then 1139331
        when 'PT' then 871142
        when 'TH' then 459588
        when 'MY' then 569858
        when 'LA' then 49875
        when 'KH' then 43683
        else coalesce(amstr.company_address_count, 0)
    end as company_address_count,

    --Business Entities Override
    case amstr.filed_iso2
        when 'CN' then 68281832
        when 'ES' then 6266515
        when 'VN' then 1603030
        when 'PT' then 900783
        when 'TH' then 1021947
        when 'MY' then 600341
        when 'LA' then 183542
        when 'KH' then 64171
        else coalesce(amstr.record_count, 0)
    end as record_count,

    -- Active Entities Record Count Override
    case amstr.filed_iso2
        when 'CN' then 54009201
        when 'ES' then 3511380
        when 'VN' then 1213001
        when 'PT' then 873960
        when 'TH' then 823019
        when 'MY' then 572456
        when 'LA' then 182897
        when 'KH' then 59564
        else coalesce(amstr.active_entity_record_count, 0)
    end as active_entity_record_count,

    -- Inactive Entities Record Count Override
    case amstr.filed_iso2
        when 'CN' then 14272631
        when 'ES' then 2755135
        when 'VN' then 390029
        when 'PT' then 26923
        when 'TH' then 198928
        when 'MY' then 27785
        when 'LA' then 645
        when 'KH' then 4607
        else coalesce(amstr.inactive_entity_record_count, 0)
    end as inactive_entity_record_count,

    -- Officer Count Override
    case amstr.filed_iso2
        when 'CN' then 207422676
        when 'ES' then 0
        when 'VN' then 1213001
        when 'PT' then 119026
        when 'TH' then 1419566
        when 'MY' then 2609511
        when 'LA' then 182897
        when 'KH' then 86473
        else coalesce(ofc.officer_count, 0)
    end as officer_count,

    -- Officer Linked Count Override
    case amstr.filed_iso2
        when 'CN' then 60914679
        when 'ES' then 0
        when 'VN' then 1035799
        when 'PT' then 61734
        when 'TH' then 823019
        when 'MY' then 572456
        when 'LA' then 21990
        when 'KH' then 59564
        else coalesce(ofc.officer_linked_count, 0)
    end as company_count_with_officer_data,

    -- Branch Records Override
    case amstr.filed_iso2
        when 'FR' then 13714820
        when 'BR' then 9313532
        else coalesce(brnch.branch_record_count, 0)
    end as branch_records,

    -- Ultimate Parent Count
    coalesce(hier.ultimate_parent_count, 0) as ultimate_parent_count,

    -- Risk Score Count
    coalesce(amstr.risk_score_count, 0) as risk_score_count,

    -- Active Companies Override
        case amstr.filed_iso2
            when 'CN' then 54009201
            when 'ES' then 3511380
            when 'VN' then 1213001
            when 'PT' then 873960
            when 'TH' then 823019
            when 'MY' then 572456
            when 'LA' then 182897
            when 'KH' then 59564
            else coalesce(
                case 
                    when amstr.filed_iso2 in (
                        'CA','US','BR','GB','FR','DE','PL','IT','RU','NL','BE','RO','SE','UA','HU','BG','NO','CZ','CH','FI','NZ','AT','RS','SK','HR','IE','EE','LT','SI','CY','LV','BA','BY','MD','IS','LU','MK',
                        'JP','KH','MY','TH','MM','LA','VN'
                    ) then act.active_companies
                    else amstr.active_entity_record_count
                end, 0
            ) - coalesce(brnch.branch_record_count, 0)
        end as active_companies,

    -- Inactive Companies Override
        case amstr.filed_iso2
            when 'CN' then 14272631
            when 'ES' then 2755135
            when 'VN' then 390029
            when 'PT' then 26923
            when 'TH' then 198928
            when 'MY' then 27785
            when 'LA' then 645
            when 'KH' then 4607
            else coalesce(
                case 
                    when amstr.filed_iso2 in (
                        'CA','US','BR','GB','FR','DE','PL','IT','RU','NL','BE','RO','SE','UA','HU','BG','NO','CZ','CH','FI','NZ','AT','RS','SK','HR','IE','EE','LT','SI','CY','LV','BA','BY','MD','IS','LU','MK',
                        'JP','KH','MY','TH','MM','LA','VN'
                    ) then inv.inactive_companies
                    else amstr.inactive_entity_record_count
                end, 0
            )
        end as inactive_companies,

    -- Registered Company Count Overrides
    case amstr.filed_iso2
        -- Countries with 100% registered businesses
        when 'FR' then coalesce(amstr.record_count, 0)
        when 'BE' then coalesce(amstr.record_count, 0)
        when 'NL' then coalesce(amstr.record_count, 0)

        else coalesce(reg.registered_company_count, 0)
    end as registered_company_count,


    -- Unregistered Company Count Overrides
    case amstr.filed_iso2
        -- Countries with 100% Registered Businesses
        when 'FR' then 0
        when 'BE' then 0
        when 'NL' then 0
        -- OC Only Countries
        when 'HK' then 0
        when 'IN' then 0
        when 'IR' then 0
        when 'SG' then 0
        when 'ZA' then 0
        when 'PA' then 0
        when 'IL' then 0
        when 'DO' then 0
        when 'UG' then 0
        when 'PR' then 0
        when 'BS' then 0
        when 'TN' then 0
        when 'IM' then 0
        when 'BO' then 0
        when 'BZ' then 0
        when 'CW' then 0
        when 'MU' then 0
        when 'PK' then 0
        when 'RE' then 0
        when 'MQ' then 0
        when 'GI' then 0
        when 'TZ' then 0
        when 'GP' then 0
        when 'JM' then 0
        when 'BD' then 0
        when 'GG' then 0
        when 'MM' then 0
        when 'BW' then 0
        when 'BB' then 0
        when 'AW' then 0
        when 'AL' then 0
        when 'TJ' then 0
        when 'GF' then 0
        when 'MF' then 0
        when 'YT' then 0
        when 'GL' then 0
        when 'BL' then 0
        when 'VU' then 0
        when 'TO' then 0
        when 'PM' then 0
        -- CS and OC Records
        --when 'KH' then 20741
        --when 'MM' then 126794
        --when 'MY' then 71450
        --when 'TH' then 325716
        --when 'VN' then 1728772
        else coalesce(unreg.unregistered_company_count, 0)
    end as unregistered_company_count

from agg_master amstr
left join agg_officer ofc 
    on amstr.filed_iso2 = ofc.filed_iso2
left join agg_hierarchy hier 
    on amstr.filed_iso2 = hier.filed_iso2
left join agg_branches brnch 
    on amstr.filed_iso2 = brnch.filed_iso2
left join agg_unregistered unreg
    on amstr.filed_iso2 = unreg.filed_iso2
left join agg_registered reg
    on amstr.filed_iso2 = reg.filed_iso2
left join agg_active act
    on amstr.filed_iso2 = act.filed_iso2
left join agg_inactive inv
    on amstr.filed_iso2 = inv.filed_iso2
left join markaaz_ingestion.code_tables.lkp_iso iso 
    on amstr.filed_iso2 = iso.iso2
left join markaaz_ingestion.code_tables.continent con 
    on amstr.filed_iso2 = con.iso2;
