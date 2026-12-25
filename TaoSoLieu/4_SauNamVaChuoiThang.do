*==============================================================
* 4_SauNamVaChuoiThang.do: tạo ra dtn_sukien, dtn_xuhuonglech (Bài 26, 27), dtn_chuoithang (Bài 30)
* Hai tệp 6 năm: tác động đặt trước 300, 500, 700 nghìn đồng/tháng ở năm 4, 5, 6.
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

* Hai tệp 6 năm, khóa học mở đầu năm 4, ai muốn thì đăng ký.
* dtn_sukien: hai nhóm cùng xu hướng. dtn_xuhuonglech: thu nhập người học
* vốn đã tăng nhanh hơn 80 nghìn đồng mỗi năm, dù không có khóa học.
foreach k in 0 80 {
    set seed 2004
    use `goc', clear
    generate hocnghe = (-0.6 + 0.8*cham + 0.06*(sonamhoc - 9) - 0.01*(tuoi - 35) ///
        + rlogistic()) > 0
    label variable hocnghe "Có học nghề (khóa học mở đầu năm 4)"
    themnam 6
    replace y0 = y0 + `k'*(nam - 1)*hocnghe
    generate sau = nam >= 4
    label variable sau "Sau khi mở khóa học (năm 4, 5, 6)"
    generate tacdong = hocnghe*sau*cond(nam == 4, 300, cond(nam == 5, 500, 700))
    if `k' == 0 ghitep dtn_sukien "theo dõi 6 năm, hai nhóm cùng xu hướng"
    else ghitep dtn_xuhuonglech "theo dõi 6 năm, người học vốn có thu nhập tăng nhanh hơn"
}

* Chuỗi 48 tháng của cả nước: số người đăng ký học nghề (nghìn người/tháng).
* Từ tháng 25, mọi học viên được miễn học phí. Tác động thật: tăng ngay 6, sau đó
* tăng thêm 0,3 mỗi tháng. Xu hướng sẵn có: 0,4 mỗi tháng; tháng 1, 2 giảm vì Tết.
clear
set seed 2007
set obs 48
generate thang = _n
generate thangnam = mod(thang - 1, 12) + 1
generate sau = thang >= 25
generate e = rnormal(0, 1.5)
generate y0 = 40 + 0.4*thang - 7*inlist(thangnam, 1, 2) + 3*inlist(thangnam, 8, 9) + e
generate tacdong = sau*(6 + 0.3*(thang - 25))
generate dangky = round(y0 + tacdong, 0.1)
label variable thang "Tháng thứ mấy (1-48)"
label variable thangnam "Tháng trong năm (1-12)"
label variable sau "Đã miễn học phí (từ tháng 25)"
label variable dangky "Số người đăng ký học nghề (nghìn người)"
label data "GIẢ LẬP: chuỗi theo tháng của cả nước"
save dtn_chuoithang_DayDu, replace
drop e y0 tacdong
save dtn_chuoithang, replace
export delimited using dtn_chuoithang.csv, replace nolabel
