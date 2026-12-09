GRANT SELECT, INSERT, UPDATE, DELETE ON bvl_inf_full_202611 TO admin_act;

begin
  user_act.update_unpaid_coupon(p_table_name => 'bvl_inf_full_202611', p_val_date => TO_DATE('30112026', 'ddmmyyyy'));
end;
commit;
