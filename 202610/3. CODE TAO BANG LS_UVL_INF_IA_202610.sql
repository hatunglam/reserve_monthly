----- code tao bang ls_uvl_inf_ia_202610_TEMP

create table ls_uvl_inf_ia_202610_TEMP as
(select * from ls_summary_202610 a
  where a.risk_status = 'Inforce'
    and a.product_code like '%UVL%');

alter table ls_uvl_inf_ia_202610_TEMP add constraint pk_ls_uvl_inf_ia_202610_TEMP primary key(ITEM_ID);

----- cap nhat cac truong cua AUVL04
 
alter table ls_uvl_inf_ia_202610_TEMP add (INIT_POL_STATUS number (1));

--- cac hop dong binh thuong co status = 1 

update ls_uvl_inf_ia_202610_TEMP a
   set a.init_pol_status = 1
 where a.premium_status <> 'Premium Waived'
   and a.product_code = 'BV-NAUVL04'; ----- 10359
commit;

--- cac hop dong mien phi do BMBH death hoac CI co status = 3

update ls_uvl_inf_ia_202610_TEMP a
   set a.init_pol_status = 3
 where a.premium_status = 'Premium Waived'
   and a.product_code = 'BV-NAUVL04'
   and a.policy_code in (select b.policy_code
                           from ls_summary_202610 b
                          where b.product_code = 'BV-UDR-CI'
                            and b.risk_status = 'Inforce'); ----- 67
commit; 

--- cac hop dong mien phi do NDBH CI co status = 2 va co quyen loi FS

update ls_uvl_inf_ia_202610_TEMP a
   set a.init_pol_status = 2
 where a.premium_status = 'Premium Waived'
   and a.product_code = 'BV-NAUVL04'
   and a.policy_code in (select b.policy_code
                           from ls_summary_202610 b
                          where b.product_code = 'BV-UDR-FS'
                            and b.risk_status = 'Inforce')
   and a.policy_code in
       (select c.policy_code
          from ls_summary_202610 c
         where c.product_code = 'BV-UDR-CI'
           and c.risk_status = 'Terminated'); ----- 5
commit; 

--- cac hop dong mien phi do NDBH CI co status = 2 va khong co quyen loi FS

update ls_uvl_inf_ia_202610_TEMP a
   set a.init_pol_status = 2
 where a.premium_status = 'Premium Waived'
   and a.product_code = 'BV-NAUVL04'
   and a.policy_code in
       (select b.policy_code
          from ls_summary_202610 b
         where b.product_code = 'BV-UDR-WP'
           and b.premium_status = 'Premium Waived')
   and a.policy_code in
       (select c.policy_code
          from ls_summary_202610 c
         where c.product_code = 'BV-UDR-CI'
           and c.risk_status = 'Terminated')
   and a.init_pol_status is null; ----- 1
commit;

--- cac hop dong mien phi co BMBH death hoac CI va NDBH CI co status = 4 

update ls_uvl_inf_ia_202610_TEMP a
   set a.init_pol_status = 4
 where a.init_pol_status is null
   and a.product_code = 'BV-NAUVL04'; ----- 0
commit;

--- cap nhat cac truong cua AUVL04

alter table ls_uvl_inf_ia_202610_TEMP add (FS_MTH_INCUR number (2));

update ls_uvl_inf_ia_202610_TEMP a
   set a.FS_MTH_INCUR = a.fs_paid_month
 where a.fs_paid_month > 0
   and a.init_pol_status = 3; --- 4
commit;

create table ls_uvl_inf_ia_202610_TEMP_fs as
(select *
  from ls_summary_202610 a
 where a.product_code = 'BV-UDR-FS'
   and a.fs_paid_month > 0);

update ls_uvl_inf_ia_202610_TEMP a
   set a.FS_MTH_INCUR =
       (select b.fs_paid_month
          from ls_uvl_inf_ia_202610_TEMP_fs b
         where a.policy_code = b.policy_code
           and b.product_code = 'BV-UDR-FS'
           and b.fs_paid_month > 0)
 where a.init_pol_status = 3
   and a.product_code = 'BV-NAUVL04'
   and a.FS_MTH_INCUR is null; --- 63
commit;

drop table ls_uvl_inf_ia_202610_TEMP_fs;

alter table ls_uvl_inf_ia_202610_TEMP add (SCHOL_FLAG number (1));

update ls_uvl_inf_ia_202610_TEMP a
   set a.SCHOL_FLAG = 0
 where a.product_code = 'BV-NAUVL04'; --- 10432
commit;

update ls_uvl_inf_ia_202610_TEMP a
   set a.prem_status = null;      --- 1980347
commit;

--- cap nhat premium holiday

create index ls_uvl_inf_ia_202610_TEMP_idx1 on ls_uvl_inf_ia_202610_TEMP(policy_id);
update ls_uvl_inf_ia_202610_TEMP a
   set a.prem_status = 'PREMIUM HOLIDAY'
 where a.holiday_start is not null
   and a.holiday_start <= TO_DATE('31102026', 'ddmmyyyy') ---- doi ngay cuoi thang
   and a.holiday_end is null; ---- 30270
commit;

update ls_uvl_inf_ia_202610_TEMP a
   set a.prem_status = 'PREMIUM HOLIDAY'
 where a.holiday_start is not null
   and a.holiday_start <= TO_DATE('31102026', 'ddmmyyyy') ---- doi ngay cuoi thang
   and a.holiday_end is not null
   and exists (select 1
          from t_contract_master_holiday_indi_202610 b
         where a.policy_id = b.policy_id);
commit;

----- code tao bang ls_uvl_inf_ia_202610

create table ls_uvl_inf_ia_202610 as
(select a.*,
       b.sum_assured as CI_SUM_ASSURED,
       c.sum_assured as FS_SUM_ASSURED,
       a.loading_pc  as SUB_DTH_PC,
       d.loading_pc  as SUB_DTH2_PC,
       b.loading_pc  as SUB_CI_PC,
       c.loading_pc  as SUB_CI2_PC,
       e.loading_pc  as SUB_ACD_X_PC,
       e.sum_assured as ACD_SUM_ASSURED,--Bổ sung thêm
     i.sum_assured as ECD_SUM_ASSURED,
       i.loading_pc  as SUB_ECD_X_PC,
       f.sum_assured as CANCER_SUM_ASSURED,
       f.loading_pc  as SUB_CANCER_X_PC,
       g.sum_assured as HOSPITAL_SUM_ASSURED,
       g.loading_pc  as SUB_HOSPITAL_X_PC,
       h.sum_assured as STROKE_SUM_ASSURED,
       h.loading_pc  as SUB_STROKE_X_PC
  from ls_uvl_inf_ia_202610_TEMP a
  left join ls_summary_202610 b
    on b.policy_code = a.policy_code
   and b.product_code like 'BV-UDR-CI%'
   and b.risk_status = 'Inforce'
  left join ls_summary_202610 c
    on c.policy_code = a.policy_code
   and c.product_code like 'BV-UDR-FS%'
   and c.risk_status = 'Inforce'
  left join ls_summary_202610 d
    on d.policy_code = a.policy_code
   and d.product_code like 'BV-UDR-PW%'
   and d.risk_status = 'Inforce'
  left join ls_summary_202610 e
    on e.policy_code = a.policy_code
   and (e.product_code like 'BV-UDR-ACD%' or e.product_code like 'BV-UDR-TPD1%')
   and e.risk_status = 'Inforce'
    left join ls_summary_202610 f
    on f.policy_code = a.policy_code
   and f.product_code like 'BV-UDR-CAN%'
   and f.risk_status = 'Inforce'
    left join ls_summary_202610 g
    on g.policy_code = a.policy_code
   and g.product_code like 'BV-UDR-MC%'
   and g.risk_status = 'Inforce'
    left join ls_summary_202610 h
    on h.policy_code = a.policy_code
   and h.product_code like 'BV-UDR-STR%'
   and h.risk_status = 'Inforce'
    left join ls_summary_202610 i
    on i.policy_code = a.policy_code
   and i.product_code like 'BV-UDR-ECD%'
   and i.risk_status = 'Inforce');

