SELECT c.policy_code,
       c.product_code,
       c.total_lb,
       a.fund_code,
       a.pricing_effective_date,
       a.type_name,
       a.trans_amount,
       a.deal_time
  FROM ls_adhoc_fund_trans_202611 a
  JOIN admin_act.lb_uvl_202512 c
    ON a.policy_id = c.policy_id
 WHERE a.type_name = 'UL Loyalty Bonus';
