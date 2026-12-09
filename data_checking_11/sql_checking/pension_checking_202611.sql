--- fundsize_pension
SELECT a.product_code,
SUM(a.init_fundsize_res) AS EOM_Total,
SUM(b.init_fundsize_res) AS BOM_Total,
SUM(GREATEST(CASE
WHEN a.fund_value < 75000000 THEN 0
WHEN a.fund_value < 150000000 THEN a.fund_value * 0.002
WHEN a.fund_value < 400000000 THEN a.fund_value * 0.004
WHEN a.fund_value < 800000000 THEN a.fund_value * 0.006
WHEN a.fund_value < 1500000000 THEN a.fund_value * 0.0075
ELSE a.fund_value * 0.01
END, b.init_fundsize_res)) AS Checking_Total
FROM ls_pension_ia_202611 a, admin_act.ls_pension_ia_202610 b
WHERE a.item_id = b.item_id
AND admin_act.pol_year(a.commencement_date, TO_DATE('30112026', 'ddmmyyyy')) <= a.prem_term
GROUP BY a.product_code;
