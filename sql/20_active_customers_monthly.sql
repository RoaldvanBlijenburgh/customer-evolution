create or replace view `customer-evolution.analytics.active_customers_monthly` as
with months as (
  select month
  from unnest(generate_date_array('2022-01-01', current_date(), interval 1 month)) as month
),
fixed_term as (
  select m.month, p.customer_id, p.customer_country, p.subscription_id,
         'fixed_term' as subscription_type
  from months m
  join `customer-evolution.analytics.subscription_periods` p
    on p.start_date <= last_day(m.month)
   and (p.end_date is null or p.end_date > m.month)
),
consumption as (
  select distinct
    date_trunc(invoice_date, month) as month,
    customer_id, customer_country, subscription_id,
    'consumption' as subscription_type
  from `customer-evolution.raw.invoices`
  where subscription_start_date is null
),
active as (
  select * from fixed_term
  union all
  select * from consumption
)
-- final select query
select
  month,
  customer_country,
  count(distinct customer_id)     as active_customers,
  count(distinct subscription_id) as active_subscriptions,
  count(distinct if(subscription_type = 'fixed_term',  subscription_id, null)) as active_fixed_term,
  count(distinct if(subscription_type = 'consumption', subscription_id, null)) as active_consumption
from active
group by month, customer_country; 