----- code tao bang summary (bao gom ca inforce va terminated trong vong 2 nam)
  create table ls_summary_202610 as
  (SELECT a.policy_code,
          a.policy_id,
         t.product_code,
         t.item_id,
         t.master_indi,
         TO_DATE(t.commencement_date, 'DD/MM/YYYY') as commencement_date,
         T.RISK_STATUS,
         TO_DATE(t.status_date, 'DD/MM/YYYY') as risk_status_date,
         TO_DATE(t.actual_status_date, 'DD/MM/YYYY') as actual_status_date,
         a.policy_status,
         TO_DATE(a.status_date, 'DD/MM/YYYY') as policy_status_date,
         t.lapse_cause,
         t.end_cause_type,
         t.end_cause,
         decode(t.charge_type,
                'Monthly',
                'Monthly',
                'Quarterly',
                'Quarterly',
                'Half Yearly',
                'Semi-annual',
                'Yearly',
                'Annual',
                'Single',
                'Single premium') as charge_type,
         decode(t.charge_period,
                'Pay for Certain Year',
                t.charge_year,
                'Pay Up to Certain Age',
                t.charge_year - c.entry_age,
                'Single Premium',
                1,
                'Pay for Whole Life',
                110 - c.entry_age) as prem_term,
         decode(t.coverage_period,
                'Cover for a Certain Year',
                t.coverage_year,
                'Cover Up to Certain Age',
                t.coverage_year - c.entry_age,
                'Cover Whole Life',
                110 - c.entry_age) as bene_term,
         t.premium_status,
         TO_DATE(A.holiday_start, 'DD/MM/YYYY') as holiday_start,
         TO_DATE(A.holiday_end, 'DD/MM/YYYY') as holiday_end,
         TO_DATE(t.waive_start_date, 'DD/MM/YYYY') as waive_start_date,
         TO_DATE(t.waive_end_date, 'DD/MM/YYYY') as waive_end_date,
         g.annual_prem as ann_commit_prem,
         g.allocated_year,
         g.prem_paid,
         t.INVOICE_PREM,
         t.annual_prem as ann_invoice_prem,
         t.initial_sa as sum_assured, 
         e.fund_value,
         e.SURRENDER_VALUE,
         TO_DATE(d.birth_date, 'DD/MM/YYYY') as ins_dob,
         c.entry_age as ins_age,
         d.gender as ins_sex,
         d.party_id as ins_id,
         TO_DATE(b.birth_date, 'DD/MM/YYYY') as ph_dob,
         b.applicant_age as ph_age,
         b.ph_gender as ph_sex,
         b.party_id as ph_id,
         a.cur_organ_code,
         a.cur_service_agent,
         e.LB_VALUE_ILP as lb_last,
         e.LB_VALUE_ILP as lb_current,
         f.loading_pc,
         TO_DATE(F.start_date, 'DD/MM/YYYY') as start_date,
         TO_DATE(F.end_date, 'DD/MM/YYYY') as end_date,
         t.benefit_option,
         t.sa_increase_rate,
         d.party_id,
         e.COI,
         e.EXTRA_COI,
         e.TOTAL_PREM_PAID,
         e.total_topup_paid,
         e.cb_value,
         e.rb_value,
         e.last_year_cb,
         e.sb_value,
         e.LB_VALUE_ILP,
         c.occupation_type,
         h.group_size,
         h.participating_rate,
         t.fs_paid_month,
         t.pension_pay_month,
         t.pension_welc_rate,
         decode(t.pension_pay_freq,
                'Monthly',
                'Monthly',
                'Quarterly',
                'Quarterly',
                'Half-Yearly',
                'Semi-annual',
                'Yearly',
                'Annual',
                'Single',
                'Single premium') as pension_pay_freq,
         t.member_contribution,
         t.sponsor_contribution,
         t.prem_choice,
       i.COI_UDR 
    FROM user_act.ls_benefit_202610 t
    LEFT JOIN user_act.ls_policy_202610 a
      ON a.policy_id = t.policy_id
    LEFT JOIN user_act.ls_policy_holder_202610 b
      ON a.policy_id = b.policy_id
    LEFT JOIN user_act.ls_benefit_insured_202610 c  
      ON c.item_id = t.item_id
    LEFT JOIN user_act.ls_insured_list_202610 d 
      ON d.policy_id = b.policy_id
     and d.list_id = c.insured_id
    LEFT JOIN user_act.ls_benefit_value_202610 e
      ON e.item_id = t.item_id
    LEFT JOIN user_act.ls_extra_prem_202610 f 
      ON f.item_id = t.item_id
    LEFT JOIN user_act.ls_prem_layer_202610 g
      ON g.item_id = t.item_id
     and g.prem_type = 'Regular Premium'
     and g.start_date = a.commence_date
    LEFT JOIN user_act.ls_master_policy_202610 h
      ON h.master_policy_id = a.master_policy_id
    LEFT JOIN (select policy_id,sum(invoice_prem) as COI_UDR from user_act.ls_benefit_202610
          where product_code like '%UDR%' and product_code not like '%UDR-FUN%'
          group by policy_id) i
    ON i.policy_id = t.policy_id);--- 600

