--Code sửa tay, cập nhật hàng tháng
update ls_uvl_inf_ia_202610 a set a.ph_age = 38, a.ph_id = 3134277, a.ph_dob = '28 JUL 1980' where a.policy_id = 948782;
UPDATE ls_uvl_inf_ia_202610 a
   SET a.total_prem_paid =
       (SELECT b.total_prem_paid
          FROM ggebao.t_ls_act_benefit_value b
         WHERE b.item_id = a.item_id
           AND b.extracted_date <= TO_DATE('31102026', 'ddmmyyyy')
         ORDER BY b.extracted_date DESC
         FETCH FIRST 1 ROW ONLY)
 WHERE a.total_prem_paid IS NULL
   AND a.item_id = 18405212;

UPDATE ls_uvl_inf_ia_202610 a
   SET a.total_prem_paid =
       (SELECT b.total_prem_paid
          FROM ggebao.t_ls_act_benefit_value b
         WHERE b.item_id = a.item_id
           AND b.extracted_date <= TO_DATE('31102026', 'ddmmyyyy')
         ORDER BY b.extracted_date DESC
         FETCH FIRST 1 ROW ONLY)
 WHERE a.total_prem_paid IS NULL
   AND a.item_id = 18405049;

UPDATE ls_uvl_inf_ia_202610 a
   SET a.total_prem_paid =
       (SELECT b.total_prem_paid
          FROM ggebao.t_ls_act_benefit_value b
         WHERE b.item_id = a.item_id
           AND b.extracted_date <= TO_DATE('31102026', 'ddmmyyyy')
         ORDER BY b.extracted_date DESC
         FETCH FIRST 1 ROW ONLY)
 WHERE a.total_prem_paid IS NULL
   AND a.item_id = 1851363;
commit;

UPDATE ls_uvl_inf_ia_202610 a
   SET a.total_prem_paid =
       (SELECT b.total_prem_paid
          FROM ggebao.t_ls_act_benefit_value b
         WHERE b.item_id = a.item_id
           AND b.extracted_date <= TO_DATE('31102026', 'ddmmyyyy')
         ORDER BY b.extracted_date DESC
         FETCH FIRST 1 ROW ONLY)
 WHERE a.total_prem_paid IS NULL
   AND a.item_id = 19816467;
commit;

UPDATE ls_uvl_inf_ia_202610 a
   SET a.total_prem_paid =
       (SELECT b.total_prem_paid
          FROM ggebao.t_ls_act_benefit_value b
         WHERE b.item_id = a.item_id
           AND b.extracted_date <= TO_DATE('31102026', 'ddmmyyyy')
         ORDER BY b.extracted_date DESC
         FETCH FIRST 1 ROW ONLY)
 WHERE a.total_prem_paid IS NULL
   AND a.item_id = 16360781;
commit;

update ls_uvl_inf_ia_202610 a set a.topup_prem = 0 where a.cur_organ_code = 'B107300009' and a.product_code = 'BV-NCUVL06' and (a.commencement_date = '20-NOV-2025' or a.commencement_date = '25-MAR-2026');
update ls_uvl_inf_ia_202610 a set a.topup_prem = 0 where a.cur_organ_code = 'B107300009' and a.product_code = 'BV-NCUVL08' and (a.commencement_date = '22-JUN-2026');
commit;