---- XOA CAC HOP DONG AUVL05 BI TRUNG

delete from ls_uvl_inf_ia_202610 t1
 where t1.rowid > (select min(t2.rowID)
                     from ls_uvl_inf_ia_202610 t2
                    where t1.policy_code = t2.policy_code)
   and t1.policy_code in
       (select policy_code
          from (select t.policy_code
                  from ls_uvl_inf_ia_202610 t
                having count(*) > 1
                 group by t.policy_code)); --- 0
commit;

alter table ls_uvl_inf_ia_202610 add constraint pk_ls_uvl_inf_ia_202610 primary key(policy_code, ITEM_ID);
create index ls_uvl_inf_ia_202610 on ls_uvl_inf_ia_202610(policy_id);

--Update cho truong ACD_SUM_ASSURED cho các trường hợp đặc biệt

update ls_uvl_inf_ia_202610 a set a.ACD_SUM_ASSURED = a.sum_assured where a.ACD_SUM_ASSURED is null and a.product_code in ('BV-NAUVL01', 'BV-NAUVL02', 'BV-NAUVL03', 'BV-NCUVL01');--Các sp cũ có SA của TPD hoặc ACD = SA của HĐC
commit;

update ls_uvl_inf_ia_202610 a set a.ACD_SUM_ASSURED = 0 where a.product_code in ('BV-NAUVL04', 'BV-NCUVL08');--2 sp ko có quyền lợi TPD hoặc ACD
commit;
----- Update Schol reserve cho AUVL04: Cuoi nam tinh lai: 

ALTER TABLE ls_uvl_inf_ia_202610 
ADD (INIT_SCHOL_LAST NUMBER,INIT_SCHOL_RES NUMBER);
 
update ls_uvl_inf_ia_202610 a
   set a.init_schol_last =
       (select b.init_schol_res
          from admin_act.ls_uvl_inf_ia_202609 b -- thay bang thang truoc
         where b.policy_code = a.policy_code
           and b.prod_id = a.prod_id
           and b.prod_id = '1010770')
 where a.prod_id = '1010770'
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c -- thay bang thang truoc
         where a.policy_code = c.policy_code
           and c.prod_id = a.prod_id
           and c.prod_id = '1010770'); ----- 10432
COMMIT;

update ls_uvl_inf_ia_202610 a
   set a.Init_Schol_Last = 0
 where a.Init_Schol_Last is null
   and a.prod_id = '1010770'
   and NOT EXISTS (select *
          from admin_act.ls_uvl_inf_ia_202609 b -- thay bang thang truoc
         where a.policy_code = b.policy_code); ----- 0
COMMIT;

update ls_uvl_inf_ia_202610 a
   set a.init_schol_res = a.init_schol_last * power(1 + (select c.interim_rate
                                       from bvnt_tranvu.bvl_uvl_pen_rate c
                                      where c.prod_id = 1010770
                                        and c.from_date <= TO_DATE('31102026', 'ddmmyyyy')
                                        and c.to_date >= TO_DATE('31102026', 'ddmmyyyy')), 1 / 12) +
                          0.001 * (1 / 12) * a.Fund_Value --sua khi co interim rate moi = 4.0%, tai thang 12 dung declared rate = 4.0%
 where a.prod_id = '1010770'; -- 10432
commit;

---- update lb_last (loyalty bonus at the end of last year) and lb_current of UVL

update ls_uvl_inf_ia_202610 a set a.lb_last = 0; ----- 1980347
commit;

update ls_uvl_inf_ia_202610 a set a.lb_current = 0; ----- 1980347
commit;

---- cap nhat LB cho san pham AUVL01-02-03-04, CUVL01
--Cập nhật LB cuối năm sau khi có LB chốt update ls_uvl_inf_ia_202610 a set a.lb_last = (select b.total_lb from admin_act.lb_uvl_202512 b -- thay thang trc where a.policy_code = b.policy_code) where exists (select * from admin_act.lb_uvl_202512 c -- thay thang trc where a.policy_code = c.policy_code); ----- 1062885 commit;

update ls_uvl_inf_ia_202610 a
   set a.lb_last =
       (select b.lb_current
          from admin_act.ls_uvl_inf_ia_202609 b -- thay thang trc
         where a.policy_code = b.policy_code
           and a.item_id = b.item_id)
 where exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c -- thay thang trc
         where a.policy_code = c.policy_code
           and a.item_id = c.item_id)
           and a.product_code in ('BV-NAUVL01', 'BV-NAUVL02', 'BV-NAUVL03', 'BV-NAUVL04', 'BV-NCUVL01'); ----- 1965899
commit;

update ls_uvl_inf_ia_202610 a set a.lb_last = 0 where a.commencement_date >= TO_DATE('01102026', 'ddmmyyyy') and a.lb_last is null;--HĐ NB không có LB
commit;

update ls_uvl_inf_ia_202610 a
   set a.lb_current = (Case
                        when a.COMMENCEMENT_DATE <
                             TO_DATE('01/10/2016', 'dd/mm/yyyy') then /*giu nguyen ngay*/
                        /*lb_current=*/
                         a.lb_last *  power(1 + (select case when to_char(TO_DATE('31102026', 'ddmmyyyy'), 'DDMM') = '3112' then c.declared_rate else c.interim_rate end
                                       from bvnt_tranvu.bvl_uvl_pen_rate c
                                      where c.prod_id = a.prod_id
                                        and c.from_date <= TO_DATE('31102026', 'ddmmyyyy')
                                        and c.to_date >= TO_DATE('31102026', 'ddmmyyyy')), 1 / 12) +
                         0.005 * (1 / 12) * a.Fund_Value
                        else
                        /*lb_current=*/
                         a.lb_last *  power(1 + (select case when to_char(TO_DATE('31102026', 'ddmmyyyy'), 'DDMM') = '3112' then c.declared_rate else c.interim_rate end
                                       from bvnt_tranvu.bvl_uvl_pen_rate c
                                      where c.prod_id = a.prod_id
                                        and c.from_date <= TO_DATE('31102026', 'ddmmyyyy')
                                        and c.to_date >= TO_DATE('31102026', 'ddmmyyyy')), 1 / 12) +
                         0.005 * 
                         (least(1,
                                admin_act.pol_month(a.COMMENCEMENT_DATE,
                                                    TO_DATE('31102026', 'ddmmyyyy') --sua thanh valuation date
                                                    )) / 12) * a.Fund_Value
                      end)
                      where a.product_code in ('BV-NAUVL01', 'BV-NAUVL02', 'BV-NAUVL03', 'BV-NAUVL04', 'BV-NCUVL01');
commit;

--Reset LB current for CUVL01 = 0 at 10th, 15th, 20th, 25th... of each month
update ls_uvl_inf_ia_202610 a
   set a.lb_current = 0
 where a.product_code = 'BV-NCUVL01'
   and bvnt_nguyenxuanky.fn_is_lb_due(a.product_code,
                                      a.commencement_date,
                                      TO_DATE('31102026', 'ddmmyyyy')) = 1;

----- cap nhat LB cho san pham AUVL06 va AUVL08
update ls_uvl_inf_ia_202610 a
   set a.lb_last = 0, a.lb_current = 0
 WHERE A.PRODUCT_CODE in ('BV-NAUVL06', 'BV-NAUVL08'); --- 5798