--Cập nhật policy_code, policy_id từ dữ liệu tháng trước
create index ls_summary_202610_index1 on ls_summary_202610(item_id);
update ls_summary_202610 a set a.policy_code = (select b.policy_code from admin_act.ls_summary_202609 b where a.item_id = b.item_id) where a.policy_code is null;
commit;

select * from ls_summary_202610 a where a.policy_code is null;

update ls_summary_202610 a set a.policy_id = (select b.policy_id from admin_act.ls_summary_202609 b where a.item_id = b.item_id) where a.policy_id is null;
commit;

select * from ls_summary_202610 a where a.policy_id is null;

-- 5394778, 12820110 (2 items - all being doubled)
delete from ls_summary_202610 a where a.item_id = '5394778' and a.loading_pc <> 60;
delete from ls_summary_202610 a where a.item_id = '12820110' and a.loading_pc <> 7;
commit;
delete from ls_summary_202610 a where a.ins_id = 126099220 and a.policy_code = '10000001651635' and a.product_code = 'BV-NR17' and a.total_prem_paid is null;--1
commit;

alter table ls_summary_202610 add constraint pk_ls_summary_202610 primary key(Policy_code, ITEM_ID);

-- fill missing life insured's information based on last month's table
update ls_summary_202610 a
   set a.ins_id =
       (select b.ins_id
          from admin_act.ls_summary_202609 b
         where a.policy_code = b.policy_code
           and a.item_id = b.item_id)
 where a.ins_id is null
   and exists (select *
          from admin_act.ls_summary_202609 c
         where a.policy_code = c.policy_code
           and a.item_id = c.item_id); -- 1330
commit;

update ls_summary_202610 a
set a.ins_sex =
(select b.ins_sex from admin_act.ls_summary_202609 b
where a.policy_code = b.policy_code
and a.item_id = b.item_id)
where a.ins_sex is null
and exists (select * from admin_act.ls_summary_202609 c
where a.policy_code = c.policy_code
and a.item_id = c.item_id); -- 1330
commit;

update ls_summary_202610 a
set a.ins_dob =
(select b.ins_dob from admin_act.ls_summary_202609 b
where a.policy_code = b.policy_code
and a.item_id = b.item_id)
where a.ins_dob is null
and exists (select * from admin_act.ls_summary_202609 c
where a.policy_code = c.policy_code
and a.item_id = c.item_id); -- 1330
commit;

update ls_summary_202610 a
set a.ins_age =
(select b.ins_age from admin_act.ls_summary_202609 b
where a.policy_code = b.policy_code
and a.item_id = b.item_id)
where a.ins_age is null
and exists (select * from admin_act.ls_summary_202609 c
where a.policy_code = c.policy_code
and a.item_id = c.item_id); -- 954
commit;

update ls_summary_202610 a
   set a.ins_id =
       (select b.party_id
          from user_act.ls_insured_list_202610 b
         where a.policy_id = b.policy_id)
 where a.ins_id is null
   and a.product_code not like '%UDR%'
   and a.risk_status = 'Inforce';
commit;--0

update ls_summary_202610 a
   set a.ins_sex =
       (select b.gender
          from user_act.ls_insured_list_202610 b
         where a.policy_id = b.policy_id)
 where a.ins_sex is null
   and a.product_code not like '%UDR%'
   and a.risk_status = 'Inforce';
commit;--0

update ls_summary_202610 a
   set a.ins_dob =
       (select TO_DATE(b.birth_date, 'DD/MM/YYYY') 
          from user_act.ls_insured_list_202610 b
         where a.policy_id = b.policy_id)
 where a.ins_dob is null
   and a.product_code not like '%UDR%'
   and a.risk_status = 'Inforce';
commit;--0

update ls_summary_202610 a
   set a.ins_age =
       (select b.entry_age
          from user_act.ls_benefit_insured_202610 b
         where a.item_id = b.item_id)
 where a.ins_age is null
   and a.product_code not like '%UDR%'
   and a.risk_status = 'Inforce';
commit;--0

update ls_summary_202610 a set a.ins_age = (select b.ins_age from admin_act.ls_bvl_inf_202609 b where a.policy_code = b.policy_code and a.item_id = b.item_id) where a.ins_age is null and a.risk_status = 'Inforce';
commit;--0
update ls_summary_202610 a set a.ins_age = admin_act.age_cal(a.ins_dob, TO_DATE('31102026', 'ddmmyyyy'),'NEAREST') where a.ins_age is null and a.risk_status = 'Inforce';
commit;--0

