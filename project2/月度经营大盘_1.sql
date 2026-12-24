with op as (
    select
        order_id,
        sum(payment_value) as order_pay
    from
        order_payments
    group by
        order_id
),
    mly as (
        select
            date_format(o.order_purchase_timestamp,'%Y-%m') as ym,
            count(*) as order_amount,
            sum(op.order_pay) as gmv,
            sum(op.order_pay)/count(*) as aov
        from
            orders o
        join
            op on o.order_id = op.order_id
        where
            o.order_status = 'delivered'
            and o.order_purchase_timestamp >= '2017-01-01'
            and o.order_purchase_timestamp < '2018-09-01'
        group by
            ym
    )
select
    mly.ym,
    mly.order_amount as orders,
    round(mly.gmv, 2) as gmv,
    round(mly.aov, 2) asaov,
    round((mly.gmv - lag(mly.gmv) over (order by mly.ym))/lag(mly.gmv) over (order by mly.ym) * 100, 1) as gmv_mom_pct
from
    mly