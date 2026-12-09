--TO_DATE('01102026', 'ddmmyyyy')

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
from admin_act.ls_summary_202609 a
where a.risk_status = 'Inforce'
  and a.commencement_date < TO_DATE('01102026', 'ddmmyyyy')
group by a.prod_id order by a.prod_id desc;

-- TO_DATE('31102026', 'ddmmyyyy')

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
  from ls_summary_202610 a
 where a.risk_status = 'Inforce' and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
 group by a.prod_id order by a.prod_id desc;

-- nb

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
  from ls_summary_202610 a
 where a.risk_status = 'Inforce'
 and a.commencement_date >= TO_DATE('01102026', 'ddmmyyyy') and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
 group by a.prod_id order by a.prod_id desc;

-- mat
SELECT
    prod_id,
    SUM(cnt)                  AS cnt,
    SUM(sum_ann_invoice_prem) AS sum_ann_invoice_prem,
    SUM(sum_sum_assured)      AS sum_sum_assured
FROM (
    -- Khối 1
    SELECT
        a.prod_id,
        COUNT(*)                AS cnt,
        SUM(a.ann_invoice_prem) AS sum_ann_invoice_prem,
        SUM(a.sum_assured)      AS sum_sum_assured
    FROM admin_act.ls_summary_202609 a
    WHERE a.risk_status = 'Inforce'
      AND admin_act.month(a.commencement_date) = 10
      AND admin_act.year(a.commencement_date) + a.bene_term = 2026
      AND a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
    GROUP BY a.prod_id

    UNION ALL

    -- Khối 2
    SELECT
        b.prod_id,
        COUNT(*)                AS cnt,
        SUM(b.ann_invoice_prem) AS sum_ann_invoice_prem,
        SUM(b.sum_assured)      AS sum_sum_assured
    FROM ls_summary_202610 b
    WHERE b.item_id IN (
        SELECT a.item_id
        FROM admin_act.ls_summary_202609 a
        WHERE a.risk_status = 'Inforce'
          AND a.item_id IN (
              SELECT b2.item_id
              FROM ls_summary_202610 b2
              WHERE b2.risk_status = 'Terminated'
                AND b2.end_cause_type IN ('Cancellation','Void/Rescind Policy','Undo','Terminated')
                AND b2.end_cause IN ('Expiry Termination','Maturity Termination')
          )
          AND (
                (admin_act.month(a.commencement_date) > 10
                 AND admin_act.year(a.commencement_date) + a.bene_term = 2026)
             OR  admin_act.year(a.commencement_date) + a.bene_term > 2026
          )
    )
      AND b.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
    GROUP BY b.prod_id
)
GROUP BY prod_id
ORDER BY prod_id DESC;


-- backdate

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
  from ls_summary_202610 a
 where a.risk_status = 'Inforce'
   and a.commencement_date < TO_DATE('01102026', 'ddmmyyyy')
   and a.commencement_date >= add_months(TO_DATE('01102026', 'ddmmyyyy'), -1)
   and a.commencement_date <= last_day(add_months(TO_DATE('01102026', 'ddmmyyyy'), -1))
   and a.item_id not in (select b.item_id
  from admin_act.ls_summary_202609 b
                          where b.risk_status = 'Inforce')
    and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
 group by a.prod_id order by a.prod_id desc;

-- reinstate

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
  from ls_summary_202610 a
 where a.risk_status = 'Inforce'
   and a.commencement_date < TO_DATE('01102026', 'ddmmyyyy')
   and a.commencement_date < add_months(TO_DATE('01102026', 'ddmmyyyy'), -1)
   and a.item_id not in (select b.item_id
  from admin_act.ls_summary_202609 b
                          where b.risk_status = 'Inforce')
    and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
 group by a.prod_id order by a.prod_id desc;

-- lapse

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)  
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'  
   and a.item_id in (select b.item_id  
  from ls_summary_202610 b
                          where b.risk_status = 'Lapsed')  
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026)
    and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
    group by a.prod_id order by a.prod_id desc;

-- claim