-- cap nhat lai prem_term cho san pham NH01 dong phi 1 lan

update ls_summary_202610
   set prem_term = 1
 where product_code like '%NH01%S%'; -- 309
commit;

-- cap nhat ann_commit_prem bang ann_invoice_prem cho sp NH01

update ls_summary_202610
   set ann_commit_prem = ann_invoice_prem
 where product_code like '%NH01%'; -- 5488
commit;

-- update TOTAL_COI

update ls_summary_202610 set coi_udr = null where master_indi = 2; -- 9051424
commit;

alter table ls_summary_202610 add total_coi number;

update ls_summary_202610
   set total_coi = coi + extra_coi + nvl(coi_udr, 0)
 where master_indi = 1; -- 2694027
commit;

-- Thay doi truong initial_sa -->  SA cho Rider và Pension
-- Lay truong sum_assured cho cac HD rider va pension do khong co quyen loi gia tang 5% STBH

update ls_summary_202610 a
   set sum_assured =
       (select sum_assured
          from user_act.ls_benefit_202610 b
         where a.item_id = b.item_id)
 where (master_indi = 2 or product_code like '%NP%' or
       product_code like '%NH%'); -- 9070558
commit;

----- cap nhat prod id

alter table ls_summary_202610 add (prod_id varchar2(7));

alter table ls_summary_202610 add (ap number, sub_ap number);

--- NR10

update ls_summary_202610 a
   set a.prod_id = '1030840'
 where a.product_code = 'BV-NR10'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 43101
commit;

update ls_summary_202610 a
   set a.prod_id = '1030859'
 where a.product_code = 'BV-NR10'
   and a.prod_id is null; ----- 18707
commit;

--- NR11

update ls_summary_202610 a
   set a.prod_id = '1030868'
 where a.product_code = 'BV-NR11'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 85045
commit;

update ls_summary_202610 a
   set a.prod_id = '1030877'
 where a.product_code = 'BV-NR11'
   and a.prod_id is null; ----- 34210
commit;

--- NR12

update ls_summary_202610 a
   set a.prod_id = '1031050'
 where a.product_code = 'BV-NR12'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 879989
commit;

update ls_summary_202610 a
   set a.prod_id = '1031061'
 where a.product_code = 'BV-NR12'
   and a.prod_id is null; ----- 172983
commit;

--- NR13

update ls_summary_202610 a
   set a.prod_id = '1031072'
 where a.product_code = 'BV-NR13'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 1123974
commit;

update ls_summary_202610 a
   set a.prod_id = '1031083'
 where a.product_code = 'BV-NR13'
   and a.prod_id is null; ----- 349134
commit;

--- NR14

update ls_summary_202610 a
   set a.prod_id = '1030920'
 where a.product_code = 'BV-NR14'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 1898
commit;

update ls_summary_202610 a
   set a.prod_id = '1030921'
 where a.product_code = 'BV-NR14'
   and a.prod_id is null; ----- 957
commit;

--- NR15

update ls_summary_202610 a
   set a.prod_id = '1030930'
 where a.product_code = 'BV-NR15'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 24753
commit;

update ls_summary_202610 a
   set a.prod_id = '1030931'
 where a.product_code = 'BV-NR15'
   and a.prod_id is null; ----- 8191
commit;

--- NR16

update ls_summary_202610 a
   set a.prod_id = '1030970'
 where a.product_code = 'BV-NR16'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 64032
commit;

update ls_summary_202610 a
   set a.prod_id = '1030980'
 where a.product_code = 'BV-NR16'
   and a.prod_id is null; ----- 21933
commit;

--- NR17

update ls_summary_202610 a
   set a.prod_id = '1030992'
 where a.product_code = 'BV-NR17'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 276448
commit;

update ls_summary_202610 a
   set a.prod_id = '1031007'
 where a.product_code = 'BV-NR17'
   and a.prod_id is null; ----- 83833
commit;

--- NR18

update ls_summary_202610 a
   set a.prod_id = '1031018'
 where a.product_code = 'BV-NR18'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 40769
commit;

update ls_summary_202610 a
   set a.prod_id = '1031023'
 where a.product_code = 'BV-NR18'
   and a.prod_id is null; ----- 9909
commit;

--- NR19

update ls_summary_202610 a
   set a.prod_id = '1031036'
 where a.product_code = 'BV-NR19'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 139398
commit;

update ls_summary_202610 a
   set a.prod_id = '1031049'
 where a.product_code = 'BV-NR19'
   and a.prod_id is null; ----- 100575
commit;

--- NR20
-- Check R20 benefit duplication for each LA
select a.ins_id, a.product_code, count(*)
from ls_summary_202610 a
where a.product_code like '%R20%'
and a.risk_status = 'Inforce'
group by a.ins_id, a.product_code
having count(*) > 1; -- 0 (if > 0, inform PHHĐ to cancel)

