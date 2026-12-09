select a.update_time,
       a.product_code,
       a.total_nop,
       a.total_sa,
       a.total_pav,
       a.total_prem_paid,
       a.total_ia,
       a.total_ia_it,
       cast(null as varchar2(1)) as " ",
       a.exists_nop,
       a.exists_sa,
       a.exists_pav,
       a.exists_prem_paid,
       a.exists_ia,
       a.exists_ia_it,
       cast(null as varchar2(1)) as "  ",
       a.nb_rein_nop,
       a.nb_rein_sa,
       a.nb_rein_pav,
       a.nb_rein_prem_paid,
       a.nb_rein_ia,
       a.nb_rein_ia_it
      from pav_movement_summary a
       where a.update_time <= (select max(b.update_time) from pav_movement_summary b)
       and a.update_time >= (select add_months(max(b.update_time),-12) from pav_movement_summary b)
       order by a.update_time, a.product_code;
select a.prod_code,
       count(*),
       sum(b.sum_assured),
       sum(b.fund_value),
       sum(b.total_prem_paid),
       sum(b.ann_invoice_prem),
       sum(b.ann_invoice_prem)
 from ls_uvl_inf_ia_202512 b , admin_act.bvl_products a
 where a.prod_id = b.prod_id
   and exists (select *
 from admin_act.ls_uvl_inf_ia_202511 c
         where b.item_id = c.item_id)
 group by a.prod_code
 order by a.prod_code;

select a.prod_code,
       count(*),
       sum(b.sum_assured),
       sum(b.fund_value),
       sum(b.total_prem_paid),
       sum(b.ann_invoice_prem),
       sum(b.ann_invoice_prem)
 from ls_pension_ia_202512 b , admin_act.bvl_products a
 where a.prod_id = b.prod_id
   and exists (select *
 from admin_act.ls_pension_ia_202511 c
         where b.item_id = c.item_id)
 group by a.prod_code
 order by a.prod_code;


-- New policy
select a.prod_code,
       count(*),
       sum(b.sum_assured),
       sum(b.fund_value),
       sum(b.total_prem_paid),
       sum(b.ann_invoice_prem),
       sum(b.ann_invoice_prem)
 from ls_uvl_inf_ia_202512 b , admin_act.bvl_products a
 where a.prod_id = b.prod_id
   and not exists (select *
 from admin_act.ls_uvl_inf_ia_202511 c
         where b.item_id = c.item_id)
 group by a.prod_code
 order by a.prod_code;

select a.prod_code,
       count(*),
       sum(b.sum_assured),
       sum(b.fund_value),
       sum(b.total_prem_paid),
       sum(b.ann_invoice_prem),
       sum(b.ann_invoice_prem)
 from ls_pension_ia_202512 b , admin_act.bvl_products a
 where a.prod_id = b.prod_id
   and not exists (select *
 from admin_act.ls_pension_ia_202511 c
         where b.item_id = c.item_id)
 group by a.prod_code
 order by a.prod_code;
