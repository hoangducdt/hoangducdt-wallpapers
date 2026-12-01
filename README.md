# hoangducdt-wallpapers

[![CI](https://github.com/hoangducdt/hoangducdt-wallpapers/actions/workflows/ci.yml/badge.svg)](https://github.com/hoangducdt/hoangducdt-wallpapers/actions/workflows/ci.yml)

Bộ hình nền cho hệ thống [hoangducdt-dot](https://github.com/hoangducdt/hoangducdt-dot) và shell Hoàng Đức Sell
(Settings → Hình nền đọc `~/Pictures/Wallpapers` và `~/Pictures/Live Wallpapers`).

## Cấu trúc

```text
Wallpapers/<chủ-đề>/<số>.<đuôi>        ảnh (jpg, png, webp, svg…)
Live Wallpapers/<chủ-đề>/<số>.mp4      hình nền động
```

Số là 6 chữ số, đánh lại từ `000000` trong từng thư mục chủ đề.

| Chủ đề | Nội dung | Ảnh | Video |
| --- | --- | ---: | ---: |
| `thien-nhien` | núi, rừng, biển, hoa, bầu trời | 689 | 36 |
| `minh-hoa` | tranh vẽ số, phong cảnh minh hoạ, pixel art, lofi | 547 | 94 |
| `cong-nghe` | logo Linux/distro, máy tính, terminal | 309 | 1 |
| `thanh-pho` | phố, toà nhà, nội thất, đêm thành phố | 214 | 4 |
| `anime` | nhân vật và cảnh anime | 174 | 167 |
| `toi-gian` | nền phẳng, ít chi tiết | 161 | 3 |
| `truu-tuong` | hoạ tiết, sóng màu, 3D trừu tượng | 145 | 10 |
| `tranh` | tranh sơn dầu, tranh cổ điển | 125 | — |
| `khac` | không thuộc nhóm nào | 80 | 3 |
| `vu-tru` | thiên hà, hành tinh, phi hành gia | 74 | 15 |
| `xe` | ô tô, mô tô | 47 | 53 |
| `dong-vat` | động vật | 45 | 13 |
| `nhan-vat` | nhân vật (không phải anime), chân dung | 42 | 26 |
| `game` | nhân vật/cảnh trong game | 41 | 19 |

## Lấy một phần

Cả repo khá lớn. Chỉ lấy vài chủ đề:

```sh
git clone --filter=blob:none --sparse https://github.com/hoangducdt/hoangducdt-wallpapers ~/Pictures/hoangducdt-wallpapers
cd ~/Pictures/hoangducdt-wallpapers
git sparse-checkout set "Wallpapers/thien-nhien" "Live Wallpapers/anime"
```

## Công cụ

| Script | Việc làm |
| --- | --- |
| `rename-media.sh [-n] [thư-mục]` | đánh số lại mọi file trong từng thư mục (`-n` chỉ in ra) — chạy sau khi thêm/bớt ảnh |
| `copy-mlw.sh [nguồn]` | chép các file `.mlw` từ thư mục Tải về vào `Live Wallpapers` |
| `mlw2mp4.sh [thư-mục]` | chuyển `.mlw` thành `.mp4` |

Thêm ảnh: đặt vào đúng thư mục chủ đề rồi chạy `./rename-media.sh`.