update ls_summary_202610 a
   set a.prod_id = '1031094'
 where a.product_code = 'BV-NR20A-I'; ---- 35636
commit;

update ls_summary_202610 a
   set a.prod_id = '1031095'
 where a.product_code = 'BV-NR20B-O'; ---- 4324
commit;

update ls_summary_202610 a
   set a.prod_id = '1031096'
 where a.product_code = 'BV-NR20C-D'; ---- 760
commit;

--- NR5

update ls_summary_202610 a
   set a.prod_id = '1030293'
 where a.product_code = 'BV-NR5'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 136155
commit;

update ls_summary_202610 a
   set a.prod_id = '1030309'
 where a.product_code = 'BV-NR5'
   and a.prod_id is null; ----- 44823;

--- NR6

update ls_summary_202610 a
   set a.prod_id = '1030318'
 where a.product_code = 'BV-NR6'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 18301
commit;

update ls_summary_202610 a
   set a.prod_id = '1030327'
 where a.product_code = 'BV-NR6'
   and a.prod_id is null; ----- 7883
commit;

--- NR7

update ls_summary_202610 a
   set a.prod_id = '1030336'
 where a.product_code = 'BV-NR7'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 246858
commit;

update ls_summary_202610 a
   set a.prod_id = '1030345'
 where a.product_code = 'BV-NR7'
   and a.prod_id is null; ----- 89155
commit;

--- NR8

update ls_summary_202610 a
   set a.prod_id = '1030424'
 where a.product_code = 'BV-NR8'
   and a.prod_id is null; ----- 524830
commit;

--- NR9

update ls_summary_202610 a
   set a.prod_id = '1030433'
 where a.product_code = 'BV-NR9'
   and (a.policy_code, a.ins_id) in
       (select b.policy_code, b.ins_id
          from ls_summary_202610 b
         where b.master_indi = 1); ---- 44
commit;

update ls_summary_202610 a
   set a.prod_id = '1030442'
 where a.product_code = 'BV-NR9'
   and a.prod_id is null; ----- 310
commit;

--NR21
update ls_summary_202610 a
   set a.prod_id = '1031100'
 where a.product_code = 'BV-NR21'
   and a.prod_id is null; ----- 6961
commit;

--NR22
update ls_summary_202610 a
   set a.prod_id = '1031101'
 where a.product_code = 'BV-NR22'
   and a.prod_id is null; ----- 6906
commit;

--NR23
update ls_summary_202610 a
   set a.prod_id = '1031102'
 where a.product_code = 'BV-NR23'
   and a.prod_id is null; ----- 8575
commit;

--NR24
update ls_summary_202610 a
   set a.prod_id = '1031103'
 where a.product_code = 'BV-NR24'
   and a.prod_id is null; ----- 2108
commit;

--NR25
update ls_summary_202610 a
   set a.prod_id = '1037330'
 where a.product_code = 'BV-NR25'
   and a.prod_id is null; ----- 2108
commit;

--NR27
update ls_summary_202610 a
   set a.prod_id = '1037331'
 where a.product_code = 'BV-NR27'
   and a.prod_id is null; ----- 2108
commit;

--NR28
update ls_summary_202610 a
   set a.prod_id = '1037332'
 where a.product_code = 'BV-NR28'
   and a.prod_id is null; ----- 2108
commit;

--- NR26

update ls_summary_202610 a
   set a.prod_id = '1037336'
 where a.product_code = 'BV-NR26D-M'
   and a.prod_id is null; ----- 0
commit;

update ls_summary_202610 a
   set a.prod_id = '1037335'
 where a.product_code = 'BV-NR26C-D'
   and a.prod_id is null; ----- 0
commit;

update ls_summary_202610 a
   set a.prod_id = '1037334'
 where a.product_code = 'BV-NR26B-O'
   and a.prod_id is null; ----- 0
commit;

update ls_summary_202610 a
   set a.prod_id = '1037333'
 where a.product_code = 'BV-NR26A-I'
   and a.prod_id is null; ----- 0
commit;

--- NR29

update ls_summary_202610 a
   set a.prod_id = '1037337'
 where a.product_code = 'BV-NR29'
   and a.prod_id is null; ----- 0
commit;

--- SAN PHAM CHINH

--- San pham truyen thong

--- A9 

update ls_summary_202610 a
   set a.prod_id = '1010235'
 where a.product_code = 'BV-NA9'
   and a.prod_id is null; ----- 0
commit;

--- A10-13

update ls_summary_202610 a
   set a.prod_id = '1010253'
 where a.product_code = 'BV-NA10-13'
   and a.prem_term = 5
   and a.prod_id is null; ----- 0
commit;

update ls_summary_202610 a
   set a.prod_id = '1010262'
 where a.product_code = 'BV-NA10-13'
   and a.prem_term = 10
   and a.prod_id is null; ----- 2636