commit;

----- cap nhat LB cho san pham AUVL05
----- cap nhat truong INIT_AVG_PAV (PAV trung binh de tinh LB) cho san pham AUVL05

alter table ls_uvl_inf_ia_202610 add (INIT_AVG_PAV number, POL_MONTH number);

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV =
       (select b.INIT_AVG_PAV
          from admin_act.ls_uvl_inf_ia_202609 b
         where a.policy_code = b.policy_code
           and a.product_code = b.product_code)
 where a.product_code = 'BV-NAUVL05'
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code
           and a.product_code = c.product_code); --- 754892
commit;

  update ls_uvl_inf_ia_202610 a
     set a.POL_MONTH =
         (select b.POL_MONTH + 1
            from admin_act.ls_uvl_inf_ia_202609 b
           where a.policy_code = b.policy_code
             and a.product_code = b.product_code)
   where a.product_code = 'BV-NAUVL05'
     and exists (select *
            from admin_act.ls_uvl_inf_ia_202609 c
           where a.policy_code = c.policy_code
             and a.product_code = c.product_code); --- 754892
  commit;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV = 0
 where a.INIT_AVG_PAV is null
   and a.product_code = 'BV-NAUVL05'; --- 4424
commit;

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = ceil(months_between(TO_DATE('31102026', 'ddmmyyyy'), --- thay doi ngay cuoi thang
                                    a.commencement_date))
 where a.product_code = 'BV-NAUVL05' and a.POL_MONTH is null; --- 4424
commit;
   
update ls_uvl_inf_ia_202610 a
set a.POL_MONTH = 1
where a.pol_month = 0
   and a.product_code = 'BV-NAUVL05'; -- 0

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV = (nvl(a.INIT_AVG_PAV, 0) * (case
                          when a.POL_MONTH <= 120 then
                           a.POL_MONTH - 1                        -- Number of accumulated months before the current month
                                                                  -- during the first 10-year loyalty bonus period
                        
                          when mod(a.POL_MONTH - 120, 60) = 0 then
                           60 - 1                                 -- Number of accumulated months before the current month
                                                                  -- at the end of each subsequent 5-year loyalty bonus period
                        
                          else
                           mod(a.POL_MONTH - 120, 60) - 1         -- Number of accumulated months before the current month
                                                                  -- within the current 5-year loyalty bonus period
                        end) + nvl(a.fund_value, 0)) / (case
                          when a.POL_MONTH <= 120 then
                           a.POL_MONTH
                        
                          when mod(a.POL_MONTH - 120, 60) = 0 then
                           60
                        
                          else
                           mod(a.POL_MONTH - 120, 60)
                        end)
 where a.product_code = 'BV-NAUVL05';
commit;

update ls_uvl_inf_ia_202610 a
   set a.lb_current = (a.INIT_AVG_PAV * (case
                        when a.POL_MONTH <= 120 then
                         a.POL_MONTH
                      
                        when mod(a.POL_MONTH - 120, 60) = 0 then
                         60
                      
                        else
                         mod(a.POL_MONTH - 120, 60)
                      end)) * admin_act.lb_rate_AUVL05(a.prem_term,
                                                       a.bene_term,
                                                       a.pol_month) / (CASE
           WHEN a.POL_MONTH <= 120 THEN 120
           ELSE 60
        END)
 where a.product_code = 'BV-NAUVL05';
commit;

--Reset LB current for AUVL05 = 0 at 10th, 15th, 20th, 25th... of each month
update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV = 0,
       a.lb_current   = 0
 where a.product_code = 'BV-NAUVL05'
   and bvnt_nguyenxuanky.fn_is_lb_due(
           a.product_code,
           a.commencement_date,
           TO_DATE('31102026', 'ddmmyyyy')) = 1;
commit;

--Cập nhật LB cho CUVL02-03-05
----- cap nhat truong INIT_AVG_PAV (PAV trung binh de tinh LB) cho san pham CUVL02-03-05

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV =
       (select b.INIT_AVG_PAV
          from admin_act.ls_uvl_inf_ia_202609 b
         where a.policy_code = b.policy_code
           and a.product_code = b.product_code)
 where a.product_code in ('BV-NCUVL02', 'BV-NCUVL03','BV-NCUVL05')
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code
           and a.product_code = c.product_code); --- 182009
commit;

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = 2
 where a.product_code in ('BV-NCUVL02', 'BV-NCUVL03','BV-NCUVL05')
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code
           and a.product_code = c.product_code); --- 182009
commit;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV = 0
 where a.INIT_AVG_PAV is null
   and a.product_code in ('BV-NCUVL02', 'BV-NCUVL03','BV-NCUVL05'); --- 1451
commit;

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = months_between(TO_DATE('31102026', 'ddmmyyyy'), --- thay doi ngay cuoi thang
                                    a.commencement_date)
 where a.product_code in ('BV-NCUVL02', 'BV-NCUVL03','BV-NCUVL05'); --- 183460
commit;

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = 1
 where a.pol_month = 0
   and a.product_code in ('BV-NCUVL02', 'BV-NCUVL03','BV-NCUVL05'); --- 0
commit;


update ls_uvl_inf_ia_202610 a
   set a.pol_month = ceil(a.pol_month)
 where a.product_code in ('BV-NCUVL02', 'BV-NCUVL03', 'BV-NCUVL05'); --- 183460
commit;

-- Cap nhat INIT_AVG_PAV theo ky xet thuong 5 nam hien tai
update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV = (nvl(a.INIT_AVG_PAV, 0) * (case
                          when mod(a.POL_MONTH, 60) = 0 then
                           60 - 1
                        -- Accumulated months before the current month
                        -- at the end of the current 5-year loyalty bonus period
                        
                          else
                           mod(a.POL_MONTH, 60) - 1
                        -- Accumulated months before the current month
                        -- within the current 5-year loyalty bonus period
                        end) + nvl(a.fund_value, 0)) / (case
                          when mod(a.POL_MONTH, 60) = 0 then
                           60
                        -- Final month of the current 5-year loyalty bonus period
                        
                          else
                           mod(a.POL_MONTH, 60)
                        -- Accumulated months including the current month
                        -- within the current 5-year loyalty bonus period
                        end)
 where a.product_code in ('BV-NCUVL02', 'BV-NCUVL03', 'BV-NCUVL05');

commit;

-- Tinh LB_CURRENT
update ls_uvl_inf_ia_202610 a
   set a.lb_current = (a.INIT_AVG_PAV * (case
                        when mod(a.POL_MONTH, 60) = 0 then
                         60
                        else
                         mod(a.POL_MONTH, 60)
                      end)) * 5 / (100 * 60)
 where a.product_code in ('BV-NCUVL02', 'BV-NCUVL03', 'BV-NCUVL05');

commit;

-- Reset tai thang tra thuong
update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV = 0, a.lb_current = 0
 where a.product_code in ('BV-NCUVL02', 'BV-NCUVL03', 'BV-NCUVL05')
   and bvnt_nguyenxuanky.fn_is_lb_due(a.product_code,
                                      a.commencement_date,
                                      TO_DATE('31102026', 'ddmmyyyy')) = 1;
commit;

--Cập nhật topup_prem cho AUVL08, CUVL06, CUVL08, AUVL09
alter table ls_uvl_inf_ia_202610 add topup_prem number;
create table ls_prem_layer_202610_temp as select * from user_act.ls_prem_layer_202610 a;
create index ls_prem_layer_202610_temp on ls_prem_layer_202610_temp(item_id);

