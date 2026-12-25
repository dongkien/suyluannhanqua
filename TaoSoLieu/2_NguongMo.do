*==============================================================
* 2_NguongMo.do: ngưỡng mờ, tạo ra dtn_nguongmo (Bài 41)
* Cùng người, cùng điểm với dtn_nguong, nhưng hộ dưới 50 điểm chỉ được ưu tiên.
* Chạy sau 1_NamTepChinh.do.
* Sách: Từng bước nhập môn Suy luận nhân quả, Bảng tra cứu 7. Số liệu GIẢ LẬP.
*==============================================================
version 17
clear all
set sortseed 1001          // để các dòng có giá trị bằng nhau luôn được xếp như nhau
set seed 1003
use dtn_nguong_DayDu, clear
preserve
    bysort mald: keep if _n == 1
    generate chiso = 0.7*cham + sqrt(1 - 0.49)*rnormal()
    generate kieu = cond(chiso > invnormal(0.85), 1, cond(chiso > invnormal(0.35), 2, 3))
    keep mald kieu
    tempfile k
    save `k'
restore
drop hocnghe tacdong thunhap
merge m:1 mald using `k', nogenerate
generate uutien = diem < 50
generate hocnghe = (kieu == 1) | (kieu == 2 & uutien)
generate tacdong = td*hocnghe*sau
generate thunhap = round(max(y0 + tacdong, 300))
label variable uutien "Hộ dưới 50 điểm, được ưu tiên"
label variable hocnghe "Có học nghề"
label variable thunhap "Thu nhập (nghìn đồng/tháng)"
label data "GIẢ LẬP: hộ dưới 50 điểm được ưu tiên, không bắt buộc"
compress
save dtn_nguongmo_DayDu, replace
drop u_xa cham nen td y0 tacdong kieu
save dtn_nguongmo, replace
export delimited using dtn_nguongmo.csv, replace nolabel
