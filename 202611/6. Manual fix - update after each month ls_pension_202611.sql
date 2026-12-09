--Code fix lỗi bằng tay, cập nhật hàng tháng
update ls_pension_ia_202611 a
   set a.PENSION_IC = 5
   where a.ph_id in ('2936300','1817117','1507813','3296619');
commit;

select * from ls_pension_ia_202611 a where a.occupation_type > 5;--Kiểm tra trên LS thì đều là nhóm 5
update ls_pension_ia_202611 a set a.occupation_type = 5 where a.occupation_type > 5;
commit;