commit;

update ls_summary_202610 a
   set a.prod_id = '1010271'
 where a.product_code = 'BV-NA10-13'
   and a.prem_term = 15
   and a.prod_id is null; ----- 1921

update ls_summary_202610 a
   set a.prod_id = '1010280'
 where a.product_code = 'BV-NA10-13'
   and a.prem_term = 20
   and a.prod_id is null; ----- 1665
commit;

--- A14-18

update ls_summary_202610 a
   set a.prod_id = '1010378'
 where a.product_code = 'BV-NA14-18'
   and a.prem_term = 9
   and a.prod_id is null; ----- 4655
commit;

update ls_summary_202610 a
   set a.prod_id = '1010387'
 where a.product_code = 'BV-NA14-18'
   and a.prem_term = 12
   and a.prod_id is null; ----- 38447
commit;

update ls_summary_202610 a
   set a.prod_id = '1010396'
 where a.product_code = 'BV-NA14-18'
   and a.prem_term = 15
   and a.prod_id is null; ----- 73517
commit;

update ls_summary_202610 a
   set a.prod_id = '1010402'
 where a.product_code = 'BV-NA14-18'
   and a.prem_term = 18
   and a.prod_id is null; ----- 23550
commit;

update ls_summary_202610 a
   set a.prod_id = '1010411'
 where a.product_code = 'BV-NA14-18'
   and a.prem_term = 21
   and a.prod_id is null; ----- 26182
commit;

--- A19

update ls_summary_202610 a
   set a.prod_id = '1010457'
 where a.product_code = 'BV-NA19'
   and a.prod_id is null; ----- 188
commit;

--- A23

update ls_summary_202610 a
   set a.prod_id = '1010572'
 where a.product_code = 'BV-NA23'
   and a.prod_id is null; ----- 184722
commit;

--- A24

update ls_summary_202610 a
   set a.prod_id = '1010590'
 where a.product_code = 'BV-NA24'
   and a.prod_id is null; ----- 10
commit;

--- A25

update ls_summary_202610 a
   set a.prod_id = '1010615'
 where a.product_code = 'BV-NA25'
   and a.prod_id is null; ----- 110
commit;

--- A26

update ls_summary_202610 a
   set a.prod_id = '1010633'
 where a.product_code = 'BV-NA26'
   and a.prod_id is null; ----- 0
commit;

--- A27-30

update ls_summary_202610 a
   set a.prod_id = '1010651'
 where a.product_code = 'BV-NA27-30'
   and a.bene_term = 8
   and a.prod_id is null; ----- 1404
commit;

update ls_summary_202610 a
   set a.prod_id = '1010679'
 where a.product_code = 'BV-NA27-30'
   and a.bene_term = 10
   and a.prod_id is null; ----- 7173
commit;

update ls_summary_202610 a
   set a.prod_id = '1010697'
 where a.product_code = 'BV-NA27-30'
   and a.bene_term = 12
   and a.prod_id is null; ----- 5446
commit;

update ls_summary_202610 a
   set a.prod_id = '1010712'
 where a.product_code = 'BV-NA27-30'
   and a.bene_term = 15
   and a.prod_id is null; ----- 17564
commit;

--- A32

update ls_summary_202610 a
   set a.prod_id = '1010809'
 where a.product_code = 'BV-NA32N'
   and a.prem_term = a.bene_term
   and a.prod_id is null; ----- 39641
commit;

update ls_summary_202610 a
   set a.prod_id = '1010812'
 where a.product_code = 'BV-NA32T'
   and a.bene_term + a.ins_age = 75
   and a.prod_id is null; ----- 30543
commit;

--- A33

update ls_summary_202610 a
   set a.prod_id = '1010825'
 where a.product_code = 'BV-NA33-5P'
   and a.bene_term = 10
   and a.prod_id is null; ----- 3141
commit;

update ls_summary_202610 a
   set a.prod_id = '1010838'
 where a.product_code = 'BV-NA33-5P'
   and a.bene_term = 15
   and a.prod_id is null; ----- 7393
commit;

update ls_summary_202610 a
   set a.prod_id = '1010841'
 where a.product_code = 'BV-NA33-5P'
   and a.bene_term = 20
   and a.prod_id is null; ----- 1516
commit;

update ls_summary_202610 a
   set a.prod_id = '1010854'
 where a.product_code = 'BV-NA33-5P'
   and a.bene_term = 25
   and a.prod_id is null; ----- 877
commit;

update ls_summary_202610 a
   set a.prod_id = '1010867'
 where a.product_code = 'BV-NA33'
   and a.bene_term = 10
   and a.prod_id is null; ----- 29141
commit;

update ls_summary_202610 a
   set a.prod_id = '1010870'
 where a.product_code = 'BV-NA33'
   and a.bene_term = 15
   and a.prod_id is null; ----- 56943
