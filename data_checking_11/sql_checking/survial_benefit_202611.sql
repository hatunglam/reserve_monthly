--- SB Value - Par

--select a.*, b.product_code, b.sb_value, b.commencement_date, b.sum_assured
-- from ls_payment_202610 a, admin_act.ls_bvl_inf_202512 b
-- where a.policy_id = b.policy_id
--   and b.master_indi = 1
--   and b.sb_value > 0
--   and a.payment_type = 'Bonus Payment'
--   and a.paid_date like '%10/2026%'
--   and b.product_code in ('BV-NA32N', 'BV-NA32T');

--- SB Value - Non Par

select a.*, b.product_code, b.sb_value, b.commencement_date, b.sum_assured
 from user_act.ls_payment_202611 a, admin_act.ls_bvl_inf_202512 b --?
 where a.policy_id = b.policy_id
   and b.master_indi = 1
   and b.sb_value > 0
   and a.payment_type = 'Bonus Payment'
   and a.paid_date like '%11/2026%'
   and b.product_code in ('BV-NA14-18', 'BV-NA33', 'BV-NA33-5P');
