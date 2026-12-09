--Cập nhật CI bằng tay
update ls_bvl_inf_202610 a set a.date_ci = '29 AUG 2025' where a.policy_code = '08102300001281';
update ls_bvl_inf_202610 a set a.date_ci = '21 JUL 2025' where a.policy_code = '08002300021152';
update ls_bvl_inf_202610 a set a.date_ci = '10 JUL 2025' where a.policy_code = '08001600009105';
update ls_bvl_inf_202610 a set a.date_ci = '13 JAN 2025' where a.policy_code = '08002300025273';
commit;

--Cập nhật dựa trên DCS

update ls_bvl_inf_202610 a set a.ph_dob = '09 SEP 1985', a.ph_age = 34, a.ph_sex = 'M', a.ph_id = 380516266 where a.policy_code = '05705400028979';
update ls_bvl_inf_202610 a set a.ph_dob = '29 APR 1966', a.ph_age = 48, a.ph_sex = 'M', a.ph_id = 381099765 where a.policy_code = '05705400028979';
update ls_bvl_inf_202610 a set a.ph_dob = '12 JAN 1974', a.ph_age = 44, a.ph_sex = 'F', a.ph_id = 530572156 where a.policy_code = '05700100122873';
update ls_bvl_inf_202610 a set a.ph_dob = '15 MAY 1967', a.ph_age = 51, a.ph_sex = 'M', a.ph_id = 494292 where a.policy_code = '05705400103515';
update ls_bvl_inf_202610 a set a.ph_dob = '01 JAN 1983', a.ph_age = 35, a.ph_sex = 'F' where a.item_id = 11746521;
update ls_bvl_inf_202610 a set a.ph_dob = '27 MAR 1957', a.ph_age = 52, a.ph_sex = 'F', a.ph_id = 382244135 where a.policy_code = '05703300009241';
update ls_bvl_inf_202610 a set a.ph_dob = '11 JAN 1975', a.ph_age = 43, a.ph_sex = 'M', a.ph_id = 381566967 where a.policy_code = '05700900046416';
update ls_bvl_inf_202610 a set a.date_ci = '16 JAN 2026' where a.item_id = '12823292';
update ls_bvl_inf_202610 a set a.ph_dob = '13 MAY 1981', a.ph_age = 34, a.ph_sex = 'M', a.ph_id = 379141218 where a.policy_code = '05706500022201';
update ls_bvl_inf_202610 a set a.ph_dob = '06 APR 1975', a.ph_sex = 'M', a.ph_id = 382299662, a.ph_age = 41 where a.policy_code =  '05702300061846';
update ls_bvl_inf_202610 a set a.ph_dob = '01 AUG 1979', a.ph_sex = 'M', a.ph_id = 385682267, a.ph_age = 37 where a.policy_code =  '05701600088072';
update ls_bvl_inf_202610 a set a.ph_dob = '24 APR 1975', a.ph_sex = 'M', a.ph_id = 379454970, a.ph_age = 42 where a.policy_code =  '05704300060362';
update ls_bvl_inf_202610 a set a.ph_dob = '30 NOV 1957', a.ph_sex = 'M', a.ph_id = 383237364, a.ph_age = 54 where a.policy_code =  '05705800004474';

update ls_bvl_inf_202610 a set a.ph_dob = '06 APR 1975', a.ph_sex = 'M', a.ph_id = 382299662, a.ph_age = 41 where a.policy_code =  '05702300061846';
update ls_bvl_inf_202610 a set a.ph_dob = '22 APR 1978', a.ph_sex = 'M', a.ph_id = 385720682, a.ph_age = 34 where a.policy_code =  '03900800085542';
commit;

update ls_bvl_inf_202610 a set a.occupation_class = 2 where a.item_id = '20534679';
update ls_bvl_inf_202610 a set a.occupation_class = 2 where a.item_id = '20534680';
commit;

delete from ls_bvl_inf_202610 where item_id = '20720007';
commit;
