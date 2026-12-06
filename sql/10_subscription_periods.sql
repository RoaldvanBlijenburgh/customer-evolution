create or replace view `customer-evolution.analytics.subscription_periods` as
select
  subscription_id,
  any_value(customer_id)                  as customer_id,
  any_value(customer_country)             as customer_country,
  min(subscription_start_date)            as start_date,
  -- latest event wins, so cancellations override the original end date
  array_agg(subscription_end_date
            order by invoice_date desc, invoice_id desc
            limit 1)[offset(0)]           as end_date
from `customer-evolution.raw.invoices`
where subscription_start_date is not null   -- fixed-term only
group by subscription_id;