---- code tao bang ls_bvl_inf_202610
create table ls_bvl_inf_202610 as
(select * from ls_summary_202610 a
  where a.risk_status = 'Inforce'
    and a.product_code not like '%UVL%'
    and a.product_code not like '%NP%'
    and a.product_code not like '%UDR%'
    and a.product_code not like '%R-PW%');

create index ls_bvl_inf_202610 on ls_bvl_inf_202610(policy_code);
alter table ls_bvl_inf_202610 add constraint pk_ls_bvl_inf_202610 primary key(policy_code, ITEM_ID);

update ls_bvl_inf_202610 a
   set a.sb_value =
       (select b.sb_value
          from user_act.ls_benefit_value_202610 b
         where a.item_id = b.item_id); -- 4497887
commit;  

-- update for rider 8&9&17 & rider R24 & R27, R28

update ls_bvl_inf_202610 a
   set a.sum_assured = 0
 where prod_id in ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
   and sum_assured > 0; -- 779414
commit;

alter table ls_bvl_inf_202610 add age_main number;
alter table ls_bvl_inf_202610 add sex_main nvarchar2(50);
alter table ls_bvl_inf_202610 add ann_prem_main number;

update ls_bvl_inf_202610 a
   set a.age_main =
       (select b.ins_age
          from ls_summary_202610 b
         where a.policy_code = b.policy_code
           and b.master_indi = 1
           and b.risk_status = 'Inforce')
 where a.prod_id in ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
   and a.age_main is null;
commit; -- 779414

update ls_bvl_inf_202610 a
   set a.sex_main =
       (select b.ins_sex
          from ls_summary_202610 b
         where a.policy_code = b.policy_code
           and b.master_indi = 1
           and b.risk_status = 'Inforce')
 where a.prod_id in ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
   and a.sex_main is null;
commit; -- 779414

update ls_bvl_inf_202610 a
   set a.ann_prem_main =
       (select sum(b.ann_commit_prem)
          from ls_summary_202610 b
         where a.policy_code = b.policy_code
           and (b.product_code like '%UVL%' or b.product_code like '%NP%')
           and b.master_indi = 1
           and b.risk_status = 'Inforce'
           and a.prod_id in
               ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
           and a.ann_prem_main is null)
 where exists
 (select *
          from ls_summary_202610 b
         where a.policy_code = b.policy_code
           and (b.product_code like '%UVL%' or b.product_code like '%NP%')
           and b.master_indi = 1
           and b.risk_status = 'Inforce'
           and a.prod_id in
               ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
           and a.ann_prem_main is null); --Đối với SP UVL, Hưu trí thì lấy theo phí cam kết
commit;

update ls_bvl_inf_202610 a
   set a.ann_prem_main =
       (select sum(b.ap) + sum(b.sub_ap)
          from ls_summary_202610 b
         where a.policy_code = b.policy_code
           and (b.product_code not like '%UVL%' and
               b.product_code not like '%NP%')
           and b.master_indi = 1
           and b.risk_status = 'Inforce'
           and a.prod_id in
               ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
           and a.ann_prem_main is null)
 where exists (select *
          from ls_summary_202610 b
         where a.policy_code = b.policy_code
           and (b.product_code not like '%UVL%' and
               b.product_code not like '%NP%')
           and b.master_indi = 1
           and b.risk_status = 'Inforce'
           and a.prod_id in
               ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
           and a.ann_prem_main is null); --Đối với SP truyền thống thì lấy theo phí hóa đơn
commit;

update ls_bvl_inf_202610 t
set t.age_main = t.ins_age
 where t.age_main is null
   and t.prod_id in ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332'); -- 0
commit;
   
update ls_bvl_inf_202610 t
   set t.sex_main = t.ins_sex
 where t.sex_main is null
   and t.prod_id in ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332'); -- 0
commit;

--- cap nhat status san pham A32

update ls_bvl_inf_202610 a
   set a.prem_status = 'CI'
 where a.prod_id in ('1010809', '1010812')
   and a.premium_status = 'Premium Waived';  --- 399
commit;

update ls_bvl_inf_202610 a
   set a.prem_status = 'PUP'
 where a.prod_id in ('1010809', '1010812')
   and a.premium_status = 'Reduced Paid-Up'; --- 97
commit;

update ls_bvl_inf_202610 a
   set a.prem_status = 'Normal'
 where a.prod_id in ('1010809', '1010812')
   and a.premium_status = 'Regular'; --- 69343
commit;

alter table ls_bvl_inf_202610 add DATE_CI date;

update ls_bvl_inf_202610 a
   set a.date_CI =
       (select b.date_CI
          from admin_act.ls_bvl_inf_202609 b ---doi ten bang thang truoc
         where a.policy_code = b.policy_code
           and a.prod_id = b.prod_id)
 where a.prod_id in ('1010809', '1010812')
   and a.prem_status = 'CI'; -- 399
commit;

