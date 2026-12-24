#整体差评
with rv as (
  select order_id, review_score,
         row_number() over (partition by order_id
                            order by review_creation_date desc, review_answer_timestamp desc) as rn
  from
      order_reviews
),
rated as (
  select o.order_id,
         r.review_score,
         datediff(o.order_delivered_customer_date, o.order_estimated_delivery_date) as late_days,
         case when o.order_delivered_customer_date > o.order_estimated_delivery_date
              then 'late' else 'ontime' end as status
  from orders o
  join rv r on o.order_id = r.order_id and r.rn = 1
  where o.order_status = 'delivered'
    and o.order_purchase_timestamp >= '2017-01-01'
    and o.order_purchase_timestamp < '2018-09-01'
)
select count(*) as reviewed_orders,
       round(avg(review_score <= 2) * 100, 2) as bad_rate_pct
from rated;
#延迟vs准时
with rv as (
  select order_id, review_score,
         row_number() over (partition by order_id
                            order by review_creation_date desc, review_answer_timestamp desc) as rn
  from order_reviews
),
rated as (
  select r.review_score,
         case when o.order_delivered_customer_date > o.order_estimated_delivery_date
              then 'late' else 'ontime' end as status
  from orders o
  join rv r on o.order_id = r.order_id and r.rn = 1
  where o.order_status = 'delivered'
    and o.order_purchase_timestamp >= '2017-01-01'
    and o.order_purchase_timestamp < '2018-09-01'
)
select status, count(*) as orders,
       round(avg(review_score <= 2) * 100, 2) as bad_rate_pct
from rated
group by status;
#延迟天数分桶
with rv as (
  select order_id, review_score,
         row_number() over (partition by order_id
                            order by review_creation_date desc, review_answer_timestamp desc) as rn
  from order_reviews
),
rated as (
  select r.review_score,
         datediff(o.order_delivered_customer_date, o.order_estimated_delivery_date) as late_days
  from orders o
  join rv r on o.order_id = r.order_id and r.rn = 1
  where o.order_status = 'delivered'
    and o.order_purchase_timestamp >= '2017-01-01'
    and o.order_purchase_timestamp < '2018-09-01'
)
select case when late_days <= 0 then '0 天'
            when late_days <= 3 then '1-3 天'
            when late_days <= 7 then '4-7 天'
            else '8 天以上' end as bucket,
       count(*) as orders,
       round(avg(review_score <= 2) * 100, 2) as bad_rate_pct
from rated
group by bucket
order by bucket;
#品类差评率
with rv as (
  select order_id, review_score,
         row_number() over (partition by order_id
                            order by review_creation_date desc, review_answer_timestamp desc) as rn
  from order_reviews
),
rated as (
  select o.order_id, r.review_score
  from orders o
  join rv r on o.order_id = r.order_id and r.rn = 1
  where o.order_status = 'delivered'
    and o.order_purchase_timestamp >= '2017-01-01'
    and o.order_purchase_timestamp < '2018-09-01'
),
oc as (
  select distinct oi.order_id,
         coalesce(t.product_category_name_english, 'unknown') as category
  from order_items oi
  join orders o on oi.order_id = o.order_id
  left join products p on oi.product_id = p.product_id
  left join category_translation t on p.product_category_name = t.product_category_name
  where o.order_status = 'delivered'
    and o.order_purchase_timestamp >= '2017-01-01'
    and o.order_purchase_timestamp < '2018-09-01'
),
cat as (
  select oc.category,
         count(*) as orders,
         round(avg(rated.review_score <= 2) * 100, 1) as bad_rate_pct
  from oc
  join rated on oc.order_id = rated.order_id
  group by oc.category
  having count(*) >= 100
)
select '最高' as side, category, orders, bad_rate_pct
from (select * from cat order by bad_rate_pct desc limit 5) a
union all
select '最低', category, orders, bad_rate_pct
from (select * from cat order by bad_rate_pct limit 5) b;