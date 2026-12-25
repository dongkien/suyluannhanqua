*==============================================================
* 6_BocThamTungNguoi.do: tạo ra dtn_nhom (Bài 42, 43)
* 4.000 người, bốc thăm từng người. Tác động khác nhau theo khoảng cách tới thị trấn và theo tuổi.
* Khóa học giúp có thêm việc làm công; việc làm công làm thu nhập tăng 1.400, riêng tay nghề làm tăng 100.
* Sách: Từng bước nhập môn Suy luận nhân quả, Bảng tra cứu 7. Số liệu GIẢ LẬP.
*==============================================================
version 17
clear all
set sortseed 1001          // để các dòng có giá trị bằng nhau luôn được xếp như nhau
set seed 8787
set obs 4000
generate mald = _n
generate nu = runiform() < .5
generate tuoi = 20 + floor(31*runiform())
generate sonamhoc = min(16, max(3, round(rnormal(9, 2.4))))
generate kc = round(1 + 19*runiform(), .1)
generate quymoho = 2 + floor(5*runiform())
generate dat = round(max(.5, rnormal(4, 1.5)), .1)
generate cc = rnormal()
generate thunhap0 = round(1500 + 190*sonamhoc + 250*cc + rnormal(0, 450))
generate u = runiform()
gsort u
generate r = runiform()
sort r
generate hocnghe = _n <= 2000
generate v = runiform()
generate p0 = .25
generate p1 = p0 + .15 + .40*(kc <= 8) - .10*(tuoi >= 40)
generate vieclam = v < cond(hocnghe, p1, p0)
generate chungchi = hocnghe & runiform() < .85
generate thunhap = round(1600 + 190*sonamhoc + 250*cc + 1400*vieclam + 100*hocnghe + rnormal(0, 450))
generate tacdong = 100 + 1400*(p1 - p0)
sort mald
label variable nu "Nữ"
label variable kc "Khoảng cách tới thị trấn (km)"
label variable thunhap0 "Thu nhập trước khóa học (nghìn đồng/tháng)"
label variable thunhap "Thu nhập sau khóa học (nghìn đồng/tháng)"
label variable vieclam "Có việc làm công sau khóa học"
label variable chungchi "Có chứng chỉ nghề"
label data "GIẢ LẬP: 4.000 người, bốc thăm học nghề"
save dtn_nhom_DayDu, replace
drop cc u r v p0 p1 tacdong
compress
save dtn_nhom, replace
export delimited using dtn_nhom.csv, replace nolabel