update ls_bvl_inf_202610 a
   set a.date_ci =
       (select max(c.actual_status_date)
          from (select b.policy_code, b.actual_status_date
                  from ls_summary_202610 b
                 where b.policy_code in
                       (select a.policy_code
                          from ls_bvl_inf_202610 a
                         where a.prod_id in ('1010809', '1010812')
                           and a.prem_status = 'CI'
                           and a.date_ci is null)
                   and b.actual_status_date is not null
                 group by b.policy_code, b.actual_status_date) c
         where c.policy_code = a.policy_code)
 where a.prod_id in ('1010809', '1010812')
   and a.prem_status = 'CI'
   and a.date_ci is null; --- 13
commit;

--- cap nhat RB cua A32

update ls_bvl_inf_202610 a
   set a.cb_value = a.rb_value
 where a.prod_id in ('1010809', '1010812'); -- 69839
commit;

--- kiem tra cac hop dong co SA = 0

update ls_bvl_inf_202610 a
   set a.sum_assured =
       (select b.sum_assured
          from user_act.ls_benefit_202610 b
         where a.item_id = b.item_id)
 where a.sum_assured = 0
   and a.product_code not in ('BV-NR8', 'BV-NR9', 'BV-NR17','BV-NR24', 'BV-NR27', 'BV-NR28'); --- 2594
commit;

--- kiem tra cac hop dong co lai chia < 0
 
update ls_bvl_inf_202610 a set a.cb_value = 0 where a.cb_value < 0; --- 0
commit;

--- cap nhat prem_term cua cac hop dong single premium

update ls_bvl_inf_202610 a
   set a.prem_term =
       (select b.prem_term
          from admin_act.ls_bvl_inf_202609 b
         where a.policy_code = b.policy_code
           and b.master_indi = 1)
 where a.charge_type like '%Single%'
   and a.product_code like '%BV-ND%'; -- 287
commit;

--- cap nhat status TPD due to insured

update ls_bvl_inf_202610 b
   set b.prem_status = 'IFWP due to Insured'
 where b.policy_code in (select a.policy_code
                           from admin_act.ls_bvl_inf_202609 a
                          where a.prod_id in ('1010262',
                                              '1010271',
                                              '1010280',
                                              '1010572',
                                              '1010651',
                                              '1010679',
                                              '1010697',
                                              '1010712',
                                              '1020241')
                            and a.prem_status = 'TPD due to insured'
                            and a.master_indi = 1)
   and b.prem_status = 'IFWP'; 
commit;

--- delete WOP riders (R8,9,17, R24, R27, R28) having null ann_prem_main (due to out-of-force main product)

/*delete from ls_bvl_inf_202610 a
where a.prod_id in ('1030442', '1030433', '1030424', '1030992', '1031007', '1031103', '1037331', '1037332')
and a.ann_prem_main is null; -- 0
commit;*/

--Bổ sung trad_lb cho A33, A34, A35
alter table ls_bvl_inf_202610 add trad_lb number;

create index policy_account_trad_lb_202610_index1 on policy_account_trad_lb_202610(policy_id);
update ls_bvl_inf_202610 a
   set a.trad_lb =
       (select b.trad_lb
          from user_act.policy_account_trad_lb_202610 b
         where a.policy_id = b.policy_id)
 where exists (select *
          from user_act.policy_account_trad_lb_202610 b
         where a.policy_id = b.policy_id)
   and a.master_indi = 1; --
commit;
drop index policy_account_trad_lb_202610_index1;

alter table ls_bvl_inf_202610 add occupation_class number;
 
create index ls_benefit_insured_202610_id1 on ls_benefit_insured_202610(item_id);

create index user_act.ls_benefit_insured_202610_ind2 
    on user_act.ls_benefit_insured_202610(job_cate_id);
 
create table t_job_category_temp as
select c.item_id,
       to_number(regexp_substr(b.class_2, '[0-9]+')) as class_2
  from ggebao.t_job_category b,
       user_act.ls_benefit_insured_202610 c
where b.job_cate_id = c.job_cate_id;
 
create index t_job_category_temp_ind1 
    on t_job_category_temp(item_id);
 
update ls_bvl_inf_202610 a
   set a.occupation_class =
       (select b.class_2
          from t_job_category_temp b
         where a.item_id = b.item_id)
where exists (select 1
          from t_job_category_temp b
         where a.item_id = b.item_id);
 
commit;
  
drop table t_job_category_temp;
drop index user_act.ls_benefit_insured_202610_ind2;

alter table ls_bvl_inf_202610 add co_payment_rate number;

create table t_contract_product_temp as
select b.item_id,
       b.co_payment_rate
  from ggebao.t_contract_product b,
       ls_bvl_inf_202610 c
where b.item_id = c.item_id;
 
create index t_contract_product_temp_ind1 
    on t_contract_product_temp(item_id);
 
update ls_bvl_inf_202610 a
   set a.co_payment_rate =
       (select b.co_payment_rate
          from t_contract_product_temp b
         where a.item_id = b.item_id)
where exists (select 1
          from t_contract_product_temp b
         where a.item_id = b.item_id) and a.product_code like '%R26%';
commit;

drop table t_contract_product_temp;

GRANT SELECT, INSERT, UPDATE, DELETE ON ls_bvl_inf_202610 TO admin_act;
