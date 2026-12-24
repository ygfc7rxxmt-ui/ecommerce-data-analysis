select
    round(avg(timestampdiff(second, order_purchase_timestamp, order_approved_at)/86400), 2),
    round(avg(timestampdiff(second, order_approved_at, order_delivered_carrier_date)/86400), 2),
    round(avg(timestampdiff(second, order_delivered_carrier_date, order_delivered_customer_date)/86400), 2),
    round(avg(timestampdiff(second, order_purchase_timestamp, order_delivered_customer_date)/86400), 2),
    round(sum( case when order_delivered_customer_date > order_estimated_delivery_date then 1 else 0 end)/count(*) * 100, 1)
from
    orders
where
    order_status = 'delivered'
    and order_purchase_timestamp >= '2017-01-01'
    and order_purchase_timestamp < '2018-09-01';

select
    c.customer_state,
    count(*) orders,
    round(avg(timestampdiff(second, o.order_purchase_timestamp, o.order_delivered_customer_date)/86400), 2) avg_days,
    round(sum( case when order_delivered_customer_date > order_estimated_delivery_date then 1 else 0 end)/count(*) * 100, 1) late_rate_pct
from
    orders o
join
    customers c on o.customer_id = c.customer_id
where
    order_status = 'delivered'
    and order_purchase_timestamp >= '2017-01-01'
    and order_purchase_timestamp < '2018-09-01'
group by
    c.customer_state
order by
    late_rate_pct desc
limit 5