commit;

update ls_summary_202610 a
   set a.prod_id = '1010883'
 where a.product_code = 'BV-NA33'
   and a.bene_term = 20
   and a.prod_id is null; ----- 10073
commit;

update ls_summary_202610 a
   set a.prod_id = '1010896'
 where a.product_code = 'BV-NA33'
   and a.bene_term = 25
   and a.prod_id is null; ----- 5449
commit;

--- A34--

update ls_summary_202610 a
   set a.prod_id = '1011164'
 where a.product_code = 'BV-NA34'
   and a.bene_term + a.ins_age = 18
   and a.prod_id is null; ----- 4436
commit;

update ls_summary_202610 a
   set a.prod_id = '1011173'
 where a.product_code = 'BV-NA34'
   and a.bene_term + a.ins_age = 23
   and a.prod_id is null; ----- 461
commit;

--A35--
update ls_summary_202610 a
   set a.prod_id = '1017328'
 where a.product_code = 'BV-NA35'
   and a.prod_id is null; ----- 4436
commit;

--- C1-2

update ls_summary_202610 a
   set a.prod_id = '1010101'
 where a.product_code like '%BV-NC1%'
   and a.prod_id is null; ----- 1305
commit;

update ls_summary_202610 a
   set a.prod_id = '1010208'
 where a.product_code like '%BV-NC2%'
   and a.prod_id is null; ----- 1612
commit;

--- D1-3

update ls_summary_202610 a
   set a.prod_id = '1020117'
 where a.product_code like '%BV-ND1%'
   and a.prod_id is null; ----- 444
commit;

update ls_summary_202610 a
   set a.prod_id = '1020241'
 where a.product_code like '%BV-ND2%'
   and a.prod_id is null; ----- 5185
commit;

update ls_summary_202610 a
   set a.prod_id = '1020357'
 where a.product_code like '%BV-ND3%'
   and a.prod_id is null; ----- 321
commit;

--- SAN PHAM UVL va PENSION

update ls_summary_202610 a
   set a.prod_id = '1010767'
 where a.product_code = 'BV-NAUVL01'
   and a.prod_id is null; ----- 315488
commit;

update ls_summary_202610 a
   set a.prod_id = '1010768'
 where a.product_code = 'BV-NAUVL02'
   and a.prod_id is null; ----- 61676
commit;

update ls_summary_202610 a
   set a.prod_id = '1010769'
 where a.product_code = 'BV-NAUVL03'
   and a.prod_id is null; ----- 298
commit;

update ls_summary_202610 a
   set a.prod_id = '1010770'
 where a.product_code = 'BV-NAUVL04'
   and a.prod_id is null; ----- 10707
commit;

update ls_summary_202610 a
   set a.prod_id = '1010771'
 where a.product_code = 'BV-NAUVL05'
   and a.prod_id is null; ----- 828366
commit;

update ls_summary_202610 a
   set a.prod_id = '1010772'
 where a.product_code = 'BV-NAUVL06'
   and a.prod_id is null; ----- 6097
commit;

update ls_summary_202610 a
   set a.prod_id = '1010794'
 where a.product_code = 'BV-NCUVL01'
   and a.prod_id is null; ----- 658813
commit;

update ls_summary_202610 a
   set a.prod_id = '1010780'
 where a.product_code = 'BV-NP01'
   and a.prod_id is null; ----- 13174
commit;

update ls_summary_202610 a
   set a.prod_id = '1010781'
 where a.product_code like '%BV-NP02%'
   and a.prod_id is null; ----- 503
commit;

update ls_summary_202610 a
   set a.prod_id = '1010790'
 where a.product_code like '%BV-NH01'
   and a.prod_id is null; ----- 5345
commit;

update ls_summary_202610 a
   set a.prod_id = '1010791'
 where a.product_code like '%BV-NH01-S%'
   and a.prod_id is null; ----- 309
commit;

update ls_summary_202610 a
   set a.prod_id = '1010792'
 where a.product_code like '%BV-NH02%'
   and a.prod_id is null; ----- 309
commit;

update ls_summary_202610 a
   set a.prod_id = '1010795'
 where a.product_code = 'BV-NCUVL02'
   and a.prod_id is null; ----- 165067
commit;

update ls_summary_202610 a
   set a.prod_id = '1010796'
 where a.product_code = 'BV-NCUVL03'
   and a.prod_id is null; ----- 23805
commit;

update ls_summary_202610 a
   set a.prod_id = '1010798'
 where a.product_code = 'BV-NCUVL05'
   and a.prod_id is null; ----- 17637
commit;

update ls_summary_202610 a
   set a.prod_id = '1010773'
 where a.product_code = 'BV-NAUVL08'
   and a.prod_id is null; ----- 1549
commit;

