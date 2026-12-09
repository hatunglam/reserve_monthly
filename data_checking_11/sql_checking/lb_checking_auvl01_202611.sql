--- Policy Maturity with Fund Transaction
SELECT a.fee_id, a.policy_code, c.commencement_date, a.paid_date, a.paid_amount,
       c.ann_invoice_prem, c.ann_commit_prem, c.total_prem_paid, c.total_topup_paid,
       d.total_lb, a1.pricing_effective_date, (a1.trans_amount / a1.trans_units) AS TRANS_PRICE,
       a1.trans_amount, a1.trans_units, c.prem_term, a1.deal_time 
  FROM ggebao.t_ls_act_payment a
  JOIN admin_act.ls_uvl_inf_ia_202512 c ON a.policy_code = c.policy_code
  JOIN admin_act.lb_uvl_202512 d ON c.policy_code = d.policy_code
  JOIN ggebao.t_fund_trans a1 ON a1.policy_id = c.policy_id
  JOIN ggebao.t_fund_trans_apply b ON a1.apply_id = b.apply_id
WHERE a.payment_type = 'Maturity'
   AND c.product_code = 'BV-NAUVL01'
   AND b.distri_type = 9
   AND TRUNC(a.extracted_date) = TO_DATE('30112026', 'ddmmyyyy')
   AND EXTRACT(YEAR FROM a1.deal_time) = 2026
   AND EXTRACT(MONTH FROM a1.deal_time) = 11;

--- Policy Loan
SELECT a.fee_id, a.policy_code, e.capital_balance, e.interest_balance
  FROM ggebao.t_ls_act_payment a
  JOIN admin_act.ls_uvl_inf_ia_202512 c ON a.policy_code = c.policy_code
  JOIN admin_act.lb_uvl_202512 d ON c.policy_code = d.policy_code
  JOIN ggebao.t_fund_trans a1 ON a1.policy_id = c.policy_id
  JOIN ggebao.t_fund_trans_apply b ON a1.apply_id = b.apply_id
  JOIN user_act.ls_policy_account_202609 e ON e.policy_id = c.policy_id
WHERE a.payment_type = 'Maturity'
   AND c.product_code = 'BV-NAUVL01'
   AND b.distri_type = 9
   AND e.extracted_date = TO_DATE('31102026', 'ddmmyyyy')
   AND e.account_name = 'Policy Loan'
   AND TRUNC(a.extracted_date) = TO_DATE('30112026', 'ddmmyyyy')
   AND EXTRACT(YEAR FROM a1.deal_time) = 2026
   AND EXTRACT(MONTH FROM a1.deal_time) = 11;
