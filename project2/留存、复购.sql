#复购
with buys as
(select
    c.customer_unique_id,
    o.order_id
from
    customers c
join
    orders o on c.customer_id = o.customer_id
where
    o.order_status = 'delivered'),
    per as
(
    select
        buys.customer_unique_id,
        count(*) as pers
    from
        buys
    group by
        buys.customer_unique_id
)
select
    count(*) users,
    sum(case when per.pers > 1 then 1 else 0 end) repeat_users,
    round(sum(case when per.pers > 1 then 1 else 0 end)/count(*) * 100, 2) rate
from
    per;
#留存
with first as (
    select
        c.customer_unique_id,
        date_format(min(o.order_purchase_timestamp), '%Y-%m') first_month,
        year(min(o.order_purchase_timestamp)) * 12 + month(min(o.order_purchase_timestamp)) AS fm
    from
        orders o
    join
        customers c on o.customer_id = c.customer_id
    where
        o.order_status = 'delivered'
    group by
        c.customer_unique_id
),
acts as (
    select distinct
        c.customer_unique_id as uid,
        year(o.order_purchase_timestamp) * 12 + month(o.order_purchase_timestamp) am
    from
        orders o
    join
        customers c on o.customer_id = c.customer_id
    where
        o.order_status = 'delivered'
)
select
    count(distinct uid) users,
    first_month,
    round(sum(case when am - fm = 1 then 1 else 0 end)/count(distinct uid) * 100, 2) as m1_retention,
    round(sum(case when am - fm = 3 then 1 else 0 end)/count(distinct uid) * 100, 2) as m3_retention
from
    acts a
join
    first  f on f.customer_unique_id = a.uid
where first_month >= '2017-01'
group by
    first_month
order by
    first_month
