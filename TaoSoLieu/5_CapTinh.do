*==============================================================
* 5_CapTinh.do: tạo ra dtn_captinh (Bài 31)
* 34 tỉnh giả định, 16 năm. Chỉ tỉnh 1 dạy nghề miễn phí cho lao động nông thôn, từ đầu năm 11.
* Tác động đặt trước (nghìn đồng/tháng): năm 11: 150; năm 12: 300; từ năm 13: 400.
* Thu nhập mỗi tỉnh chịu hai yếu tố chung với mức độ khác nhau, nên xu hướng các tỉnh không song song.
* Sách: Từng bước nhập môn Suy luận nhân quả, Bảng tra cứu 7. Số liệu GIẢ LẬP.
*==============================================================
version 17
clear all
set sortseed 1001          // để các dòng có giá trị bằng nhau luôn được xếp như nhau
set seed 38
set obs 34
generate tinh = _n
generate cn = cond(tinh == 1, 0.72, runiform())       // mức độ chịu ảnh hưởng của công nghiệp
generate nn = cond(tinh == 1, 0.35, runiform())       // mức độ chịu ảnh hưởng của giá nông sản
generate goc = cond(tinh == 1, 2900, 2600 + 500*cn + rnormal(0, 120))
expand 16
bysort tinh: generate nam = _n
generate y0 = goc + 90*nam + cn*(8*nam^2) + nn*(220*sin(nam/2.2)) + rnormal(0, 35)
generate tacdong = cond(tinh != 1 | nam < 11, 0, cond(nam == 11, 150, cond(nam == 12, 300, 400)))
generate thunhap = round(y0 + tacdong)
generate conlop = tinh == 1 & nam >= 11
label variable tinh "Mã tỉnh (giả định)"
label variable nam "Năm"
label variable conlop "Tỉnh đang dạy nghề miễn phí (tỉnh 1, từ năm 11)"
label variable thunhap "Thu nhập trung bình của lao động nông thôn (nghìn đồng/tháng)"
label data "GIẢ LẬP: 34 tỉnh, 16 năm, chỉ tỉnh 1 có chương trình"
compress
save dtn_captinh_DayDu, replace
drop cn nn goc y0 tacdong
save dtn_captinh, replace
export delimited using dtn_captinh.csv, replace nolabel