update ls_uvl_inf_ia_202610 a
   set a.topup_prem =
       (select b.annual_prem
          from ls_prem_layer_202610_temp b
         where a.item_id = b.item_id
           and b.prem_type = 'Regular Top Up'
           and b.prem_paid > 0)
 where exists (select *
          from ls_prem_layer_202610_temp b
         where a.item_id = b.item_id
           and b.prem_type = 'Regular Top Up')
 and a.product_code in ('BV-NAUVL08', 'BV-NCUVL06', 'BV-NCUVL08', 'BV-NAUVL09');--814
commit;

drop table ls_prem_layer_202610_temp;

--Cập nhật fund_value của topup và basic
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_cnt
      FROM user_tables
     WHERE table_name = UPPER('LS_ADHOC_FUND_TRANS_202610');

    IF v_cnt = 0 THEN
        EXECUTE IMMEDIATE q'[
            CREATE TABLE ls_adhoc_fund_trans_202610 AS
            SELECT ft.trans_id,
                   ft.policy_id,
                   ft.related_id,
                   ft.fund_code,
                   ft.pricing_effective_date,
                   cdt.type_name,
                   ft.trans_amount,
                   ft.deal_time,
                   ft.record_time,
                   ft.trans_units,
                   DECODE(cdt.buy_sell, 2, 'Y', 'N') AS buy_sell,
                   fta.prem_type
              FROM ggebao.t_fund_trans ft,
                   ggebao.t_fund_trans_apply fta,
                   ggebao.t_capital_distri_type cdt
             WHERE ft.apply_id = fta.apply_id
               AND fta.distri_type = cdt.distri_type
               AND TRUNC(ft.deal_time) >= TO_DATE('01102026', 'ddmmyyyy')
               AND TRUNC(ft.deal_time) <= TO_DATE('31102026', 'ddmmyyyy')
        ]';

        EXECUTE IMMEDIATE q'[
            CREATE INDEX ls_adhoc_fund_trans_202610_idx1
                ON ls_adhoc_fund_trans_202610(policy_id)
        ]';
    END IF;
END;

alter table ls_uvl_inf_ia_202610 add fund_value_topup number;

merge into ls_uvl_inf_ia_202610 b
using (
    select policy_id,
           sum(trans_units *
               case
                   when buy_sell = 'Y' then -1
                   else 1
               end) as fund_value_topup
      from ls_adhoc_fund_trans_202610
     where prem_type in ('3', '4')
     group by policy_id
) a
on (a.policy_id = b.policy_id)
when matched then
    update
       set b.fund_value_topup = a.fund_value_topup
     where b.product_code in ('BV-NAUVL08', 'BV-NCUVL06', 'BV-NCUVL08','BV-NAUVL09');
     
update ls_uvl_inf_ia_202610 a
   set a.fund_value_topup =
       nvl(a.fund_value_topup, 0) +
       nvl((select b.fund_value_topup
              from admin_act.ls_uvl_inf_ia_202609 b
             where b.policy_code = a.policy_code
             and b.item_id = a.item_id), 0) /
       (select p.price
          from admin_act.ls_unitprice p
         where p.fund_code = 'UV02'
           and p.price_date = TO_DATE('01102026', 'ddmmyyyy') - 1)
 where a.product_code in ('BV-NAUVL08', 'BV-NCUVL06', 'BV-NCUVL08');

update ls_uvl_inf_ia_202610 a
   set a.fund_value_topup = a.fund_value_topup *
                            (select b.price
                               from admin_act.ls_unitprice b
                              where b.fund_code = 'UV02'
                                and b.price_date = TO_DATE('31102026', 'ddmmyyyy')) --Đổi ngày cuối tháng
                            where a.total_topup_paid > 0 and
                            a.product_code in ('BV-NAUVL08', 'BV-NCUVL06', 'BV-NCUVL08','BV-NAUVL09');
commit;--852

alter table ls_uvl_inf_ia_202610 add fund_value_basic number;
update ls_uvl_inf_ia_202610 a
   set a.fund_value_basic = a.fund_value - nvl(a.fund_value_topup,0)
 where a.product_code in ('BV-NAUVL08', 'BV-NCUVL06', 'BV-NCUVL08', 'BV-NAUVL09');
commit;--9833

-- cap nhat truong INIT_AVG_PAV_TOPUP (PAV trung binh de tinh LB) cho san pham CUVL06
alter table ls_uvl_inf_ia_202610 add INIT_AVG_PAV_TOPUP number;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_TOPUP = (select c.INIT_AVG_PAV_TOPUP
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code)
 where a.product_code in ('BV-NCUVL06')
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code); 
commit;

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = 2
 where a.product_code in ('BV-NCUVL06')
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code); --- 
commit;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_TOPUP = 0
 where a.INIT_AVG_PAV_TOPUP is null
   and a.product_code in ('BV-NCUVL06'); ---
commit;--8502

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = months_between(TO_DATE('31102026', 'ddmmyyyy'), --- thay doi ngay cuoi thang
                                    a.commencement_date)
 where a.product_code in ('BV-NCUVL06'); ---
commit;--8545

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = 1
 where a.pol_month = 0
   and a.product_code in ('BV-NCUVL06'); --- 0
commit;--204

select *
  from ls_uvl_inf_ia_202610 a
 where a.pol_month = 0
   and a.product_code in ('BV-NCUVL06'); --- 0

update ls_uvl_inf_ia_202610 a
   set a.pol_month = ceil(a.pol_month)
 where a.product_code in ('BV-NCUVL06'); ---
commit;--8545

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_TOPUP = (nvl(a.INIT_AVG_PAV_TOPUP, 0) * (case
                                when mod(a.POL_MONTH, 60) = 0 then
                                 60 - 1
                                else
                                 mod(a.POL_MONTH, 60) - 1
                              end) + nvl(a.fund_value_topup, 0)) / (case
                                when mod(a.POL_MONTH, 60) = 0 then
                                 60
                                else
                                 mod(a.POL_MONTH, 60)
                              end)
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH <= 240;

commit;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_TOPUP = 0
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH > 240;

commit;

----- cap nhat LB cho san pham CUVL06
alter table ls_uvl_inf_ia_202610 add LB_CURRENT_TOPUP number;

update ls_uvl_inf_ia_202610 a
   set a.LB_CURRENT_TOPUP = (a.INIT_AVG_PAV_TOPUP * (case
                              when mod(a.POL_MONTH, 60) = 0 then
                               60
                              else
                               mod(a.POL_MONTH, 60)
                            end)) * 1 / (100 * 60)
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH <= 240;

commit;

update ls_uvl_inf_ia_202610 a
   set a.LB_CURRENT_TOPUP = 0
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH > 240;

commit;

-- Reset tai thang tra thuong: nam 5, 10, 15, 20

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_TOPUP = 0, a.LB_CURRENT_TOPUP = 0
 where a.product_code = 'BV-NCUVL06'
   and bvnt_nguyenxuanky.fn_is_lb_due(a.product_code,
                                      a.commencement_date,
                                      TO_DATE('31102026', 'ddmmyyyy')) = 1;

commit;

-- cap nhat truong INIT_AVG_PAV_BASIC (PAV trung binh de tinh LB) cho san pham CUVL06
alter table ls_uvl_inf_ia_202610 add INIT_AVG_PAV_BASIC number;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = (select c.INIT_AVG_PAV_BASIC
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code)
 where a.product_code in ('BV-NCUVL06')
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code); --- 
commit;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = (nvl(a.INIT_AVG_PAV_BASIC, 0) * (case
                                when mod(a.POL_MONTH, 60) = 0 then
                                 60 - 1
                                else
                                 mod(a.POL_MONTH, 60) - 1
                              end) + nvl(a.fund_value_basic, 0)) / (case
                                when mod(a.POL_MONTH, 60) = 0 then
                                 60
                                else
                                 mod(a.POL_MONTH, 60)
                              end)
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH <= 240;