select  b.prod_id, count(*), sum(b.ann_invoice_prem), sum(b.sum_assured) 
  from ls_summary_202610 b
where item_id in (select item_id  
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'
   and a.item_id in (select b.item_id  
  from ls_summary_202610 b
                          where b.Risk_Status = 'Terminated'
                          and b.END_CAUSE_TYPE = 'Claim')  
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026))
    and b.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
   group by (b.prod_id) order by b.prod_id desc;

-- surrender

select  b.prod_id, count(*), sum(b.ann_invoice_prem), sum(b.sum_assured)
  from ls_summary_202610 b
where item_id in (select item_id  
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'  
   and a.item_id in (select b.item_id  
  from ls_summary_202610 b
                          where b.Risk_Status = 'Terminated'
                          and b.END_CAUSE_TYPE = 'Surrender')  
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026))
    and b.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
   group by (b.prod_id) order by b.prod_id desc;

-- freelook

select  b.prod_id, count(*), sum(b.ann_invoice_prem), sum(b.sum_assured)
  from ls_summary_202610 b
where item_id in (select item_id  
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'  
   and a.item_id in (select b.item_id  
  from ls_summary_202610 b
                          where b.Risk_Status = 'Terminated'
                          and b.END_CAUSE_TYPE = 'Freelook')  
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026))
    and b.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
   group by (b.prod_id) order by b.prod_id desc;

-- cancel

select  b.prod_id, count(*), sum(b.ann_invoice_prem), sum(b.sum_assured)
  from ls_summary_202610 b
where item_id in (select item_id  
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'  
   and a.item_id in (select b.item_id  
  from ls_summary_202610 b
                          where b.Risk_Status = 'Terminated'
                          and b.END_CAUSE_TYPE in ('Cancellation','Void/Rescind Policy','Undo','Terminated') and b.end_cause not in ('Expiry Termination','Maturity Termination'))  
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026))
    and b.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
   group by (b.prod_id) order by b.prod_id desc;

-- expiry

select  b.prod_id, count(*), sum(b.ann_invoice_prem), sum(b.sum_assured)
  from ls_summary_202610 b
where item_id in (select item_id  
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'  
   and a.item_id in (select b.item_id  
  from ls_summary_202610 b
                          where b.Risk_Status = 'Terminated'
                          and (b.END_CAUSE_TYPE is null or b.END_CAUSE_TYPE = 'ILP Set/Cancel Premium Holiday'))  
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026))
    and b.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
   group by (b.prod_id) order by b.prod_id desc;

-- terminaton

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'
   and a.item_id not in (select b.item_id
  from ls_summary_202610 b
                          where b.risk_status = 'Inforce')
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026)
    and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
   and a.item_id not in
       (select item_id
 from admin_act.ls_summary_202609 a
         where a.risk_status = 'Inforce'
           and a.item_id in
               (select b.item_id
  from ls_summary_202610 b
                 where b.Risk_Status = 'Terminated'
                   and b.END_CAUSE_TYPE in ('Cancellation',
                                            'Void/Rescind Policy',
                                            'Undo',
                                            'Terminated')
                   and b.end_cause in
                       ('Expiry Termination', 'Maturity Termination'))
   and ((admin_act.month(a.commencement_date) > 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term > 2026))
    and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
 group by a.prod_id order by a.prod_id desc;

-- inc_adj

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
  from ls_summary_202610 a
 where a.risk_status = 'Inforce'
   and ((admin_act.month(a.commencement_date) <= 10
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term < 2026)
    and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
 group by a.prod_id order by a.prod_id desc;

-- dec_adj

select a.prod_id, count(*), sum(a.ann_invoice_prem), sum(a.sum_assured)
 from admin_act.ls_summary_202609 a
 where a.risk_status = 'Inforce'
   and ((admin_act.month(a.commencement_date) <= 10 - 1
   and admin_act.year(a.commencement_date) + a.bene_term = 2026)
   or admin_act.year(a.commencement_date) + a.bene_term < 2026)
    and a.commencement_date <= TO_DATE('31102026', 'ddmmyyyy')
 group by a.prod_id order by a.prod_id desc;
