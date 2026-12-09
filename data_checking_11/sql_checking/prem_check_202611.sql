BEGIN
PREM_CHECKING_revised(TO_DATE('30112026', 'ddmmyyyy'));
END;

SELECT b.prod_code,
       SUM(a.within_nop)  AS within_nop,
       SUM(a.outside_nop) AS outside_nop,
       SUM(a.within_ap)   AS within_ap,
       SUM(a.outside_ap)  AS outside_ap,
       a.ex_date
FROM prem_results_temp a
JOIN admin_act.bvl_products b
  ON a.prod_id = b.prod_id
GROUP BY b.prod_code,
         a.ex_date
ORDER BY b.prod_code;