commit;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = 0
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH > 240;

commit;

----- cap nhat LB cho san pham CUVL06
alter table ls_uvl_inf_ia_202610 add LB_CURRENT_basic number;

update ls_uvl_inf_ia_202610 a
   set a.LB_CURRENT_BASIC = (a.INIT_AVG_PAV_BASIC * (case
                              when mod(a.POL_MONTH, 60) = 0 then
                               60
                              else
                               mod(a.POL_MONTH, 60)
                            end)) * 1 / (100 * 60)
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH <= 240;

commit;

update ls_uvl_inf_ia_202610 a
   set a.LB_CURRENT_BASIC = 0
 where a.product_code = 'BV-NCUVL06'
   and a.POL_MONTH > 240;

commit;

-- Reset tai thang tra thuong: nam 5, 10, 15, 20

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = 0, a.LB_CURRENT_BASIC = 0
 where a.product_code = 'BV-NCUVL06'
   and bvnt_nguyenxuanky.fn_is_lb_due(a.product_code,
                                      a.commencement_date,
                                      TO_DATE('31102026', 'ddmmyyyy')) = 1;

commit;

-- cap nhat truong INIT_AVG_PAV_BASIC (PAV trung binh de tinh LB) cho san pham CUVL08

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = (select c.INIT_AVG_PAV_BASIC
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code)
 where a.product_code in ('BV-NCUVL08')
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code); 
commit;

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = 2
 where a.product_code in ('BV-NCUVL08')
   and exists (select *
          from admin_act.ls_uvl_inf_ia_202609 c
         where a.policy_code = c.policy_code); --- 
commit;

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = 0
 where a.INIT_AVG_PAV_BASIC is null
   and a.product_code in ('BV-NCUVL08'); ---
commit;--8502

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = months_between(TO_DATE('31102026', 'ddmmyyyy'), --- thay doi ngay cuoi thang
                                    a.commencement_date)
 where a.product_code in ('BV-NCUVL08'); ---
commit;--8545

update ls_uvl_inf_ia_202610 a
   set a.POL_MONTH = 1
 where a.pol_month = 0
   and a.product_code in ('BV-NCUVL08'); --- 0
commit;--204

select *
  from ls_uvl_inf_ia_202610 a
 where a.pol_month = 0
   and a.product_code in ('BV-NCUVL08'); --- 0

update ls_uvl_inf_ia_202610 a
   set a.pol_month = ceil(a.pol_month)
 where a.product_code in ('BV-NCUVL08'); ---
commit;--8545

-- Cap nhat INIT_AVG_PAV_BASIC theo tung chu ky 5 nam

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = (nvl(a.INIT_AVG_PAV_BASIC, 0) * (case
                                when mod(a.POL_MONTH, 60) = 0 then
                                 60 - 1
                                else
                                 mod(a.POL_MONTH, 60) - 1
                              end) + nvl(a.fund_value_basic, 0)) / (case
                                when mod(a.POL_MONTH, 60) = 0 then
                                 60
                                else
                                 mod(a.POL_MONTH, 60)
                              end)
 where a.product_code = 'BV-NCUVL08';

commit;

-- Cap nhat LB_CURRENT_BASIC cho CUVL08
-- Rate:
-- Nam 5  : 2%
-- Nam 10 : 4%
-- Nam 15 : 6%
-- Nam 20 tro di va moi 5 nam sau do: 8%

update ls_uvl_inf_ia_202610 a
   set a.LB_CURRENT_BASIC = (a.INIT_AVG_PAV_BASIC * (case
                              when mod(a.POL_MONTH, 60) = 0 then
                               60
                              else
                               mod(a.POL_MONTH, 60)
                            end)) * (case
                              when a.POL_MONTH <= 60 then
                               2
                              when a.POL_MONTH <= 120 then
                               4
                              when a.POL_MONTH <= 180 then
                               6
                              else
                               8
                            end) / (100 * 60)
 where a.product_code = 'BV-NCUVL08';

commit;

-- Reset tai thang tra thuong: nam 5, 10, 15, 20 va moi 5 nam sau do

update ls_uvl_inf_ia_202610 a
   set a.INIT_AVG_PAV_BASIC = 0, a.LB_CURRENT_BASIC = 0
 where a.product_code = 'BV-NCUVL08'
   and bvnt_nguyenxuanky.fn_is_lb_due(a.product_code,
                                      a.commencement_date,
                                      TO_DATE('31102026', 'ddmmyyyy')) = 1;

commit;

-- COI Refund for CUVL08
alter table ls_uvl_inf_ia_202610 add COI_ACCUM number;

--Use COI_ACCUM (t) = COI_ACUMM (t-1) + COI (t)
merge into ls_uvl_inf_ia_202610 a
using (select policy_id,
              sum(trans_amount * case
                    when buy_sell = 'Y' then
                     -1
                    else
                     1
                  end) * -1 as coi_in_month
         from ls_adhoc_fund_trans_202610
        where type_name = 'Insurance Charge'
        group by policy_id) t
on (a.policy_id = t.policy_id)
when matched then
  update
     set a.COI_ACCUM = nvl((select b.COI_ACCUM
                             from admin_act.ls_uvl_inf_ia_202609 b
                            where b.policy_code = a.policy_code
                            and b.item_id = a.item_id),
                           0) + nvl(t.coi_in_month, 0)
   where a.product_code = 'BV-NCUVL08';
commit;

--Reset COI_ACCUM (t) = 0 at 5th and 10th annivesary date
update ls_uvl_inf_ia_202610 a
   set a.COI_ACCUM = 0
 where a.product_code = 'BV-NCUVL08'
   and trunc(TO_DATE('31102026', 'ddmmyyyy'), 'MM') in
       (trunc(add_months(a.commencement_date, 5 * 12), 'MM'),
        trunc(add_months(a.commencement_date, 10 * 12), 'MM'));
commit;

alter table ls_uvl_inf_ia_202610 add COI_REF_RES number;

--Reserve for COI refund = (1) COI_ACCUM in first 5 years * 0.5 * Months inforce in first 5 years / 60 or (2) COI_ACCUM in second 5 years * 1 * Month inforce in first 5 years / 60
update ls_uvl_inf_ia_202610 a
   set a.COI_REF_RES = case
                         when admin_act.pol_year(a.commencement_date, TO_DATE('31102026', 'ddmmyyyy')) <= 5 then
                          nvl(a.COI_ACCUM, 0) * 0.5 *
                          LEAST(60, GREATEST(0, NVL(a.pol_month, 0))) / 60
                       
                         when admin_act.pol_year(a.commencement_date, TO_DATE('31102026', 'ddmmyyyy')) <= 10 then
                          nvl(a.COI_ACCUM, 0) *
                          LEAST(60, GREATEST(0, NVL(a.pol_month, 0) - 60)) / 60
                         else
                          0
                       end
 where a.product_code = 'BV-NCUVL08';
commit;

-- cap nhat truong INIT_AVG_PAV_BASIC (PAV trung binh de tinh quyền lợi đáo hạn cho basic) cho san pham AUVL09

update ls_uvl_inf_ia_202610 a
   set a.init_avg_pav_basic =
       (select c.init_avg_pav_basic
          from admin_act.ls_uvl_inf_ia_202609 c
         where c.policy_code = a.policy_code)
 where a.product_code = 'BV-NAUVL09';

commit;

