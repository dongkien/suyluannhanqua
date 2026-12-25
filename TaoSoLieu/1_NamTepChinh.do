*==============================================================
* 1_NamTepChinh.do: 4.000 lao động ở 200 xã, 5 quy tắc chọn người học nghề
* Tạo ra: dtn_tudangky (Bài 2, 10, 12, 16, 18-21, 24, 25, 44), dtn_bocthamxa (Bài 6, 12, 23),
*   dtn_thumoi (Bài 35), dtn_nguong (Bài 37-40), dtn_theodot (Bài 28, 29)
* Tác động đặt trước (nghìn đồng/tháng): nữ 600, nam 400, trung bình khoảng 500.
*   Riêng dtn_theodot: 300, 500, 700 ở năm thứ 1, 2 và từ năm thứ 3.
* Sách: Từng bước nhập môn Suy luận nhân quả, Bảng tra cứu 7. Số liệu GIẢ LẬP.
*==============================================================
version 17
clear all
set sortseed 1001          // để các dòng có giá trị bằng nhau luôn được xếp như nhau
set seed 20261219

* 1. Tổng thể chung ------------------------------------------
set obs 200
generate maxa = _n
generate u_xa = rnormal(0, 150)
expand 20
sort maxa
generate mald = _n
generate nu = runiform() < 0.5
generate tuoi = floor(20 + 31*runiform())
generate cham = rnormal()                      // sự chăm chỉ: KHÔNG có trong tệp số liệu của sách
generate sonamhoc = round(min(16, max(3, 9 + 1.2*cham + rnormal(0, 2))))
generate quymoho = 2 + rbinomial(5, 0.45)
generate dat = round(max(0.5, rnormal(4, 1.5)), 0.1)
generate nen = 3600 + 120*(sonamhoc - 9) + 12*(tuoi - 35) + 60*(dat - 4) ///
    - 250*nu + 450*cham + u_xa + rnormal(0, 400)
generate td = cond(nu, 600, 400)
label variable maxa "Mã xã"
label variable mald "Mã lao động"
label variable nu "Nữ (1 = nữ, 0 = nam)"
label variable tuoi "Tuổi ở năm 1"
label variable sonamhoc "Số năm đi học"
label variable quymoho "Số người trong hộ"
label variable dat "Đất canh tác của hộ (sào)"
tempfile goc
save `goc'

capture program drop themnam
program define themnam
    * Mở rộng thành nhiều năm; thu nhập không có chương trình tăng 200 nghìn/năm
    args songnam
    expand `songnam'
    bysort mald: generate nam = _n
    generate y0 = nen + 200*(nam - 1) + rnormal(0, 350)
    label variable nam "Năm khảo sát"
end

capture program drop ghitep
program define ghitep
    args ten nhan
    generate thunhap = round(max(y0 + tacdong, 300))
    label variable thunhap "Thu nhập (nghìn đồng/tháng)"
    label data "GIẢ LẬP: `nhan'"
    compress
    * Bản đầy đủ: có sự chăm chỉ, thu nhập khi không học (y0) và tác động thật (tacdong)
    save `ten'_DayDu, replace
    drop u_xa cham nen td y0 tacdong
    capture drop kieu
    capture drop chiso
    save `ten', replace
    export delimited using `ten'.csv, replace nolabel
end

* 2. Tự đăng ký: người chăm chỉ hay đăng ký hơn --------------
set seed 1004
use `goc', clear
generate hocnghe = (-0.6 + 0.8*cham + 0.06*(sonamhoc - 9) - 0.01*(tuoi - 35) ///
    + rlogistic()) > 0
label variable hocnghe "Có học nghề (khóa học mở đầu năm 3)"
themnam 4
generate sau = nam >= 3
label variable sau "Sau khi mở khóa học (năm 3, 4)"
generate tacdong = td*hocnghe*sau
ghitep dtn_tudangky "người lao động tự đăng ký học nghề"

* 3. Bốc thăm xã ---------------------------------------------
set seed 1010
use `goc', clear
preserve
    bysort maxa: keep if _n == 1
    generate r = runiform()
    sort r
    generate xacan = _n <= 100
    keep maxa xacan
    tempfile xa
    save `xa'
restore
merge m:1 maxa using `xa', nogenerate
label variable xacan "Xã bốc thăm được mở lớp"
themnam 4
generate sau = nam >= 3
label variable sau "Sau khi mở khóa học (năm 3, 4)"
generate tacdong = td*xacan*sau
ghitep dtn_bocthamxa "bốc thăm xã được mở lớp"

* 4. Bốc thăm thư mời ----------------------------------------
set seed 1007
use `goc', clear
generate r = runiform()
sort r
generate thumoi = _n <= 2000
drop r
generate chiso = 0.7*cham + sqrt(1 - 0.49)*rnormal()
generate kieu = cond(chiso > invnormal(0.85), 1, cond(chiso > invnormal(0.45), 2, 3))
generate hocnghe = (kieu == 1) | (kieu == 2 & thumoi)
label variable thumoi "Bốc thăm được gửi thư mời"
label variable hocnghe "Có học nghề (khóa học mở đầu năm 3)"
themnam 4
generate sau = nam >= 3
label variable sau "Sau khi mở khóa học (năm 3, 4)"
generate tacdong = td*hocnghe*sau
ghitep dtn_thumoi "bốc thăm người được mời học"

* 5. Ngưỡng điểm ưu tiên -------------------------------------
set seed 1006
use `goc', clear
generate diem = round(min(100, max(0, 50 + 0.016*(nen - 3600) + rnormal(0, 12))), 0.1)
generate hocnghe = diem < 50
label variable diem "Điểm điều kiện kinh tế của hộ (0-100)"
label variable hocnghe "Có học nghề (hộ dưới 50 điểm)"
themnam 4
generate sau = nam >= 3
label variable sau "Sau khi mở khóa học (năm 3, 4)"
generate tacdong = td*hocnghe*sau
ghitep dtn_nguong "ưu tiên hộ dưới 50 điểm"

* 6. Mở lớp theo đợt -----------------------------------------
set seed 1001
use `goc', clear
generate namnhan = cond(maxa <= 50, 3, cond(maxa <= 100, 4, cond(maxa <= 150, 5, 0)))
label variable namnhan "Năm xã mở lớp (0 = chưa mở)"
themnam 6
generate t = nam - namnhan if namnhan > 0
generate conlop = namnhan > 0 & nam >= namnhan
label variable conlop "Xã đã mở lớp"
generate tacdong = cond(!conlop, 0, cond(t == 0, 300, cond(t == 1, 500, 700)))
drop t
ghitep dtn_theodot "các xã mở lớp vào những năm khác nhau"
