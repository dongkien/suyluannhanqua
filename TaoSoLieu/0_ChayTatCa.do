* 0_ChayTatCa.do: tạo lại cả 12 tệp số liệu. Cần Stata 17 trở lên.
* Mở thư mục chứa các tệp lệnh này (lệnh cd) rồi chạy: do 0_ChayTatCa.do
* Tệp có đuôi _DayDu có cả thu nhập khi không học nghề (y0) và tác động thật (tacdong).
foreach f in 1_NamTepChinh 2_NguongMo 3_SuaDiem 4_SauNamVaChuoiThang 5_CapTinh 6_BocThamTungNguoi {
    do `f'.do
}