update ls_uvl_inf_ia_202610 a
   set a.pol_month = greatest(1,
                              ceil(months_between(TO_DATE('31102026', 'ddmmyyyy'), a.commencement_date)))
 where a.product_code = 'BV-NAUVL09';

commit;

update ls_uvl_inf_ia_202610 a
   set a.init_avg_pav_basic =
       (nvl(a.init_avg_pav_basic, 0) * (a.pol_month - 1) +
       nvl(a.fund_value, 0)) / a.pol_month
 where a.product_code = 'BV-NAUVL09';
commit;

-- Cap nhat truong INIT_MB_RES_B cho AUVL09
-- Ty le thuong dao han tai khoan co ban
-- = Ty le thuong co ban + Ty le thuong gia tang
alter table ls_uvl_inf_ia_202610 add INIT_MB_RES_B number;
update ls_uvl_inf_ia_202610 a
   set a.INIT_MB_RES_B =
       a.init_avg_pav_basic *
       (
           case
               when a.bene_term = 10 then 0.075
               when a.bene_term between 11 and 14 then 0.070
               when a.bene_term between 15 and 18 then 0.080
               when a.bene_term = 19 then 0.110
               when a.bene_term = 20 then 0.120
               else 0
           end
           +
           case
               when nvl(a.ann_commit_prem, 0) < 20000000 then 0
               when nvl(a.ann_commit_prem, 0) < 30000000 then 0.010
               when nvl(a.ann_commit_prem, 0) < 50000000 then 0.015
               when nvl(a.ann_commit_prem, 0) < 70000000 then 0.020
               when nvl(a.ann_commit_prem, 0) < 100000000 then 0.025
               else 0.030
           end
       ) / (a.bene_term * 12)
 where a.product_code = 'BV-NAUVL09';

commit;

-- Reset after maturity
update ls_uvl_inf_ia_202610 a
   set a.init_avg_pav_basic = 0, a.INIT_MB_RES_B = 0
 where a.product_code = 'BV-NAUVL09'
   and trunc(TO_DATE('31102026', 'ddmmyyyy'), 'MM') >=
       trunc(add_months(a.commencement_date, a.bene_term * 12), 'MM');
commit;

-- cap nhat truong INIT_AVG_PAV_TOPUP (PAV trung binh de tinh quyền lợi đáo hạn cho topup) cho san pham AUVL09
update ls_uvl_inf_ia_202610 a
set a.init_avg_pav_topup =
(
    select c.init_avg_pav_topup
    from admin_act.ls_uvl_inf_ia_202609 c
    where c.policy_code = a.policy_code
)
where a.product_code = 'BV-NAUVL09';

commit;


update ls_uvl_inf_ia_202610 a
set a.pol_month = greatest(
                       1,
                       ceil(months_between(TO_DATE('31102026', 'ddmmyyyy'), a.commencement_date))
                   )
where a.product_code = 'BV-NAUVL09';

commit;

update ls_uvl_inf_ia_202610 a
set a.init_avg_pav_topup =
(
    nvl(a.init_avg_pav_topup,0) * (a.pol_month - 1)
    + nvl(a.fund_value_topup,0)
)
/
a.pol_month
where a.product_code = 'BV-NAUVL09';

commit;

--Cập nhật trường INIT_MB_RES_T cho AUVL09
alter table ls_uvl_inf_ia_202610 add INIT_MB_RES_T number;
update ls_uvl_inf_ia_202610 a
set a.INIT_MB_RES_T =
(
    a.init_avg_pav_topup *
    case
        when a.bene_term = 10 then 0.075
        when a.bene_term between 11 and 14 then 0.070
        when a.bene_term between 15 and 18 then 0.080
        when a.bene_term = 19 then 0.110
        when a.bene_term = 20 then 0.120
        else 0
    end
) / (a.bene_term * 12)
where a.product_code = 'BV-NAUVL09';

commit;

-- Reset after maturity

update ls_uvl_inf_ia_202610 a
set a.init_avg_pav_topup = 0,
    a.INIT_MB_RES_T = 0
where a.product_code = 'BV-NAUVL09'
and trunc(TO_DATE('31102026', 'ddmmyyyy'),'MM') >= trunc(add_months(a.commencement_date,
                                       a.bene_term * 12),'MM');
commit;

--Kiểm tra điều kiện nhận bonus
alter table ls_uvl_inf_ia_202610 add MB_check number;
--MB_check = 1 when Ko thỏa mãn: Phí bảo hiểm cơ bản của mỗi kỳ đóng phí bảo hiểm trong toàn bộ Thời hạn hợp đồng được đóng đầy đủ trong thời hạn không quá 60 ngày kể từ ngày đến hạn đóng phí bảo hiểm và phải được đóng trước khi kết thúc Thời hạn hợp đồng;  
--MB_check = 2 when Ko thỏa mãn:Hợp đồng chưa từng bị chấm dứt hiệu lực;  --2.1: ko có trạng thái Inforce trong tháng trước, 2.2 ko tìm thấy trong bảng tháng trước, cần kiểm tra bằng tay thêm
--MB_check = 3 when Ko thỏa mãn:Hợp đồng chưa từng rút một phần Giá trị Tài khoản Cơ bản.
--MB_check = 4 when normal policy

update ls_uvl_inf_ia_202610 a
   set MB_check =
       (select b.MB_check
          from admin_act.ls_uvl_inf_ia_202609 b
         where a.item_id = b.item_id)
 where exists (select *
          from admin_act.ls_uvl_inf_ia_202609 b
         where a.item_id = b.item_id
           and b.MB_check in (1, 2, 3))
   and a.product_code = 'BV-NAUVL09';
commit;

/* ============================================================
   CHECK MATURITY BONUS - PREMIUM PAYMENT CONDITION

   MB_check = 1 nếu tồn tại ít nhất 1 kỳ phí mà:

   Gross Basic Premium thực đóng đến payment_deadline
   <
   Gross Basic Premium phải đóng lũy kế đến kỳ đó.

   payment_deadline
   = min(due_date + 60 ngày, maturity_date)

   Gross Premium tại deadline
   =
   total_prem_paid cuối tháng trước
   +
   Gross Premium reverse từ NIP tháng hiện tại đến deadline.
   ============================================================ */

