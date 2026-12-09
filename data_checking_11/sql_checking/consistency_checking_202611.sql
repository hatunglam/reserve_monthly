--- commencement_date

select
a.policy_code,
a.product_code,
a.commencement_date,
b.commencement_date
from ls_summary_202611 a, admin_act.ls_summary_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.risk_status = 'Inforce'
and b.risk_status = 'Inforce'
and a.commencement_date <> b.commencement_date;

--- ins_age
select
a.policy_code, a.product_code, a.ins_age, b.ins_age
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age <> b.ins_age
and a.ins_sex = b.ins_sex
and a.ann_invoice_prem = b.ann_invoice_prem
and a.master_indi = 1;

--- ins_sex
select
a.policy_code, a.product_code, a.ins_sex, b.ins_sex
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age = b.ins_age
and a.ins_sex <> b.ins_sex
and a.ann_invoice_prem = b.ann_invoice_prem;

--- premium term
select
a.policy_code, a.product_code, a.prem_term, b.prem_term
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age = b.ins_age
and a.ins_sex = b.ins_sex
and a.ann_invoice_prem = b.ann_invoice_prem
and a.prem_term <> b.prem_term;

--- benefit term
select
a.policy_code, a.product_code, a.bene_term, b.bene_term
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age = b.ins_age
and a.ins_sex = b.ins_sex
and a.ann_invoice_prem = b.ann_invoice_prem
and a.bene_term <> b.bene_term;

--- charge type
select
a.policy_code, a.product_code, a.charge_type, b.charge_type
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ap = b.ap
and a.charge_type <> b.charge_type
and a.master_indi = 1;

--- ph_age
select
a.policy_code, a.product_code, a.ph_age, b.ph_age
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ph_age <> b.ph_age
and a.ph_sex = b.ph_sex
and a.ann_invoice_prem = b.ann_invoice_prem
and a.sum_assured = b.sum_assured
and a.master_indi = 1;

--- ph_sex
select
a.policy_code, a.product_code, a.ph_sex, b.ph_sex
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ph_age = b.ph_age
and a.ph_sex <> b.ph_sex
and a.ann_invoice_prem = b.ann_invoice_prem
and a.sum_assured = b.sum_assured
and a.master_indi = 1;

--- sum assured
select
a.policy_code, a.product_code, a.sum_assured, b.sum_assured
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age = b.ins_age
and a.ins_sex = b.ins_sex
and a.ann_invoice_prem = b.ann_invoice_prem
and a.sum_assured <> b.sum_assured
and a.product_code
not like
'%PW%';

--- ann_prem
select
a.policy_code,
a.product_code,
a.ann_invoice_prem,
b.ann_invoice_prem
from ls_bvl_inf_202611 a, admin_act.ls_bvl_inf_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age = b.ins_age
and a.ins_sex = b.ins_sex
and a.charge_type = b.charge_type
and abs(a.ann_invoice_prem - b.ann_invoice_prem) > 1000
and a.sum_assured = b.sum_assured
and a.master_indi = 1;

--- SA index

select
a.policy_code,
a.product_code,
a.sa_increase_rate,
b.sa_increase_rate
from ls_uvl_inf_ia_202611 a, admin_act.ls_uvl_inf_ia_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age = b.ins_age
and a.ann_invoice_prem = b.ann_invoice_prem
and a.sum_assured = b.sum_assured
and a.sa_increase_rate <> b.sa_increase_rate;

--- DB type
select
a.policy_code,
a.product_code,
a.benefit_option,
b.benefit_option
from ls_uvl_inf_ia_202611 a, admin_act.ls_uvl_inf_ia_202610
b
where
a.policy_code = b.policy_code
and a.item_id = b.item_id
and a.ins_age = b.ins_age
and a.ann_invoice_prem = b.ann_invoice_prem
and a.sum_assured = b.sum_assured
and a.benefit_option <> b.benefit_option;

