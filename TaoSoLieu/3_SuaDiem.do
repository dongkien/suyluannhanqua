*==============================================================
* 3_SuaDiem.do: có hộ sửa điểm, tạo ra dtn_suadiem (Bài 39)
* Một số hộ có từ 50 tới dưới 54 điểm xin sửa xuống dưới 50. Người chăm chỉ dễ đi xin hơn.
* Chạy sau 1_NamTepChinh.do. Chỉ giữ năm 4.
* Sách: Từng bước nhập môn Suy luận nhân quả, Bảng tra cứu 7. Số liệu GIẢ LẬP.
*==============================================================
version 17
clear all
set sortseed 1001          // để các dòng có giá trị bằng nhau luôn được xếp như nhau
use dtn_nguong_DayDu, clear
bysort mald: egen thunhapdau = mean(cond(nam <= 2, thunhap, .))
set seed 62
bysort mald (nam): generate u=runiform() if _n==1
bysort mald (nam): replace u=u[1]
bysort mald (nam): generate e=rnormal() if _n==1
bysort mald (nam): replace e=e[1]
generate suadiem = diem>=50 & diem<54 & (cham + 0.5*e > 0.3)
generate diemcu = diem
replace diem = round(50-0.1-2.4*u,0.1) if suadiem
keep if nam==4
replace hocnghe = diem<50
replace thunhap = round(max(y0+td*hocnghe,300))
replace tacdong = td*hocnghe
label variable thunhapdau "Thu nhập trung bình năm 1 và 2"
label variable suadiem "Hộ đã xin sửa điểm (ngoài đời không biết)"
label data "GIẢ LẬP: có hộ sửa điểm để được học"
compress
save dtn_suadiem_DayDu, replace
drop u_xa cham nen td y0 tacdong u e suadiem diemcu
save dtn_suadiem, replace
export delimited using dtn_suadiem.csv, replace nolabel