update ls_uvl_inf_ia_202610 a
   set a.MB_check = 1
 where a.MB_check is null
   and a.product_code = 'BV-NAUVL09'
   and exists
       (
           with

/* ============================================================
   1. Policy information
   ============================================================ */
           policy_base as
           (
               select
                   x.policy_id,
                   x.commencement_date,
                   x.bene_term,
                   x.charge_type,
                   x.ann_commit_prem,

                   /* Gross Basic Premium luy ke den cuoi thang truoc */
                   nvl(p.total_prem_paid, 0) as total_prem_paid_pre,

                   /* Policy maturity date */
                   add_months(
                       x.commencement_date,
                       12 * x.bene_term
                   ) as maturity_date,

                   /* Number of months between premium due dates */
                   case
                       when upper(x.charge_type) = 'ANNUAL' then 12
                       when upper(x.charge_type) = 'SEMI-ANNUAL' then 6
                       when upper(x.charge_type) = 'QUARTERLY' then 3
                       when upper(x.charge_type) = 'MONTHLY' then 1
                   end as freq_month,

                   /* Number of premium installments per year */
                   case
                       when upper(x.charge_type) = 'ANNUAL' then 1
                       when upper(x.charge_type) = 'SEMI-ANNUAL' then 2
                       when upper(x.charge_type) = 'QUARTERLY' then 4
                       when upper(x.charge_type) = 'MONTHLY' then 12
                   end as freq

               from ls_uvl_inf_ia_202610 x

               left join admin_act.ls_uvl_inf_ia_202609 p
                 on p.policy_id = x.policy_id

               where x.product_code = 'BV-NAUVL09'
                 and x.MB_check is null
           ),


/* ============================================================
   2. Generate premium due dates
   ============================================================ */
           due_schedule as
           (
               select
                   p.*,
                   n.seq,

                   add_months(
                       p.commencement_date,
                       n.seq * p.freq_month
                   ) as due_date,

                   (n.seq + 1)
                       * p.ann_commit_prem
                       / p.freq
                       as cumulative_prem_required

               from policy_base p

               cross join
               (
                   select level - 1 as seq
                     from dual
                   connect by level <= 240
               ) n

               where add_months(
                         p.commencement_date,
                         n.seq * p.freq_month
                     ) < p.maturity_date
           ),


/* ============================================================
   3. Determine payment deadline

   Chỉ kiểm tra deadline phát sinh trong tháng hiện tại:
       previous EOM < deadline <= current EOM
   ============================================================ */
           due_deadline as
           (
               select
                   d.*,

                   least(
                       d.due_date + 60,
                       d.maturity_date
                   ) as payment_deadline

               from due_schedule d

               where least(
                         d.due_date + 60,
                         d.maturity_date
                     ) > last_day(add_months(TO_DATE('31102026', 'ddmmyyyy'), -1))

                 and least(
                         d.due_date + 60,
                         d.maturity_date
                     ) <= TO_DATE('31102026', 'ddmmyyyy')
           ),


/* ============================================================
   4. Net Investment Premium in current month up to deadline
   ============================================================ */
           nip_at_deadline as
           (
               select
                   d.policy_id,
                   d.seq,
                   d.due_date,
                   d.payment_deadline,
                   d.cumulative_prem_required,
                   d.ann_commit_prem,
                   d.bene_term,
                   d.total_prem_paid_pre,

                   nvl(
                       sum(t.trans_amount),
                       0
                   ) as current_month_nip

               from due_deadline d

               left join ls_adhoc_fund_trans_202610 t
                 on t.policy_id = d.policy_id
                and t.type_name = 'Net Investment Premium'
                and t.prem_type = 2

                /* Transaction after previous EOM */
                and t.pricing_effective_date >
                    last_day(add_months(TO_DATE('31102026', 'ddmmyyyy'), -1))

                /* Transaction no later than deadline */
                and t.pricing_effective_date <=
                    d.payment_deadline

                /* Premium must be paid before maturity */
                and t.pricing_effective_date <
                    d.maturity_date

               group by
                   d.policy_id,
                   d.seq,
                   d.due_date,
                   d.payment_deadline,
                   d.cumulative_prem_required,
                   d.ann_commit_prem,
                   d.bene_term,
                   d.total_prem_paid_pre
           ),


/* ============================================================
   5. Initial Charge rate by premium year
   ============================================================ */
           prem_year_rate as
           (
               select
                   p.policy_id,
                   p.ann_commit_prem,
                   p.bene_term,
                   p.total_prem_paid_pre,
                   y.prem_year,

                   case
                       when y.prem_year = 1 then 0.50

                       when y.prem_year = 2 then 0.30

                       when y.prem_year between 3 and 5 then 0.20

                       when y.prem_year between 6
                                            and least(
                                                    10,
                                                    p.bene_term - 5
                                                )
                       then 0.02

                       else 0
                   end as ic_rate

               from policy_base p

               cross join
               (
                   select level as prem_year
                     from dual
                   connect by level <= 20
               ) y
           ),


/* ============================================================
   6. Remaining Gross Premium capacity from beginning of month
   ============================================================ */
           prem_year_remaining as
           (
               select
                   r.*,

                   greatest(
                       0,

                       r.prem_year * r.ann_commit_prem

                       -

                       greatest(
                           r.total_prem_paid_pre,
                           (r.prem_year - 1)
                               * r.ann_commit_prem
                       )
                   ) as gross_capacity_remaining

               from prem_year_rate r
           ),


/* ============================================================
   7. Convert remaining Gross capacity to NIP capacity
   ============================================================ */
           nip_capacity as
           (
               select
                   r.*,

                   r.gross_capacity_remaining
                       * (1 - r.ic_rate)
                       as nip_capacity_remaining,

                   nvl(
                       sum(
                           r.gross_capacity_remaining
                           * (1 - r.ic_rate)
                       )
                       over
                       (
                           partition by r.policy_id
                           order by r.prem_year
                           rows between unbounded preceding
                                    and 1 preceding
                       ),
                       0
                   ) as cumulative_nip_before

               from prem_year_remaining r
           ),


/* ============================================================
   8. Reverse current-month NIP to Gross Premium
   ============================================================ */
           current_month_gross as
           (
               select
                   n.policy_id,
                   n.seq,
                   n.due_date,
                   n.payment_deadline,
                   n.cumulative_prem_required,
                   n.total_prem_paid_pre,

                   sum(
                       case
                           when n.current_month_nip
                                <= c.cumulative_nip_before
                           then
                               0

                           else
                               least(
                                   n.current_month_nip
                                   - c.cumulative_nip_before,
                                   c.nip_capacity_remaining
                               )
                               /
                               (1 - c.ic_rate)
                       end
                   ) as current_month_gross_prem

               from nip_at_deadline n

               join nip_capacity c
                 on c.policy_id = n.policy_id

               group by
                   n.policy_id,
                   n.seq,
                   n.due_date,
                   n.payment_deadline,
                   n.cumulative_prem_required,
                   n.total_prem_paid_pre
           ),


/* ============================================================
   9. Gross Premium actually paid at payment deadline
   ============================================================ */
           gross_at_deadline as
           (
               select
                   g.*,

                   nvl(g.total_prem_paid_pre, 0)
                   +
                   nvl(g.current_month_gross_prem, 0)
                   as cumulative_gross_prem

               from current_month_gross g
           )


/* ============================================================
   10. Violation check

   Correlate với policy đang được UPDATE tại đây,
   không correlate bên trong policy_base.
   ============================================================ */
           select 1
             from gross_at_deadline g
            where g.policy_id = a.policy_id

              and round(
                      nvl(g.cumulative_gross_prem, 0),
                      0
                  )
                  <
                  round(
                      g.cumulative_prem_required,
                      0
                  )

              and rownum = 1
       );

commit;

/* MB_check = 2: HĐ đã từng bị chấm dứt hiệu lực
   Chỉ bắt đầu kiểm tra từ tháng sau tháng launch (09/2026) */
update ls_uvl_inf_ia_202610 a
   set a.MB_check = 2.1
 where a.MB_check is null
   and a.product_code = 'BV-NAUVL09'
   and trunc(TO_DATE('31102026', 'ddmmyyyy'), 'MM') > date '2026-09-01'
   and exists
       (
           select 1
             from admin_act.ls_summary_202609 b where b.risk_status <> 'Inforce'
            and b.item_id = a.item_id
       );
commit;

update ls_uvl_inf_ia_202610 a
   set a.MB_check = 2.2
 where a.MB_check is null
   and a.product_code = 'BV-NAUVL09'
   and trunc(TO_DATE('31102026', 'ddmmyyyy'), 'MM') > date '2026-09-01'
   and not exists
       (
           select 1
             from admin_act.ls_uvl_inf_ia_202609 b
            where b.item_id = a.item_id
       );
commit;

--Rút 1 phần giá trị tài khoản cơ bản => MB_check = 3
delete from withdraw_auvl09 a where a.insert_time = TO_DATE('31102026', 'ddmmyyyy');
INSERT INTO withdraw_auvl09
    (policy_id,
     item_id,
     pricing_effective_date,
     type_name,
     trans_amount,
     deal_time,
     buy_sell,
     insert_time)