update ls_summary_202610 a
   set a.prod_id = '1010799'
 where a.product_code = 'BV-NCUVL06'
   and a.prod_id is null; ----- 9584
commit;

update ls_summary_202610 a
   set a.prod_id = '1010801'
 where a.product_code = 'BV-NCUVL08'
   and a.prod_id is null; ----- 9584
commit;

update ls_summary_202610 a
   set a.prod_id = '1010802'
 where a.product_code = 'BV-NAUVL09'
   and a.prod_id is null; ----- 9584
commit;
----- cap nhat cac san pham truyen thong co quyen loi mien phi A9, A23 va A34
create table ls_summary_202610_waiver as
(select a.policy_code,
       sum(a.ann_invoice_prem) as ann_invoice_prem,
       sum(a.invoice_prem) as invoice_prem
  from ls_summary_202610 a
 where a.product_code in ('BV-NA9',
                          'BV-NA9R-PW',
                          'BV-NA23',
                          'BV-NA23R-PW',
                          'BV-NA34',
                          'BV-NA34R-PW')
 group by a.policy_code);

alter table ls_summary_202610_waiver add constraint pk_ls_summary_202610_waiver primary key(policy_code);

update ls_summary_202610 a
   set a.ann_invoice_prem =
       (select b.ann_invoice_prem
          from ls_summary_202610_waiver b
         where a.policy_code = b.policy_code)
 where a.product_code in ('BV-NA9', 'BV-NA23', 'BV-NA34'); --- 189619
commit;

update ls_summary_202610 a
   set a.invoice_prem =
       (select b.invoice_prem
          from ls_summary_202610_waiver b
         where a.policy_code = b.policy_code)
 where a.product_code in ('BV-NA9', 'BV-NA23', 'BV-NA34'); --- 189619
commit;

drop table ls_summary_202610_waiver;

-----  cap nhat sub standard premium cho cac san pham truyen thong
update ls_summary_202610 a
   set a.invoice_prem = a.ann_invoice_prem * user_act.fn_charge_factor(a.product_code, a.prod_id, a.charge_type)
 where a.charge_type is not null and a.prod_id is not null and a.ann_invoice_prem is not null
and a.product_code not like '%UVL%' and a.product_code not like '%NP%';

update ls_summary_202610 a
   set a.ap = a.invoice_prem * decode(a.charge_type,
                                      'Single premium',
                                      1,
                                      'Annual',
                                      1,
                                      'Semi-annual',
                                      2,
                                      'Quarterly',
                                      4,
                                      'Monthly',
                                      12)
 where a.charge_type is not null; ----- 11758327
commit;

update ls_summary_202610 a
   set a.ap = round(a.ap, 0)
 where a.ap is not null; ----- 11758327
commit;

update ls_summary_202610 a
   set a.sub_ap = 0
 where a.loading_pc is null
   and a.ap is not null; ----- 11353291
commit;

update ls_summary_202610 a
   set a.sub_ap = round(a.loading_pc * a.ap / (100 + a.loading_pc), -2)
 where a.loading_pc is not null
   and a.ap is not null; ----- 405036
commit;

update ls_summary_202610 a
   set a.ap = a.ap - a.sub_ap
 where a.loading_pc is not null
   and a.ap is not null; ----- 405036
commit;

----- cap nhat status

alter table ls_summary_202610 add (prem_status varchar2(200));

update ls_summary_202610 a
   set a.prem_status = 'IFWP'
 where a.premium_status = 'Premium Waived'; ----- 14080
commit;

---- cap nhat total_prem_paid sai do phan bo phi + top-up khi chuyen doi he thong

alter table ls_summary_202610 add (top_up_201910 number);

update ls_summary_202610 a
   set top_up_201910 =
       (select top_up_201910
          from admin_act.ls_summary_202609 b
         where a.policy_code = b.policy_code
           and a.item_id = b.item_id
           and b.master_indi = 1)
 where master_indi = 1; -- 2706096
commit;

--cập nhật total_prem_paid cho các HĐ có total_prem_paid = 0 nhưng thực chất đã đóng phí trên Talisman
--cập nhật dữ liệu tại thời điểm chuyển đổi hệ thống 31/10/2019
-- Vì chưa có giao dịch đóng phí nào trên LS

update ls_summary_202610 a
   set total_prem_paid =
       (Select totprem
          from admin_act.list_dm_regularprem_201910_full b
         where a.policy_code = b.policy_id)
 where total_prem_paid = 0; -- 23926
commit;

update ls_summary_202610 a
   set a.total_topup_paid = a.total_topup_paid + a.top_up_201910
 where top_up_201910 is not null; -- 14655
commit;

update ls_summary_202610 a
   set a.total_prem_paid = a.total_prem_paid - a.top_up_201910
 where top_up_201910 is not null; -- 14655
commit;

---- cap nhat SA_INDEX

