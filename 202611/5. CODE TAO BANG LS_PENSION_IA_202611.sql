----- tao bang pension_ia

create table ls_pension_ia_202611 as
(select * from ls_summary_202611 a where a.product_code like '%NP%' and a.risk_status = 'Inforce'); 

alter table ls_pension_ia_202611 add constraint pk_ls_pension_ia_202611 primary key(policy_code, ITEM_ID);

alter table ls_pension_ia_202611 add (pension_bene_month number);

update ls_pension_ia_202611 a
   set a.pension_bene_month = a.pension_pay_month +
                              12 * (a.bene_term - a.prem_term);  --- 13452
commit;

alter table ls_pension_ia_202611 add (TPD_OPTION number);

update ls_pension_ia_202611 a
   set a.TPD_OPTION = a.benefit_option;  --- 13452
commit;

alter table ls_pension_ia_202611 add (PENSION_FREQ number);

update ls_pension_ia_202611 a
   set PENSION_FREQ = decode(a.pension_pay_freq,
                             'Monthly',
                             12,
                             'Quarterly',
                             4,
                             'Semi-annual',
                             2,
                             'Annual',
                             1); --- 13452
commit;

update ls_pension_ia_202611 a
   set a.PENSION_FREQ =
       (select b.pension_freq
          from admin_act.ls_pension_ia_202610 b -- thay thang trc
         where a.policy_code = b.policy_code)
 where a.PENSION_FREQ is null; --- 107
commit;

update ls_pension_ia_202611 a
   set a.pension_pay_freq =
       (select pension_pay_freq
          from admin_act.ls_pension_ia_202610 b -- thay thang trc
         where a.policy_code = b.policy_code)
 where a.pension_pay_freq is null; --- 107
commit;

update ls_pension_ia_202611 a
   set a.participating_rate = 1
   where a.participating_rate  is null; --- 794
commit;

update ls_pension_ia_202611 a
   set a.participating_rate = 1
   where a.participating_rate = 21; --- 12587
commit;

update ls_pension_ia_202611 a
   set a.participating_rate = 3
   where a.participating_rate = 23; --- 19
commit;

update ls_pension_ia_202611 a
   set a.participating_rate = 4
   where a.participating_rate = 24; --- 52
commit;

alter table ls_pension_ia_202611 add (PENSION_IC number);

update ls_pension_ia_202611 a
   set a.PENSION_IC = a.group_size
   where a.PENSION_IC is null; --- 2247
commit;

--- cap nhat PREMIUM HOLIDAY

create index ls_pension_ia_202611_idx1 on ls_pension_ia_202611(policy_id);
update ls_pension_ia_202611 a
   set a.prem_status = 'PREMIUM HOLIDAY'
 where a.holiday_start is not null
   and a.holiday_start <= TO_DATE('30112026', 'ddmmyyyy') ---- doi ngay cuoi thang
   and a.holiday_end is null; ---- 30270
commit;

update ls_pension_ia_202611 a
   set a.prem_status = 'PREMIUM HOLIDAY'
 where a.holiday_start is not null
   and a.holiday_start <= TO_DATE('30112026', 'ddmmyyyy') ---- doi ngay cuoi thang
   and a.holiday_end is not null
   and exists (select 1
          from t_contract_master_holiday_indi_202611 b
         where a.policy_id = b.policy_id);
commit;

----Cap nhat Fundsize reserve

alter table ls_pension_ia_202611  add (init_fundsize_res number, last_fundsize_res number);

update ls_pension_ia_202611 a
   set a.last_fundsize_res =
       (select b.init_fundsize_res
          from admin_act.ls_pension_ia_202610 b --- doi ten bang thang truoc
         where a.policy_code = b.policy_code); --- 13452
commit;

update ls_pension_ia_202611 a
   set a.init_fundsize_res = greatest(a.last_fundsize_res,
                                            a.fund_value *
                                            admin_act.fund_size_rate(a.fund_value)); -- 13452
commit;

select sum(a.init_fundsize_res) from ls_pension_ia_202611 a; --- 3186002657.25878

select a.*
  from ls_pension_ia_202611 a
 where a.init_fundsize_res > 0
   and admin_act.pol_year(a.commencement_date,
                          TO_DATE('30112026', 'ddmmyyyy')) > --- cap nhat valuation date
       a.prem_term; --- 117

update ls_pension_ia_202611 a
   set a.init_fundsize_res = 0
 where a.init_fundsize_res > 0
   and admin_act.pol_year(a.commencement_date,
                          TO_DATE('30112026', 'ddmmyyyy')) > --- cap nhat valuation date
       a.prem_term; -- 117
commit;

----- cap nhat LB

update ls_pension_ia_202611 a
   set a.lb_last = 0;---- 13452
commit;

update ls_pension_ia_202611 a
   set a.lb_current = 0;---- 13452
commit;

update ls_pension_ia_202611 a
   set a.lb_last =
       (select b.lb_current
          from admin_act.ls_pension_ia_202610 b --thay thang trc
         where a.policy_code = b.policy_code
           and a.prod_id = b.prod_id);-- 13452
commit;

update ls_pension_ia_202611 a set a.lb_last = 0 where a.lb_last is null;--155
commit;

update ls_pension_ia_202611 a
   set a.lb_current = a.lb_last * power(1 + (select case when to_char(TO_DATE('30112026', 'ddmmyyyy'), 'DDMM') = '3112' then c.declared_rate else c.interim_rate end
                                       from bvnt_tranvu.bvl_uvl_pen_rate c
                                      where c.prod_id = 1010780
                                        and c.from_date <= TO_DATE('30112026', 'ddmmyyyy')
                                        and c.to_date >= TO_DATE('30112026', 'ddmmyyyy')), 1 / 12) + --sua khi co interim rate moi = 3.75%, tai thang 12 dung declared rate = 4.5%
                      0.0015 *
                      (least(1,
                             admin_act.pol_month(a.commencement_date,
                                                 TO_DATE('30112026', 'ddmmyyyy'))) / 12) * --sua ngay valuation
                      a.fund_value;
commit;

---- checking lan cuoi


update ls_pension_ia_202611 a set a.ann_commit_prem = a.total_prem_paid where a.ann_commit_prem is null;--- 1
commit;

update ls_pension_ia_202611 a
   set a.ANN_COMMIT_PREM = a.ann_invoice_prem
 WHERE a.ANN_COMMIT_PREM is null; --- 0
commit;

update ls_pension_ia_202611 a set a.total_prem_paid = a.invoice_prem where a.total_prem_paid is null;--Tra cứu trên LS rồi cập nhật thủ công
commit;

update ls_pension_ia_202611 a set a.group_size = 1 where a.group_size is null;--- 794
commit;

update ls_pension_ia_202611 a set a.pension_ic = 1 where a.pension_ic is null;--- 794
commit;

select * from ls_pension_ia_202611 a where a.occupation_type > 5;--Kiểm tra trên LS thì đều là nhóm 5
update ls_pension_ia_202611 a set a.occupation_type = 5 where a.occupation_type > 5;
commit;

GRANT SELECT, INSERT, UPDATE, DELETE ON ls_pension_ia_202611 TO admin_act;