SELECT a.policy_id,
       a.related_id AS item_id,
       a.pricing_effective_date,
       a.type_name,
       a.trans_amount,
       a.deal_time,
       a.buy_sell,
       TO_DATE('31102026', 'ddmmyyyy')
  FROM ls_adhoc_fund_trans_202610 a
 WHERE a.type_name = 'Partial Withdraw'
   AND a.prem_type = '2'
   AND EXISTS (
       SELECT 1
         FROM ls_uvl_inf_ia_202610 b
        WHERE a.policy_id = b.policy_id
          AND b.product_code = 'BV-NAUVL09'
   );
COMMIT;

UPDATE ls_uvl_inf_ia_202610 a
   SET a.MB_check = 3
 WHERE a.MB_check IS NULL
   AND a.product_code = 'BV-NAUVL09'
   AND EXISTS (
       SELECT 1
         FROM ls_adhoc_fund_trans_202610 b
        WHERE b.policy_id = a.policy_id
          AND b.type_name = 'Partial Withdraw'
          AND b.prem_type = 2
        GROUP BY b.policy_id
       HAVING SUM(
           b.trans_amount *
           CASE
               WHEN b.buy_sell = 'Y'
                    OR b.type_name = 'Clearing Misc Debt'
               THEN -1
               ELSE 1
           END
       ) > 0
   );

COMMIT;

update ls_uvl_inf_ia_202610 a
   set a.MB_check = 4
 where a.MB_check is null
   and a.product_code = 'BV-NAUVL09';
commit;

/* ============================================================
   CHECK TERMINATION CONDITION for Accidental Death for Policy holder

   ECD_PH_CHECK = 1 : BMBH dat 70 tuoi
   ECD_PH_CHECK = 2 : BMBH tu vong
   ECD_PH_CHECK = 3 : Thay doi BMBH
   ECD_PH_CHECK = 4 : Normal
   ============================================================ */


/* ============================================================
   1. Check change of policyholder first

   Neu PH_ID hien tai khac PH_ID ky truoc
   => Quyen loi cham dut do thay doi BMBH.
   ============================================================ */
alter table ls_uvl_inf_ia_202610 add ECD_PH_CHECK number;
/* Carry forward các trường hợp đã chấm dứt quyền lợi */
update ls_uvl_inf_ia_202610 a
   set a.ECD_PH_CHECK =
       (
           select b.ECD_PH_CHECK
             from admin_act.ls_uvl_inf_ia_202609 b
            where b.policy_id = a.policy_id
       )
 where a.ECD_PH_CHECK is null
   and exists
       (
           select 1
             from admin_act.ls_uvl_inf_ia_202609 b
            where b.policy_id = a.policy_id
              and b.ECD_PH_CHECK in (1, 2, 3) and a.product_code = 'BV-NAUVL09'
       );

commit;

update ls_uvl_inf_ia_202610 a
   set a.ECD_PH_CHECK = 3
 where a.ECD_PH_CHECK is null
   and exists
       (
           select 1
             from admin_act.ls_uvl_inf_ia_202609 b
            where b.policy_id = a.policy_id
              and nvl(b.ph_id, -999999999)
                  <> nvl(a.ph_id, -999999999) and a.product_code = 'BV-NAUVL09'
       );

commit;


/* ============================================================
   2. Check age 70

   Chi kiem tra neu BMBH khong thay doi trong ky hien tai.

   Quyen loi cham dut tai ngay ky niem HD dau tien
   ma BMBH da dat 70 tuoi.
   ============================================================ */
update ls_uvl_inf_ia_202610 a
   set a.ECD_PH_CHECK = 1
 where a.ECD_PH_CHECK is null and a.product_code = 'BV-NAUVL09'
   and admin_act.age_cal(
           a.ph_dob,
           add_months(
               a.commencement_date,
               12 * floor(
                   months_between(
                       TO_DATE('31102026', 'ddmmyyyy'),
                       a.commencement_date
                   ) / 12
               )
           ),
           'LAST'
       ) >= 70;

commit;


/* ============================================================
   3. Policyholder death
   To be added later
   ============================================================ */


/* ============================================================
   4. Normal
   ============================================================ */
update ls_uvl_inf_ia_202610 a
   set a.ECD_PH_CHECK = 4
 where a.ECD_PH_CHECK is null and a.product_code = 'BV-NAUVL09';

commit;

----- cac checking cuoi cung

update ls_uvl_inf_ia_202610 a
   set a.ANN_COMMIT_PREM = a.ann_invoice_prem
 WHERE a.ANN_COMMIT_PREM is null; --- 5798
commit;

-- lay tu bang thang truoc neu null

update ls_uvl_inf_ia_202610 b
   set B.total_prem_paid =
       (SELECT a.ann_invoice_prem / decode(a.charge_type,
                                            'Annual',
                                            1,
                                            'Semi-annual',
                                            2,
                                            'Quarterly',
                                            4,
                                            'Monthly',
                                            12) *
                ceil(ceil(MONTHS_BETWEEN(TO_DATE('31102026', 'ddmmyyyy') + 1,
                                         a.commencement_date)) / 12 *
                     decode(a.charge_type,
                            'Annual',
                            1,
                            'Semi-annual',
                            2,
                            'Quarterly',
                            4,
                            'Monthly',
                            12))
          FROM ls_uvl_inf_ia_202610 A
         where A.POLICY_CODE = B.POLICY_CODE
           AND A.PROD_ID = B.PROD_ID
           and A.total_prem_paid is null)
 where b.total_prem_paid is null; ---- 1
 
commit;

--update total_prem_paid cho AUVL06
update ls_uvl_inf_ia_202610 a set a.total_prem_paid = a.ann_commit_prem where a.product_code = 'BV-NAUVL06';--5798
commit;

-- Add Terminal Illness columns
alter table ls_uvl_inf_ia_202610
add (ti_paid_amount number,
     ti_paid_date   date);

create index TI_LIST_202610_index1 on user_act.TI_LIST_202610(policy_code);
update ls_uvl_inf_ia_202610 a set ti_paid_amount = (select b.paid_amount from user_act.TI_LIST_202610 b where a.policy_code = b.policy_code), ti_paid_date = (select b.paid_date from user_act.TI_LIST_202610 b where a.policy_code = b.policy_code)
where exists (select 1 from user_act.TI_LIST_202610 b where a.policy_code = b.policy_code);
commit;
drop index TI_LIST_202610_index1;

--Add fundsize_benefit
alter table ls_uvl_inf_ia_202610 add init_fundsize_res number;
alter table ls_uvl_inf_ia_202610 add fundsize_benefit number;
update ls_uvl_inf_ia_202610 a
   set a.fundsize_benefit =
       (select sum(b.transaction_unit)
          from ggebao.t_bonus_chg_his b
         where a.policy_id = b.policy_id and b.bonus_type = 11
         group by b.policy_id) *
       (select c.price
          from admin_act.ls_unitprice c
         where c.price_date = TO_DATE('31102026', 'ddmmyyyy')
           and c.fund_code = 'UV02');

update ls_uvl_inf_ia_202610 a
   set a.fundsize_benefit = 0 
  where a.fundsize_benefit is null;
commit;

update ls_uvl_inf_ia_202610 a set a.bene_term = (select b.bene_term from admin_act.ls_uvl_inf_ia_202609 b where a.policy_id = b.policy_id) where a.bene_term is null;
commit;

update ls_uvl_inf_ia_202610 a set a.bene_term = 74 where a.policy_code = '10000016966710';
commit;

GRANT SELECT, INSERT, UPDATE, DELETE ON ls_uvl_inf_ia_202610 TO admin_act;