update ls_summary_202610 a
   set a.sa_increase_rate = 5
 where a.prod_id in ('1010253', --- A10
                     '1010262', --- A11
                     '1010271', --- A12
                     '1010280', --- A13
                     '1010378', --- A14
                     '1010387', --- A15
                     '1010396', --- A16
                     '1010402', --- A17
                     '1010411', --- A18
                     '1010457', --- A19
                     '1010572', --- A23
                     '1010651', --- A27
                     '1010679', --- A28
                     '1010697', --- A29
                     '1010712', --- A30
                     '1010825', --- A33 bene term 10 nam
                     '1010838', --- A33 bene term 15 nam
                     '1010841', --- A33 bene term 20 nam
                     '1010854', --- A33 bene term 25 nam
                     '1011164', --- A34 bene term 18 tuoi
                     '1011173');--- A34 bene term 23 tuoi
commit; --- 406894

update ls_summary_202610 a
   set a.sa_increase_rate = 3
 where a.prod_id = '1010590'; --- A28
commit; --- 10

----- CAP NHAT CAC TRUONG HOP paid up

update ls_summary_202610 a
   set a.ap = 0
 where a.premium_status = 'Reduced Paid-Up'; --- 10630
commit;

update ls_summary_202610 a
   set a.sub_ap = 0
 where a.premium_status = 'Reduced Paid-Up'; --- 10630
commit;

--Kiểm tra fund_value null
select *
  from ls_summary_202610 a
 where a.master_indi = 1
   and a.fund_value is null
   and (a.product_code like '%UVL%' or a.product_code like '%NP%')
   and a.risk_status = 'Inforce'; --0

update ls_summary_202610 a
   set a.fund_value = admin_act.get_tpav_amount(a.policy_id,
                                         'UV02',
                                         TO_DATE('31102026', 'ddmmyyyy'),
                                         'ggebao.t_pav_chg_his')
where a.master_indi = 1
   and a.fund_value is null
   and a.product_code like '%UVL%'
   and a.risk_status = 'Inforce';
 
update ls_summary_202610 a
   set a.fund_value = nvl(admin_act.get_tpav_amount(a.policy_id,
                                         'VP01',
                                         TO_DATE('31102026', 'ddmmyyyy'),
                                         'ggebao.t_pav_chg_his'),0) +
                      nvl(admin_act.get_tpav_amount(a.policy_id,
                                         'VP02',
                                         TO_DATE('31102026', 'ddmmyyyy'),
                                         'ggebao.t_pav_chg_his'),0)
where a.master_indi = 1
   and a.fund_value is null
   and a.product_code like '%NP%'
   and a.risk_status = 'Inforce';
commit;

create index ls_summary_202610_index2 on ls_summary_202610(policy_id);

update ls_summary_202610 a
   set a.ann_commit_prem =
       (select b.ann_commit_prem
          from admin_act.ls_summary_202609 b
         where a.item_id = b.item_id
           and a.ann_commit_prem is null
           and a.product_code like '%UVL%'
           and a.risk_status = 'Inforce'
           and a.product_code not like 'BV-NAUVL06')
 where exists (select *
          from admin_act.ls_summary_202609 b
         where a.item_id = b.item_id
           and a.ann_commit_prem is null
           and a.product_code like '%UVL%'
           and a.risk_status = 'Inforce'
           and a.product_code not like 'BV-NAUVL06');
commit;

update ls_summary_202610 a
   set a.ann_commit_prem = a.ap
   where a.policy_code = '10000016966710'
   and a.prod_id = '1010799';

--tạo bảng cập nhật holiday_indi
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_cnt
      FROM user_tables
     WHERE table_name = UPPER('T_CONTRACT_MASTER_HOLIDAY_INDI_202610');



    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE t_contract_master_holiday_indi_202610 AS
            SELECT a.policy_id,
                   a.holiday_indi,
                   SYSDATE AS insert_date
              FROM ggebao.t_contract_master a
             WHERE EXISTS (
                   SELECT 1
                     FROM ls_summary_202610 b
                    WHERE a.policy_id = b.policy_id
                      AND (b.product_code LIKE '%UVL%'
                        OR b.product_code LIKE '%NP%')
                      AND b.risk_status = 'Inforce'
                   )
               AND a.holiday_indi = 'Y'
        ]';



        EXECUTE IMMEDIATE q'[
            CREATE INDEX t_contract_master_holiday_indi_202610_idx1
                ON t_contract_master_holiday_indi_202610(policy_id)
        ]';
    END IF;
END;

--Cập nhật increase_rate cho quyền lợi UDR-PHAD
update ls_summary_202610 a set a.sa_increase_rate = 5 where a.product_code  = 'BV-UDR-PHAD';
commit;

GRANT SELECT, INSERT, UPDATE, DELETE ON ls_summary_202610 TO admin_act;

select * from ls_summary_202610;