# Kế hoạch roguelike Godot · Vượt Thanh Mao

Giữ mạch truyện Cổ Chân Nhân khi mở mỗi cảnh giới và địa bàn. Đối chiếu các chương tiếng Việt để chọn địa danh, chân nguyên, Cổ trùng, dị thú và quy tắc phúc địa. Ghi rõ phần chuyển thể dùng cho bản demo, gồm tình huống gặp địch, thông số, phần thưởng và luật theo lượt.

Ba trận của chương đầu luyện ba kỹ năng theo thứ tự. Đọc vùng báo đòn, tận dụng địa hình, rồi quản lý chân nguyên trước trùm. Đợt đầu dùng hai tuyến đã có để thử địa hình và các kiểu dùng Cổ trước khi mở chương kế.

| Màn | Thử thách và quyết định | Cổ hoặc vật phẩm xuất hiện |
| --- | --- | --- |
| Đại điển Khai Khiếu | Đi qua sông và biển Nguyệt Lan, nhận tư chất và sức chứa chân nguyên. Sau khi gục có thể giữ kết quả cũ để vào lượt mới. | Hy Vọng Cổ xuất hiện trong nghi lễ. Nguyệt Quang là Cổ đánh đầu tiên sau Đại điển. |
| Rìa rừng Thanh Mao | Học né vùng vồ, đánh kề, thủ thế để hồi chân nguyên. Thắng trận chọn tuyến và cân nhắc hồi sức hay lấy thêm cách đánh. | Nguyệt Quang có từ đầu. **Ngọc Bì Cổ** là một lựa chọn thưởng trước màn hai. |
| Khe đá Hoang Nha | Tìm góc bắn vì vách đá chặn Nguyệt Quang. Ba bố cục đặt vách ở ba vị trí khác nhau trên đường bắn ban đầu. | Chọn một lá **Sinh Cơ Diệp** mang vào hang hoặc chọn phần thưởng hồi phục giữa màn. |
| Lối săn tinh anh | Tinh anh luân phiên vồ vùng quanh mục tiêu và lao một hàng. Có lượt đổi vị trí giữa hai đòn nặng. | Mở rộng Nguyên Hải nằm trong nhóm thưởng riêng của tuyến. |
| Điểm nghỉ trước hang | Chọn hồi tối đa 8 sinh lực, hồi 1 chân nguyên hoặc đi tiếp. Mỗi lượt chơi chỉ chọn một lần, có xem trước chỉ số. | Sinh Cơ Diệp dùng trong trận. Ngọc Bì Cổ giữ quyền sử dụng qua các màn, lớp ngọc hết khi chuyển trận. |
| Hang Cuồng Điện Lang | Vồ vùng và quét hành lang dùng dấu khác nhau. Trùm hồi thế sau mỗi đòn nặng. Dưới nửa sinh lực, nó đổi thứ tự đòn và có thể ra đòn nặng ngay khi hết hồi thế. | Màn kết quả ghi đường đi, chiến lợi phẩm và tài nguyên còn lại. |
| Sườn đá Mù Sương | Màn đầu Nhị chuyển có ba bố cục. Điện Lang phóng lôi khóa một ô khi có đường ngắm, rồi hồi thế một lượt. Vách đá chặn đòn tầm xa của hai bên. | Chọn **Nguyệt Mang Cổ**, **Bạch Ngọc Cổ** hoặc **Tứ Vị Tửu Trùng** và ghép với một Cổ Nhất chuyển. Hai Cổ cùng hệ mở hiệu ứng bộ. |
| Bãi Đá Suối Sấm | Vào sau Sườn đá Mù Sương. Điện Lang dẫn lôi luân phiên nhiễm điện vùng nước nông theo bố cục và bắn Hồ quang vào một ô. Mỗi đòn lôi có một lượt hồi thế. Vách đá chặn Hồ quang. | Điểm nghỉ cho hồi tối đa 20 sinh lực và 3 chân nguyên, giữ số lá còn lại và cho đổi bộ. |
| Hẻm Đá Phục Kích | Vào sau Suối Sấm. Điện Lang vồ vào vùng quanh mục tiêu khi có đường ngắm rồi chuyển sang đòn làm đá rơi trên các ô nứt. Hai đòn có một lượt hồi thế. Ô nứt đi được, vách đá chặn đi và bắn. | Điểm nghỉ hồi tối đa 22 sinh lực và 3 chân nguyên, giữ số lá còn lại và cho đổi một trong 16 bộ. |

## Luật để thử

- Trong lượt chơi, giữ **hai khe Cổ**, gồm một khe công và một khe tùy chọn cho bản cân bằng đầu. Có một khe vật phẩm tiêu hao. Thủ thế, di chuyển và tay không là hành động cơ bản.
- Đề xuất **Ngọc Bì** tốn 1 chân nguyên, dùng một hành động để chặn tối đa 5 sát thương của đòn kế tiếp trong hai lượt. Tác dụng còn lại hiện rõ trên HUD. Nếu vừa thủ thế vừa có lớp ngọc, áp dụng thủ thế trước rồi trừ lớp ngọc, mỗi bước hiển thị trong phần xem trước.
- Đề xuất **Sinh Cơ Diệp** hồi 12 sinh lực tối đa đến trần và tiêu hao lá khi dùng. Dược thảo hồi giữa màn, còn lá để dành cho lúc nước sôi lửa bỏng trong trận. Tính lượng hồi và đòn đáp trả trên cùng phần xem trước.
- Cảnh giới mở cùng chương, tư chất quyết định dung lượng chân nguyên. Sau khi hồi sinh, trang bị, vật phẩm và hiệu ứng của lượt cũ được đặt lại. Bỏ qua Khai Khiếu lấy lại hồ sơ nhân vật và tư chất trước đó.
- Nền, ô chặn, đòn trùm và thưởng đã chọn cần khôi phục đúng sau khi tải lại. Mỗi bản đồ phải có đường đi hợp lệ và ít nhất một cách tránh đòn được báo. Kiểm Đinh đẳng với 0 chân nguyên tại màn hai, cả khi chọn hồi phục lẫn lấy Cổ.

Các con số, cách nhận đồ và hành vi địch ở trên là thiết kế game đề xuất. Trong truyện, Ngọc Bì là Cổ phòng ngự Nhất chuyển, Bạch Ngọc và Nguyệt Mang là Nhị chuyển, còn Sinh Cơ Diệp là lá trị thương do Cửu Diệp Sinh Cơ Thảo sinh ra. Địa Thính Nhục Nhĩ Thảo dùng để nghe động tĩnh. [Chương 98](https://truyenfull.live/co-chan-nhan/chuong-98/) · [Chương 102](https://vietnamthuquan.eu/TacPham/co-chan-nhan-25730/chuong-102) · [Chương 130](https://truyenfull.live/co-chan-nhan/chuong-130/)

## Thứ tự triển khai

1. Luyện trận dùng cùng bộ luật với Vượt Thanh Mao và tách bản lưu. Đây là nơi thử từng Cổ và cách đánh trùm.
2. Luyện trận và phần thưởng dùng chung luật Ngọc Bì Cổ và Sinh Cơ Diệp. Gemini bàn giao nguồn chỉnh sửa, icon, atlas và clip duyệt hai hiệu ứng trên nhánh riêng.
3. Ba bố cục vách che, đòn lao theo hàng và điểm nghỉ đã vào luật lưu v3. Gemini phụ trách viền vách và hình báo đòn ở đúng cỡ chơi. Các lượt đang chơi ở v1/v2 giữ luật đã dùng khi bắt đầu.
4. Hai đòn và nhịp hồi của Cuồng Điện Lang đã có trong lượt chính và Luyện trận. Kết quả dò đường thắng là mốc kiểm bố cục. Duyệt nhịp di chuyển, báo đòn và hiệu ứng trong Godot trước khi chốt cân bằng.
5. Chọn bộ Nhị chuyển sau khi thắng Cuồng Điện Lang. Chín cặp dùng được trong lượt mới và Luyện trận. Gemini làm atlas Nguyệt Mang và Bạch Ngọc trên nhánh asset riêng.
6. Nối Bãi Đá Suối Sấm, cho đổi bộ giữa hai màn và thêm hệ Tửu. Lượt v4 tiếp tục giữ luật cũ ở Sườn đá Mù Sương và nhận luật mới ở Suối Sấm. Gemini phụ trách atlas Tửu Trùng, Tứ Vị Tửu Trùng và ô nước nông có dấu nhiễm điện.
7. Nối Hẻm Đá Phục Kích và hệ Ẩn. Lượt v4/v5 giữ luật đã áp dụng trong hai màn trước khi tiếp tục vào hẻm. Gemini làm hiệu ứng hai Cổ hệ Ẩn và mẫu ô nứt/đá rơi trên nhánh asset riêng.
8. Thêm điểm dừng, nguyên thạch trong túi, thương nhân và bảo vật cho lượt v7. Xem chi phí và kết quả dự kiến ở mức sinh lực, chân nguyên và số lá thực tế trước khi xác nhận.
9. Thêm Ổ Điện Lang vào điểm dừng sau Suối Sấm ở lượt v8. Thắng trận phụ mở một lựa chọn chiến lợi phẩm rồi đưa người chơi về Hẻm Đá.
10. Mở Lôi Nha Đài ở lượt v9 sau Hẻm Đá Phục Kích. Cả hai đường dùng chung điểm chuẩn bị. Thắng boss nhận Ấn Trấn Lôi và mở trận luyện riêng.
11. Mở Đầm Rễ Độc, màn đầu Tam chuyển, sau Lôi Nha Đài. Hai cụm hồ phun độc luân phiên. Chọn một phần thưởng tăng sức chứa hoặc tiếp tế sau trận.
12. Mở Hẻm Hàn Phong, màn hai Tam chuyển, sau khi nhận thưởng Đầm Rễ Độc. Tận dụng các ô khuất sau đá khi gió đảo chiều.
13. Mở Đài Trấn Ấn, màn ba Tam chuyển, sau khi nhận thưởng Hẻm Hàn Phong. Né Chấn Ấn và kết thúc lượt di chuyển trên ô ấn để phá giáp.
14. Mở Điện Trấn Mạch, boss cuối Tam chuyển, sau khi nhận thưởng Đài Trấn Ấn. Luân phiên cự ly gần và xa để đối phó sóng chấn.
15. Mở Tứ chuyển ở bãi đá chân núi Tam Xoa, ngoài cửa truyền thừa. Dùng địa hình để tránh cú húc của chó Thiết Giáp và đổi góc đánh.
16. Nối trại tạm và trận cổ sư Nô đạo trên đường núi Tam Xoa. Chuẩn bị tiếp tế, chọn mục tiêu và đọc lệnh khuyển thú.
17. Qua cột sáng vàng và thu phục chó hoang đầu tiên trong truyền thừa Khuyển Vương.
18. Chỉ huy chó ấy trên Gò cỏ úa và dùng Ngự Khuyển mới trước khi ba chó hoang khép vòng vây.
19. Xuống hố đá ở vòng ba, giữ đàn bị thương qua sáu chó hoang. Thử mua Cổ, hợp luyện và tạo sát chiêu ở quầy ngoài phúc địa.
20. Cho mở Sổ Cổ sở hữu, bổ sung nguồn nhận từ quầy và chiến lợi phẩm Nhị chuyển.
21. Hợp luyện Bạch Ngọc ngay trong Sổ Cổ, thử sát chiêu phòng hộ chặn hai đòn.
9. Nối atlas Cổ, ô địa hình và dấu báo đòn Gemini đã bàn giao vào lượt chính và Luyện trận. Kiểm nhịp ra Cổ, thời điểm đổi chỉ số trên HUD và hình dấu đúng ô.

## Bộ Cổ ở Nhị chuyển

Mỗi màn thử cấp một Cổ Nhị chuyển và một Cổ Nhất chuyển để lắp thành cặp. Giá trị sinh lực, chân nguyên và số lá chuyển sang được hiển thị trước khi xác nhận. Có thể chọn lại cặp ở hai điểm nghỉ. Luyện trận có cả bốn hệ.

| Hệ | Cặp cùng hệ | Cách đánh trong demo |
| --- | --- | --- |
| Nguyệt | Nguyệt Quang Cổ + Nguyệt Mang Cổ | Nguyệt Quang đặt Nguyệt Ấn. Nguyệt Mang có tầm 6 ô, tốn 3 chân nguyên, gây 30 sát thương và thêm 12 khi tiêu ấn. Chỉ một ấn bám trên địch và giữ đến khi bị tiêu hoặc trận kết thúc. |
| Hộ thể | Ngọc Bì Cổ + Bạch Ngọc Cổ | Luật v5 cho Bạch Ngọc chặn 11 sát thương của đòn kế tiếp trong ba lượt, tốn 2 chân nguyên. Thay lớp Ngọc Bì đang hoạt động tăng sức chặn lên 15 và chỉ tốn 1 chân nguyên. Lớp Bạch Ngọc của bộ này chặn được sát thương thì cú Tay không kế tiếp được cộng 10 sát thương. |
| Tửu | Tửu Trùng + Tứ Vị Tửu Trùng | Tửu Trùng hồi tối đa 2 chân nguyên, dùng được hai lần mỗi trận. Tứ Vị tốn 2 chân nguyên để cộng 12 sát thương cho cú Tay không kế tiếp. Dùng Tửu Trùng trước khi kích Tứ Vị cho hai cú được cường hóa. |
| Ẩn | Ẩn Thạch Cổ + Ẩn Lân Cổ | Ẩn Thạch tốn 1 chân nguyên và chuẩn bị lần Di chuyển tối đa ba ô. Ẩn Lân tốn 2 chân nguyên, làm trượt một lần địch nhắm trực tiếp trong hai lượt đáp trả tính cả lượt kích hoạt. Sau khi chuẩn bị bằng Ẩn Thạch, lần kích Ẩn Lân kế tiếp tốn 1 chân nguyên và nâng lần Di chuyển lên bốn ô. Đá rơi và nước nhiễm điện vẫn gây sát thương khi đứng trong vùng. |
| Phối hệ | 12 cặp khác hệ | Dùng tác dụng cơ bản của từng Cổ. Ví dụ dùng Ẩn Thạch để vào tầm Nguyệt Mang, Ẩn Lân để né đòn nhắm trực tiếp trong bộ có Tửu Trùng, hoặc Ngọc Bì để chuẩn bị cho sát thương diện rộng. |

Sinh Cơ Diệp là vật phẩm trị thương dùng chung với cả bốn hệ. Màn thử cấp sẵn cặp Cổ. Khi làm hệ thống hợp luyện, chương 98 là cơ sở cho hai bí phương: Nguyệt Quang và hai Tiểu Quang tạo Nguyệt Mang, Bạch Thỉ và Ngọc Bì tạo Bạch Ngọc. Chương 100 mô tả lớp phòng hộ trắng mỏng của Bạch Ngọc mạnh hơn Ngọc Bì. Hiệu ứng bộ, Phản đòn và các con số trong bảng là luật thiết kế của demo. [Chương 98](https://truyenhoan.com/co-chan-nhan/chuong-98.html) · [Chương 100](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-100.html)

Chương 225 mô tả Tửu Trùng tinh luyện chân nguyên của cổ sư Nhất chuyển. Chương 121 mô tả Tứ Vị Tửu Trùng tinh luyện chân nguyên Nhị chuyển. Tên hệ Tửu, cách hồi chân nguyên theo lượt và cách cường hóa Tay không là thiết kế riêng của demo. [Chương 121](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-121.html) · [Chương 225](https://truyenfull.live/co-chan-nhan/chuong-225/)

Chương 116 và 121 ghi Ẩn Thạch là Nhất chuyển, chỉ giấu thân thể. Ẩn Lân là Nhị chuyển, có thể giấu cả y phục. Chương 130 mô tả Điện Lang mất dấu khi Phương Nguyên dùng Ẩn Lân. Tầm di chuyển, số lượt che thân và phân nhóm hệ Ẩn thuộc luật demo. [Chương 116](https://truyenhoan.com/co-chan-nhan/chuong-116.html) · [Chương 121](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-121.html) · [Chương 130](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-130.html)

Kiểm thử v5 đi hết hai màn Nhị chuyển với 108 tổ hợp gồm chín bộ, bốn bậc tư chất và ba cặp bố cục. Khi phát lại đúng 12 chuỗi hành động có dùng Bạch Ngọc của v4 trên luật v5, bộ Hộ thể thắng với thêm 3–6 sinh lực ở Sườn đá Mù Sương. Một đường thắng thử của bộ Hộ thể ở Suối Sấm còn 5 sinh lực.

Kiểm thử v6 tìm được đường thắng ở Hẻm Đá cho 192 tổ hợp gồm 16 cặp, bốn bậc tư chất và ba bố cục. Trong phép tìm đường thắng sớm, bộ Nguyệt thuần thắng sau 4–6 lượt và có trường hợp chỉ còn 4 sinh lực. Ba bộ thuần còn lại thắng sau 9 lượt, thấp nhất 7 sinh lực. Phép thử Đinh đẳng ưu tiên bảo toàn sinh lực trong 13 lượt tìm được đường dùng Ẩn Lân giữ nguyên sinh lực ở cả ba bố cục. Mười sáu cặp cũng qua cả ba màn Nhị chuyển ở một lượt Đinh đẳng cố định.

Khi thêm hệ mới, chuẩn bị ít nhất hai Cổ có vai trò bổ sung và một lựa chọn phối hệ. Chốt tương tác trong Luyện trận trước khi đưa cả bộ vào chiến lợi phẩm. Địa Thính Nhục Nhĩ Thảo phù hợp một nhánh do thám khi đã có màn phục kích và đường đi để người chơi tận dụng.

## Điểm dừng roguelike

*Slay the Spire* cho chọn đường an toàn hay rủi ro và mang di vật theo lượt. Vượt Thanh Mao áp dụng quyết định đó ở hai điểm dừng giữa ba trận, với một ô bảo vật để dễ đọc ảnh hưởng của món đang mang. [Slay the Spire · Mega Crit](https://store.steampowered.com/app/646570/Slay_the_Spire/)

*Wildfrost* kết hợp chọn đường và bùa hỗ trợ đội hình. Trong Vượt Thanh Mao, bảo vật bổ sung lựa chọn cho cả bộ thuần và phối hệ. Chúng tác động vào lần di chuyển đầu, đòn trúng đầu hoặc chân nguyên lúc vào trận. [Wildfrost · Deadpan Games và Gaziter](https://store.steampowered.com/app/1811990/Wildfrost/)

*Into the Breach* cho thấy ý định địch trước lượt. Vượt Thanh Mao dùng cùng nguyên tắc cung cấp thông tin cho hai điểm dừng, hiển thị giá, tài nguyên trước và sau khi chọn, cùng cảnh báo địa hình của trận kế tiếp. [Into the Breach · Subset Games](https://store.steampowered.com/app/590380/Into_the_Breach/)

| Lựa chọn | Hiệu ứng ở lượt v7 |
| --- | --- |
| Lều nghỉ | Hồi thêm tối đa 6 sinh lực sau phần hồi lúc chuyển màn. |
| Túi bên bờ đá | Có sau Sườn đá Mù Sương. Mất 8 sinh lực để nhận 3 nguyên thạch. |
| Mạch nước trong khe | Có sau Suối Sấm. Tốn 2 chân nguyên để lấy một Sinh Cơ Diệp. |
| Quầy đổi đồ | Một Sinh Cơ Diệp giá 3 và một bảo vật giá 4 nguyên thạch. Đổi bảo vật đang mang tốn 2. Mỗi món mua tối đa một lần tại mỗi quầy. Hàng bảo vật theo mã lượt và đổi khi sang điểm dừng thứ hai. |

Thắng Sườn đá Mù Sương nhận 4 nguyên thạch. Thắng Suối Sấm nhận 2. Mua bảo vật mới thay món đang mang. Giày cỏ lau thêm một ô cho lần Di chuyển đầu mỗi trận, có thể cộng với bước ẩn. Ngọc bài hộ thân chặn tối đa 3 sát thương còn lại của đòn đầu còn gây sát thương sau Thủ thế và lớp ngọc. Trâm tụ nguyên thêm 1 chân nguyên đầu trận đến mức sức chứa. Túi nguyên thạch và bảo vật thuộc lượt hiện tại.

Kiểm 48 lượt v7 gồm bốn bộ thuần, ba mã lượt và bốn cách kết hợp điểm dừng. Có đường thắng khi nghỉ cả hai lần, nhặt nguyên thạch rồi mua cả hai món ở quầy, mua bảo vật rồi đổi chân nguyên lấy lá, hoặc đổi bảo vật giữa hai trận. Khi tải lại, cửa hàng giữ đúng món đã mua và chi phí đã trả.

## Ổ Điện Lang

Sau Bãi Đá Suối Sấm, chọn săn tinh anh thay cho lều nghỉ, quầy đổi đồ hoặc mạch nước. Ổ Điện Lang có ba bố cục đá chặn theo mã lượt. Điện Lang đầu đàn có 96 sinh lực, cắn 12 sát thương và luân phiên vồ vùng hoặc lao xuyên hàng với 21 sát thương. Sau mỗi đòn lớn, đầu đàn đứng hồi thế một lượt để người chơi có cơ hội đổi vị trí hoặc phản công.

Thắng trận hồi tối đa 16 sinh lực và 3 chân nguyên, sau đó chọn một trong hai món. **Nanh Tinh Anh** chiếm ô bảo vật và thêm 8 sát thương cho đòn Tay không, Nguyệt Quang hoặc Nguyệt Mang đầu tiên gây sát thương mỗi trận. **Túi dược của thợ săn** giữ bảo vật đang mang, hồi thêm tối đa 10 sinh lực và thêm một Sinh Cơ Diệp. Sinh lực, chân nguyên và vật phẩm sau khi nhận được hiển thị trên từng thẻ. Có thể đổi bộ trước khi vào Hẻm Đá.

Việc chọn nhánh, đánh tinh anh và nhận thưởng đều lưu trong nhật ký. Phát lại nhật ký kiểm tra hành động theo đúng pha, gồm quyền nhận thưởng một lần và thua trận khi gục trong ổ.

Phép tìm đường thắng ưu tiên kết thúc sớm kiểm 192 tổ hợp từ cùng điểm dừng, gồm 16 cặp Cổ, bốn tư chất và ba bố cục. Cả 192 tổ hợp có đường thắng ở Hẻm Đá khi đi qua lều nghỉ, và cũng có đường hạ tinh anh rồi qua Hẻm Đá với từng phần thưởng. Ổ Điện Lang mất 6–17 lượt, trung bình 11,6. Lối qua lều mất 6–9 lượt, trung bình 8,0, để thắng Hẻm Đá.

| Bộ thuần | Lượt để hạ tinh anh | Sinh lực còn lại |
| --- | --- | --- |
| Nguyệt | 6–9 | 18–41 |
| Hộ thể | 11–13 | 3–23 |
| Tửu | 11–15 | 2–44 |
| Ẩn | 13–17 | 4–32 |

Nanh giúp kết thúc Hẻm Đá sớm hơn lối qua lều trong 76/192 tổ hợp. Túi dược cho sinh lực vào Hẻm Đá cao hơn Nanh trong 164/192 tổ hợp và cho sinh lực thấp nhất sau Hẻm Đá là 7, so với 1 khi chọn Nanh. Các số này mô tả đường thắng tìm được, phụ thuộc tài nguyên ở điểm dừng và cách chọn hành động.

## Lôi Nha Đài

Sau Hẻm Đá, người chơi hồi tối đa 32 sinh lực và 4 chân nguyên, mang lá và bảo vật còn lại rồi chọn bộ Cổ. Ba bố cục được chọn theo mã lượt. Lôi Nha Trấn Ải có 108 sinh lực. Trong tầm năm ô, boss báo quét cả hàng có nhân vật và gây 20 sát thương. Từ 54 sinh lực trở xuống, lần báo tiếp theo phủ cả hàng và cột, gây 24 sát thương. Các ô đá bị loại khỏi vùng tím. Đòn đã báo chốt theo vị trí đầu lượt. Để né chữ thập, đi hai bước đổi cả hàng lẫn cột. Ngoài tầm điện, boss áp sát.

Sau mỗi đòn điện, boss hở lôi giáp đúng một lượt. Tay không, Nguyệt Quang và Nguyệt Mang trúng trong lượt này gây thêm tối đa 5 sát thương. Nanh Tinh Anh vẫn cộng cho đòn trúng đầu trận và cả hai hiệu ứng được tính trước khi địch đáp trả. Đòn vùng có thể chịu bằng Thủ thế hoặc lớp ngọc. Ẩn Lân làm trượt các đòn nhắm mục tiêu theo luật hiện có.

Hạ boss nhận Ấn Trấn Lôi tự động trong bản lưu cục bộ. Ấn mở Lôi Nha Trấn Ải trong Luyện trận, vẫn hiện khi bắt đầu lượt mới và dùng chung cho cả hai nhân vật. Luyện trận giữ tiến độ chính tách riêng. Bản lưu v8 giữ nguyên nhật ký. Ở màn kết quả Hẻm Đá, người chơi có thể bắt đầu lượt mới hoặc vào Lôi Nha Đài để chuyển lượt hiện tại sang v9.

Phép tìm đường thắng ưu tiên kết thúc sớm, bắt đầu từ cùng trạng thái sau Bãi Đá Suối Sấm và giữ cùng cặp Cổ trên mỗi lộ trình. Với 16 cặp Cổ, bốn tư chất và ba bố cục, mỗi lối đều có đường thắng ở 192 cấu hình. Tổng lượt tính từ sau Suối Sấm gồm Hẻm Đá, boss và trận phụ nếu đã săn tinh anh.

| Lối đi | Thắng | Lượt đánh boss | Lượt đánh boss trung bình | Tổng lượt trung bình |
| --- | --- | --- | --- | --- |
| Lều nghỉ → Hẻm Đá | 192/192 | 4–13 | 9,31 | 17,31 |
| Ổ Điện Lang → Nanh Tinh Anh | 192/192 | 5–12 | 8,78 | 27,92 |
| Ổ Điện Lang → Túi dược | 192/192 | 4–13 | 9,41 | 28,95 |

Nanh rút số lượt đánh boss ở 134/192 cặp so sánh với lối qua lều. Lối qua lều vẫn ngắn hơn về tổng số lượt trung bình. Đây là kết quả tìm đường thắng từ các trạng thái đã chọn, phụ thuộc trang bị và hành động trong từng lượt.

Kiểm thêm 48 cấu hình ở trận boss với 33 sinh lực, 4 chân nguyên, túi trống và Nguyệt Quang chưa luyện. Cả 16 cặp Cổ ở cả ba bố cục đều có đường thắng trong 8–13 lượt. Đường thắng còn ít sinh lực nhất kết thúc ở 5 sinh lực.

## Đầm Rễ Độc

Chọn **Sang Tam chuyển** ở màn kết quả Lôi Nha Đài. Lượt v9 nâng lên v10 tại bước này. Trước trận, người chơi hồi tối đa 30 sinh lực và 4 chân nguyên, giữ bảo vật, Sinh Cơ Diệp và Ấn Trấn Lôi, rồi chọn lại bộ Cổ. Điện Lang nhiễm độc có 112 sinh lực. Ba bố cục hồ và đá được chọn theo mã lượt.

Đầu mỗi chu kỳ ba lượt, một cụm hồ báo đòn Phun độc màu vàng lục. Nếu còn đứng trong vùng báo khi đòn phát, người chơi chịu 18 sát thương trước phòng thủ. Nếu bị mất sinh lực, độc rút tối đa 1 chân nguyên còn lại. Lớp ngọc chặn hết sát thương giữ được chân nguyên. Đi qua ô hồ trong khi di chuyển chỉ kích hoạt đòn nếu ô kết thúc lượt nằm trong vùng báo.

Lượt kế tiếp, Điện Lang dùng Táp độc gây 16 sát thương nếu ở tầm bốn ô và có đường ngắm. Đổi ô hoặc dùng Ẩn Lân để tránh đòn nhắm. Sau mỗi cú táp, Điện Lang hở hàm một lượt. Đòn Tay không trúng lúc này được cộng 6 sát thương, kể cả khi dùng Phản đòn hay cường hóa từ Tứ Vị. Khi mất đường ngắm, Điện Lang áp sát hoặc cắn người đứng kề.

Thắng trận, chọn một món. **Tinh Lộ Tịnh Mạch** tăng sức chứa chân nguyên thêm 1 và hồi đầy. **Cao giải độc** hồi tối đa 18 sinh lực và thêm hai Sinh Cơ Diệp. Màn kết quả hiển thị tài nguyên thực nhận. Phần thưởng được lưu một lần và thuộc lượt chơi hiện tại.

### Kiểm cân bằng Tam chuyển

Thử 16 cặp Cổ, bốn bậc tư chất và ba bố cục đầm. Phép tìm đường thắng ưu tiên kết thúc sớm, dùng sinh lực và chân nguyên khi kết thúc Lôi Nha Đài của từng lối. Các ca này giữ Nanh nếu đã chọn và đặt số Sinh Cơ Diệp về 0 để thử khả năng thắng khi hết lá.

| Lối trước Lôi Nha Đài | Cấu hình có đường thắng | Lượt ở Đầm Rễ Độc | Lượt trung bình |
| --- | --- | --- | --- |
| Qua Lều nghỉ | 192/192 | 6–9 | 8,08 |
| Qua Ổ Điện Lang, chọn Nanh | 192/192 | 6–9 | 7,91 |
| Qua Ổ Điện Lang, chọn Túi dược | 192/192 | 6–9 | 8,08 |

Ở lối qua lều, Nguyệt thuần thắng sau 6–7 lượt. Hộ thể, Tửu và Ẩn thuần đều thắng sau 9 lượt, giảm một lượt so với bản thử chưa có cửa phản công Hở hàm. Sinh lực thấp nhất của Hộ thể thuần trên đường thắng tăng từ 4 lên 15. Tửu thuần có trường hợp chỉ còn 2 sinh lực khi chọn kết thúc sớm.

Chạy thêm 12 lượt thực từ sau Suối Sấm với bốn bộ thuần trên cả ba lối và phát lại hai lựa chọn thưởng từ mỗi lượt. Cả 48 ca vào đầm với 31 sinh lực, 4 chân nguyên, túi trống và Nguyệt Quang chưa luyện đều có đường thắng trong 7–10 lượt.

## Hẻm Hàn Phong

Sau khi nhận phần thưởng Đầm Rễ Độc, chọn **Tới Hẻm Hàn Phong**. Lượt v10 nâng lên v11 tại đây. Trước trận, người chơi hồi tối đa 24 sinh lực và 3 chân nguyên, giữ phần thưởng Đầm Rễ Độc cùng bảo vật và vật phẩm, rồi chọn bộ Cổ. Điện Lang Hàn Phong có 120 sinh lực. Có ba bố cục đá theo mã lượt.

Đầu mỗi chu kỳ ba lượt, gió quét dọc từng hàng từ Tây sang Đông hoặc từ Đông sang Tây và gây 19 sát thương. Tảng đá đầu tiên trên đường gió che toàn bộ ô còn lại phía sau trong hàng đó. Mũi tên xanh lam đánh dấu vùng chịu đòn. Đợt kế tiếp đổi chiều, nên vị trí trú cũng thay đổi. Ở lượt sau đợt gió, Điện Lang vồ vào ô hiện tại của người chơi nếu trong tầm bốn ô và có đường ngắm, gây 17 sát thương rồi hồi thế. Nếu thiếu tầm hoặc đường ngắm, Điện Lang áp sát hoặc cắn người đứng kề.

Thắng trận, **Ấn Dẫn Phong** chiếm ô bảo vật. Trong mỗi trận, lần Di chuyển đầu tiên từ ô đang bị báo đòn sang ô an toàn khi còn thiếu chân nguyên hồi tối đa 2 chân nguyên. Chọn **Túi Hàn Dược** để giữ bảo vật hiện có, hồi tối đa 3 chân nguyên và nhận 2 Sinh Cơ Diệp. Phần thưởng chỉ nhận một lần và được phát lại đúng khi tải bản lưu.

### Kiểm cân bằng Hẻm Hàn Phong

Phát lại đường thắng Đầm Rễ Độc trước khi chọn thưởng, rồi thử cả hai món trên cùng đầu vào cho 16 cặp Cổ, bốn tư chất và ba bố cục. Phép tìm đường ưu tiên kết thúc sớm rồi chọn đường giữ sinh lực cao nhất trong các đường tìm được ở độ sâu đó.

| Thưởng từ Đầm Rễ Độc | Có đường thắng | Số lượt | Lượt trung bình | Sinh lực còn lại trung bình |
| --- | --- | --- | --- | --- |
| Tinh Lộ Tịnh Mạch | 192/192 | 4–19 | 11,67 | 18,12 |
| Cao giải độc | 192/192 | 7–16 | 11,87 | 24,81 |

Tinh Lộ nhanh hơn ở 77/192 cặp so sánh. Cao giải độc kết thúc với nhiều sinh lực hơn ở 120/192 cặp và dùng ít nhất một Sinh Cơ Diệp trong 42 ca. Bộ Ẩn thuần cần 15–19 lượt với Tinh Lộ và 14–16 lượt với Cao giải độc. Đường thắng thấp nhất còn một sinh lực với Tinh Lộ và bốn với Cao giải độc. Số liệu mô tả các đường thắng tìm được từ những đầu vào đã thử.

Kiểm thêm 24 lượt có nhật ký từ sau Suối Sấm đến Hẻm Hàn Phong, gồm bốn bộ thuần, ba lộ trình trước Lôi Nha Đài và hai phần thưởng Đầm Rễ Độc. Cả 24 lượt thắng. Phát lại được từng lựa chọn trong hai phần thưởng Hẻm Hàn Phong sau mỗi lượt.

## Đài Trấn Ấn

Sau khi nhận phần thưởng Hẻm Hàn Phong, chọn **Tới Đài Trấn Ấn**. Lượt v11 nâng lên v12 tại đây. Người chơi hồi tối đa 24 sinh lực và 2 chân nguyên, giữ bảo vật, Sinh Cơ Diệp và sức chứa đã có, rồi chọn bộ Cổ. Có ba bố cục đá và ô ấn theo mã lượt.

Thạch Giáp Lang có 124 sinh lực và chặn 8 sát thương trước khi giới hạn đòn đánh theo lượng sinh lực còn lại. Kết thúc Di chuyển trên một trong hai ô ấn tím để vô hiệu hóa giáp trong 5 lượt kế tiếp. Đi ngang qua ô hoặc đứng yên chỉ tiêu lượt theo nhịp thường. Tay không trúng lúc giáp vỡ cộng 4 sát thương. Màn hình báo số lượt giáp vỡ còn lại và mức giáp chặn trong phần xem trước.

Chấn Ấn báo vùng 3 × 3 quanh vị trí đầu lượt của người chơi, loại các ô đá và gây 18 sát thương. Lang hồi thế một lượt sau mỗi đợt. Né đòn bằng cách di chuyển ra ngoài vùng đỏ. Có thể đáp xuống ô ấn để vô hiệu giáp và kích hoạt Ấn Dẫn Phong trong cùng một lượt nếu đang thiếu chân nguyên.

Khi thắng, chọn **Thạch Tủy Luyện Thể** để Tay không gây thêm 3 sát thương trong các trận tiếp theo của lượt chơi hoặc **Hộp tiếp tế cổ trận** để nhận 6 nguyên thạch và một Sinh Cơ Diệp. Cả hai lựa chọn giữ bảo vật đang mang và chỉ nhận được một lần.

### Kiểm cân bằng Đài Trấn Ấn

Lấy tài nguyên sau Hẻm Hàn Phong trước khi nhận thưởng, gồm 16 cặp Cổ, bốn tư chất và ba bố cục. Mỗi cặp so sánh bắt đầu từ cùng trạng thái. Trong 192 đầu vào có 96 ca dùng Tinh Lộ Tịnh Mạch và 96 ca dùng Cao giải độc ở Đầm Rễ Độc.

| Thưởng từ Hẻm Hàn Phong | Có đường thắng | Lượt | Lượt trung bình | Sinh lực còn lại trung bình |
| --- | --- | --- | --- | --- |
| Ấn Dẫn Phong | 192/192 | 6–18 | 11,44 | 14,66 |
| Túi Hàn Dược | 192/192 | 5–15 | 11,02 | 16,63 |

Bản thử đầu có 84 cấu hình mà phép tìm thiếu đường thắng ở ít nhất một lựa chọn. Dời ô ấn gần lối tiếp cận, tăng thời gian khóa giáp từ 3 lên 5 lượt, thêm thưởng Tay không và giảm sát thương địch giúp tìm được đường thắng cho toàn bộ 384 ca ở bản chốt. Ấn Dẫn Phong kích hoạt ở 94/192 đường thắng. Túi Hàn Dược giúp thắng sớm hơn ở 46 cấu hình so với 8 cấu hình của Ấn. Cách tìm ưu tiên kết thúc sớm rồi giữ sinh lực trong các đường thắng tìm được, và đường thắng thấp nhất còn 1 sinh lực với Ấn hoặc 2 với Túi.

Kiểm thêm 48 lượt có nhật ký từ Suối Sấm qua ba lộ trình Nhị chuyển, hai phần thưởng Đầm Rễ Độc, hai phần thưởng Hẻm Hàn Phong và bốn bộ thuần. Cả 48 lượt thắng Đài Trấn Ấn. Hai lựa chọn thưởng cuối được phát lại từ mỗi lượt.

## Điện Trấn Mạch

Sau khi nhận thưởng Đài Trấn Ấn, chọn **Tới Điện Trấn Mạch** để nâng lượt v12 lên v13. Điểm chuẩn bị hồi tối đa 30 sinh lực và 3 chân nguyên, giữ bộ tài nguyên và cho chọn lại Cổ. Người chơi có thể chi 8 nguyên thạch để Dưỡng mạch một lần. Lựa chọn này tăng sức chứa chân nguyên thêm 1 trong lượt chơi, hồi đầy chân nguyên và hồi thêm tối đa 6 sinh lực. Màn chuẩn bị hiển thị túi nguyên thạch và chỉ số thực tế khi vào trận.

Thạch Vương có 140 sinh lực. Nội Chấn ảnh hưởng các ô cách boss tối đa hai bước theo hàng và cột. Ngoại Chấn đánh phần xa hơn. Đá chặn di chuyển và đòn bắn, đồng thời bị loại khỏi vùng báo. Sau mỗi đợt có một lượt hồi thế. Di chuyển từ ô bị báo đòn sang ô an toàn mở **Hở mạch**. Đòn trúng trong lượt hồi thế đó cộng 5 sát thương, có thể cộng dồn với Thạch Tủy. Từ 70 sinh lực trở xuống, ranh giới mở từ hai lên ba bước và đợt chấn mới gây 21 thay vì 18 sát thương. Đợt đang được báo giữ mẫu cho đến khi kết thúc.

Hạ Thạch Vương nhận **Ấn Trấn Mạch**, mở boss trong Luyện trận và giữ quyền luyện qua lượt mới. Sau trận, chọn **Châu Hoàn Nguyên** để thay bảo vật. Châu hoàn tối đa 2 chân nguyên vừa tiêu ở lần đầu dùng Cổ tốn chân nguyên mỗi trận. Người chơi cần đủ chân nguyên để thực hiện lần dùng đó. **Rương Trấn Mạch** giữ bảo vật đang mang và thêm 8 nguyên thạch cùng 2 Sinh Cơ Diệp. Chỉ nhận một lựa chọn trong mỗi lượt chơi.

### Kiểm cân bằng Điện Trấn Mạch

Phát lại Đài Trấn Ấn để lấy tài nguyên thật sau trận. So sánh hai lựa chọn từ cùng trạng thái với 16 cặp Cổ, bốn tư chất và ba bố cục. Ma trận dùng túi 6 nguyên thạch trước khi nhận thưởng. Cả hai đường mua Dưỡng mạch khi đủ tiền, nên Hộp tiếp tế đủ điều kiện và Thạch Tủy vào trận với sức chứa cũ.

| Thưởng từ Đài Trấn Ấn | Có đường thắng | Lượt | Lượt trung bình | Sinh lực còn lại trung bình |
| --- | --- | --- | --- | --- |
| Thạch Tủy Luyện Thể | 192/192 | 7–12 | 9,87 | 18,42 |
| Hộp tiếp tế cổ trận, mua Dưỡng mạch | 192/192 | 5–13 | 10,01 | 22,65 |

Thạch Tủy nhanh hơn ở 113/192 cấu hình. Hộp nhanh hơn ở 50/192 và giữ nhiều sinh lực hơn ở 97/192. Bộ Nguyệt thuần cần 5–7 lượt với Hộp và 7–8 lượt với Thạch Tủy. Ba bộ thuần Hộ thể, Tửu và Ẩn có lợi thế về số lượt với Thạch Tủy. Đây là đường thắng tự động ưu tiên kết thúc sớm, và các ca thử dùng Hộp chưa mua Dưỡng mạch cũng đều có đường thắng. Kiểm thêm 32 lượt có nhật ký từ Suối Sấm, phủ bốn bộ thuần và các cặp lựa chọn từ Đầm Rễ Độc, Hẻm Hàn Phong, Đài Trấn Ấn. Phát lại được cả hai chiến lợi phẩm boss từ mọi lượt.

## Bãi đá chân núi Tam Xoa

Trong truyện, chân nguyên Tứ chuyển là hoàng kim. Chó Thiết Giáp có màu đen và sở trường phòng ngự. Khi bước vào truyền thừa Khuyển Vương, cổ sư chỉ dùng được Ngự Khuyển nhất chuyển trong số Cổ phàm mang vào. Trận ở bãi đá là tình huống do demo thêm ở bên ngoài phúc địa. Vị trí này cho phép tiếp tục dùng những bộ Cổ đang có. [Chương 362](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-362.html) · [Chương 424](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-424.html) · [Chương 430](https://truyenfull.live/co-chan-nhan/chuong-430/)

Sau khi nhận thưởng Điện Trấn Mạch, chọn **Sang Tứ chuyển** để nâng bản lưu v13 lên v14. Trước trận hồi tối đa 22 sinh lực và 2 chân nguyên, giữ sức chứa, bảo vật và vật phẩm đã nhận. Giao diện hiển thị chân nguyên hoàng kim bằng nhãn và màu vàng. Số ô và chi phí dùng Cổ vẫn theo hệ thống chiến đấu hiện tại.

Chó Thiết Giáp có 132 sinh lực. Khi báo **Húc giáp**, nó khóa hướng Tây hoặc Đông theo vị trí người chơi. Cú húc gây 18 sát thương trên hàng phía trước và dừng trước tảng đá đầu tiên. Chó hồi thế một lượt sau cú húc, sau đó cắn hoặc áp sát. Hướng giữ giáp giữ nguyên đến đợt kế tiếp. Các đòn từ phía nó đang giữ giáp bị trừ tối đa 7 sát thương. Đòn từ cùng cột hoặc phía sau bỏ qua lớp chặn. Tay không từ những vị trí đó cộng thêm 4 sát thương. Hướng và lượng chặn hiển thị trên giao diện. Trận hiện dùng atlas thú bốn chân có sẵn với tông đen xám.

Thắng có thể dùng da làm **Giáp da Thiết Giáp**. Đây là trang bị của bản chuyển thể, chiếm ô bảo vật. Mỗi trận, lần đầu còn chịu sát thương sau khi Thủ thế được chặn thêm tối đa 5. Đổi da cho đoàn buôn nhận 7 nguyên thạch và giữ bảo vật đang mang. Hai lựa chọn được lưu qua nhật ký và chỉ nhận được một lần.

### Kiểm cân bằng Tam Xoa

Phát lại trận ở Điện Trấn Mạch để lấy đúng sinh lực, chân nguyên, vật phẩm, bảo vật và thưởng Đài Trấn Ấn trước khi nhận chiến lợi phẩm boss. So sánh hai món từ cùng trạng thái cho 16 cặp Cổ, bốn tư chất và ba bố cục. Lối chọn Rương giữ bảo vật cũ nếu có.

| Thưởng từ Điện Trấn Mạch | Có đường thắng | Lượt | Lượt trung bình | Sinh lực còn lại trung bình |
| --- | --- | --- | --- | --- |
| Châu Hoàn Nguyên | 192/192 | 7–14 | 9,95 | 26,94 |
| Rương Trấn Mạch | 192/192 | 7–14 | 10,25 | 29,53 |

Châu kích hoạt ở 126/192 đường thắng và giúp thắng sớm hơn ở 43 cấu hình ghép cặp. Rương giữ nhiều sinh lực hơn ở 54 cấu hình. Điểm kết thúc thấp nhất là 1 sinh lực với Châu và 11 với Rương trong phép tìm ưu tiên kết thúc sớm. Kiểm thêm 32 lượt có nhật ký từ Suối Sấm qua bốn bộ thuần. Phát lại được cả hai cách dùng da từ mỗi lượt.

## Trại tạm và Đường núi Tam Xoa

Sau khi xử lý da Thiết Giáp, **Đến trại tạm** nâng bản lưu từ v14 lên v15. Trại hồi tối đa 21 sinh lực và 3 chân nguyên trước khi áp dụng hiệu ứng bảo vật. Chọn nghỉ để hồi thêm tối đa 10 sinh lực, hoặc tốn 6 nguyên thạch lấy 2 Sinh Cơ Diệp. Giữ da thì Giáp da vẫn chặn thêm sát thương ở lần Thủ thế có hiệu lực đầu tiên. Đổi da thì giữ bảo vật cũ và có thêm nguyên thạch mua lá. Người chơi chọn lại bộ Cổ tại trại trước trận.

Trận nằm trên đường ngoài phúc địa. Cổ sư Nô đạo vô danh và khuyển thú là đối thủ của demo. Giữa trận có thể đổi mục tiêu bằng nút bên phải hoặc bấm ô đứng của địch. Hai đối thủ chặn di chuyển, chắn đường phóng và nhận Nguyệt Ấn riêng. Đòn trúng cổ sư lúc ra lệnh làm ngắt lệnh. Nếu nhận lệnh, khuyển vồ ô đã khóa trong tầm 5 ô có đường thông. Nếu bị chắn hoặc ngoài tầm, nó áp sát một ô. Hạ khuyển sẽ hủy đòn vồ đang chờ. Hạ cổ sư sẽ kết thúc trận. Màn dùng địa hình và atlas của demo với hai dấu phe, nhãn máu và vị trí riêng.

Sau trận, đoàn buôn chỉ lối lên cửa truyền thừa Tam Vương.

## Truyền thừa Khuyển Vương · Vòng đầu

Theo truyện, cột sáng vàng dẫn vào truyền thừa Khuyển Vương và cần luyện hóa Ngự Khuyển Cổ nhất chuyển. Ở vòng đầu, Cổ thu phục chó hoang mà không làm nó mất sinh lực. Vượt vòng nhận thêm một Ngự Khuyển Cổ, còn chó đã thu phục đi cùng vào vòng hai. [Chương 392](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-392.html) · [Chương 424](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-424.html)

Tại lối vào, demo cho đoàn buôn trao một Cổ sau khi người chơi dẹp đường. Bản lưu v15 nâng lên v16 khi tới cột sáng. Luyện hóa rồi bước qua cửa với ít nhất 1 chân nguyên. Bộ Cổ cũ, bảo vật và lá hồi sức được giữ trong trạng thái bên ngoài, phong cấm khi làm thử thách. Trong vòng đầu, người chơi có thể Di chuyển, Thủ thế và thôi động Ngự Khuyển Cổ. Sức chứa chân nguyên và sinh lực dùng từ lượt đang chơi.

Cự ly 2 ô, mức tiêu hao 1 chân nguyên và đá chặn đường phóng là luật quy đổi của demo. Có thể chờ chó tới gần hoặc đi vòng tránh đá. Thu phục kết thúc vòng ngay trước khi chó đáp trả. Nhật ký lưu được bước luyện hóa, vị trí chó qua từng lượt, sinh lực của chó đã thu phục và Cổ nhận cho vòng sau. Từ màn thưởng vòng đầu, chọn **Vào vòng hai**.

## Truyền thừa Khuyển Vương · Vòng hai

Trong truyện, ba chó hoang xông lên từ ba phía. Phương Nguyên sai chó từ vòng trước cản một con, dùng Ngự Khuyển mới thu phục con khác rồi phối hợp hai con để đánh hai đối thủ còn lại. Chúng mang theo thương thế sang vòng ba. Phúc địa tiếp tục giới hạn Cổ phàm được dùng. Chương này có ngoại lệ cho Xuân Thu Thiền là Tiên Cổ của Phương Nguyên. [Chương 424](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-424.html)

**Gò cỏ úa** lấy chó, sinh lực và chân nguyên từ kết quả vòng đầu. Khi chọn vào vòng hai, bản lưu v16 nâng lên v17. Không Khiếu có một Ngự Khuyển Cổ để dùng cho một chó hoang trong tầm 2 ô, đường phóng thông, tốn 1 chân nguyên. Chó đổi phe ngay, giữ thương thế và bỏ đòn đã báo ở phía địch. Người chơi chọn chó A hoặc B rồi ra lệnh đi tối đa 2 ô, hoặc áp một ô để táp. Các hành động này là quy đổi theo lượt của demo.

Mỗi chó hoang dự báo áp sát hoặc khóa một ô để táp. Chó đồng minh có thể chặn đường. Người chơi có thể rời ô bị khóa, điều chó ra chỗ khác hoặc dùng Ngự Khuyển để cắt một đòn. Vòng kết thúc khi dẹp hết chó hoang, giữ lại từng con sống với sinh lực thực tế. Nhật ký phát lại thứ tự lệnh, vị trí, phe, sinh lực và số Cổ còn. Từ kết quả vòng hai, chọn **Xuống hố đá**.

## Vòng ba Khuyển Vương · Hố đá dưới gò cỏ

Chương 424 kể Phương Nguyên bị sáu chó hoang vây. Hắn xuống hố, dựa lưng vào vách và xếp hai chó đã bị thương ở trước. Hai con khỏe của địch đến đầu tiên, bốn con bị thương đến chậm hơn. [Chương 424](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-424.html)

Bản lưu v17 nâng lên v18 khi xuống hố. Demo bắt đầu ở thế dựa vách và mở lối phía trước để sắp đội hình. Sáu đối thủ hiện trên sân. Hai con khỏe hành động ngay, bốn con bị thương bắt đầu ở lượt ba và bốn. Cổ sư, chó còn sống và Cổ còn lại lấy đúng từ vòng hai. Không có Cổ cấp thêm ở cửa hố. Vòng ba vẫn áp dụng luật phong cấm. Thắng lưu thương thế của từng chó sống sót.

Khung đứng đo theo vùng ảnh có alpha rõ ở cỡ chơi. Chó hoang thường cao khoảng 23 px tính cả đuôi. Huyền bào và Áo rêu cao khoảng 65–66 px. Giữ vòng phe và thanh sinh lực để đọc được từng con khi chúng chen ở lối hẹp. Các thú lớn như chó Thiết Giáp và Cuồng Điện Lang có cỡ riêng.

## Vòng bốn Khuyển Vương · Khe đá hai lối

Sau khi qua hố đá, chọn **Giữ cửa khe** hoặc **Vòng qua mỏm phải**. Hai thế mở cùng một chiến trường với ba bố cục theo mã lượt. Chúng đổi ô xuất phát của cổ sư, chó A và chó B. Ba chó hoang khỏe áp sát ngay, hai con bị thương tới sau. Các ô xuất phát và đợt áp sát là thiết kế demo. Quyền chọn đối thủ theo truyền thừa trong truyện bắt đầu từ vòng mười. [Chương 425](https://vietnamthuquan.eu/TacPham/co-chan-nhan-25730/chuong-425)

Vòng bốn lấy đúng sinh lực và chân nguyên của cổ sư, thương thế từng chó và số Ngự Khuyển còn lại ở kết quả vòng ba. Không cấp Ngự Khuyển mới ở khe. Các Cổ ngoài truyền thừa tiếp tục bị phong cấm. Chọn đội hình nâng nhật ký lên v23. Tải lại giữa trận giữ thế xuất phát đã chọn, vị trí từng con và lượt địch đã báo.

Cả hai thế được chơi qua từ cùng bản lưu cuối vòng ba. Mô phỏng thêm 42 cấu hình gồm hai thế, ba bố cục và bảy mức thương thế. Tất cả có đường thắng, gồm các trường hợp chỉ còn một chó chiến đấu và các trường hợp cổ sư còn 1 sinh lực. Đây là đường tìm được trong mô phỏng, dùng để kiểm khả năng vượt vòng.

## Vòng năm Khuyển Vương · Hẻm Vọng Thanh

Sau khi thắng Khe đá hai lối, chọn **Vào Hẻm Vọng Thanh**. Cả hai thế xuất phát của vòng bốn đều nối tới đây. Vòng mới giữ sinh lực hiện tại, sức chứa chân nguyên và lượng chân nguyên của cổ sư, sinh lực hiện tại và tối đa của từng chó, cùng số Ngự Khuyển còn lại. Chó đã gục vẫn nằm trong đàn với 0 sinh lực và không chiếm ô. Phúc địa tiếp tục phong cấm các Cổ ngoài thử thách.

Đầu lượt hai, chó đầu đàn báo **HÚ** trên sân. Táp trúng hoặc thu phục đúng con đang hú sẽ ngắt lệnh, kể cả khi đòn táp chưa hạ nó. Nếu tiếng hú hoàn tất, hai con chờ tiếp viện bắt đầu hành động ở lượt ba. Nếu ngắt được, chúng tới lượt sáu. Hẻm có ba bố cục theo mã lượt. Địa hình, tiếng hú và mốc lượt là thiết kế demo dựa trên vai trò điều đàn trong truyện. [Chương 425](https://vietnamthuquan.eu/TacPham/co-chan-nhan-25730/chuong-425)

Nhật ký v26 phát lại thương thế, lượt báo hú, thời điểm tiếp viện và kết quả. Hai thế vòng bốn đã được chơi tiếp qua vòng năm với một lượt ngắt hú và một lượt để hú hoàn tất. Mô phỏng tìm được đường thắng cho 21 cấu hình gồm ba bố cục và bảy mức thương thế, có trường hợp chỉ còn một chó hoặc cổ sư chỉ còn 1 sinh lực.

## Vòng sáu Khuyển Vương · Bãi đá Chặn Đường

Sau Hẻm Vọng Thanh, chọn **Vào Bãi đá Chặn Đường**. Cả hai kết quả tiếng hú đều dẫn tới vòng sáu. Sân giữ nguyên sinh lực từng chó, trần sinh lực, số Ngự Khuyển, sinh lực và chân nguyên của cổ sư. Chó đã gục vẫn có 0 sinh lực và không cản ô. Đội hình được đặt lại theo bố cục mở màn vòng sáu.

Nhấn `7` để chó A hoặc B đang chọn **Yểm hộ**, rồi chọn một chó đồng minh còn sống hoặc cổ sư ở ô liền kề theo cạnh. Hai bên đổi ô trong một lượt. Đòn táp đã báo vẫn nhắm ô cũ. Nếu chó khỏe đổi vào ô đang bị nhắm, nó chịu đòn để đồng minh bị thương rút ra. Lệnh không hồi sinh lực và không tốn chân nguyên. Cách đổi chỗ trên lưới là thiết kế demo lấy cảm hứng từ cách chỉ huy đàn chó yểm hộ và rút lui trong truyện. [Chương 425](https://vietnamthuquan.eu/TacPham/co-chan-nhan-25730/chuong-425)

Nhật ký v27 phát lại vị trí sau đổi chỗ, đòn táp và thương thế phát sinh. Đã qua vòng sáu từ cả kết quả ngắt hú và để hú hoàn tất, tải lại lúc mới vào, sau yểm hộ và khi thắng. Mô phỏng có đường thắng cho 21 cấu hình gồm ba bố cục và bảy mức thương thế, gồm trường hợp chỉ còn một chó hoặc cổ sư chỉ còn 1 sinh lực.

## Vòng bảy Khuyển Vương · Khe đá Hàm Sói

Từ kết quả vòng sáu, chọn **Vào Khe đá Hàm Sói**. Cả hai đường qua Hẻm Vọng Thanh đều giữ đúng sinh lực và trần sinh lực của từng con chó, kể cả chó đã gục. Cổ sư giữ sinh lực, chân nguyên và số Ngự Khuyển còn lại.

Đến lượt 2, 5, 8 và các lượt cách ba sau đó, chó đầu đàn báo **LAO** nếu có đối thủ thẳng hàng hoặc cột trong tầm ba ô. Sân tô tím đường đã báo. Đá hoặc chó hoang phía trước cắt đường. Cú lao khóa vào những ô đã báo và dừng ở mục tiêu đầu tiên, gây 7 sát thương cơ bản. Nếu không còn mục tiêu trên đường, chó đầu đàn tiến đến cuối dải. Di chuyển để né toàn bộ dải, Yểm hộ để đổi con chịu đòn, hoặc hạ hay thu phục chó đầu đàn trước khi nó đáp trả. Quy tắc cú lao là thiết kế demo dựa trên đột kích của đàn chó trong truyện. [Chương 425](https://vietnamthuquan.eu/TacPham/co-chan-nhan-25730/chuong-425)

Nhật ký v28 phát lại đường báo, vị trí sau cú lao, thương thế và kết quả. Cả đường ngắt hú và đường để hú hoàn tất đã chơi đến hết vòng bảy. Đã thử Yểm hộ chắn cú lao ở đường đầu và điều chó né dải tím ở đường còn lại. Ba bố cục đều có thể gặp theo mã lượt. Mô phỏng tìm được đường thắng cho 21 cấu hình gồm ba bố cục và bảy tình trạng thương thế.

## Vòng tám Khuyển Vương · Ngã ba Vách Đá

Từ kết quả vòng bảy, chọn **Vào Ngã ba Vách Đá**. Vách đá chia sân thành hai lối. Hai chó hoang khỏe bắt đầu tiến ngay, hai chó bị thương nhập trận lần lượt ở lượt 4 và 5. Nhãn **CHỜ** đánh dấu chó chưa đến lượt nhập trận. Có thể dùng **Yểm hộ** và các lệnh của đàn như ở vòng trước.

Địa hình, bố cục và nhịp tiếp viện là thiết kế demo. Mã lượt chọn một trong ba bố cục. Bản lưu v28 được nâng lên v29 khi vào vòng tám, với sinh lực, chân nguyên, số Cổ và thương thế của đàn giữ từ kết quả vòng bảy.

## Cửa Tam Vương và vòng đầu Tín Vương

Chương 392 ghi ba cột sáng ở Tam Xoa. Ngự Khuyển Cổ mở cửa vàng Khuyển Vương, Hạc Giấy Cổ mở cửa lam Tín Vương, Bạo Trứng Cổ mở cửa đỏ Bạo Vương. Chương 438 kể Hạc Giấy dẫn đường vào sương mù. Cổ sư và người Lông nhận cùng một phần nguyên liệu rồi so tài luyện Cổ trong phúc địa. [Chương 392](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-392.html) · [Chương 438](https://medoctruyencv.com/truyen/co-chan-nhan-1000000016/1000014158)

Trong demo, thắng cổ sư Nô đạo mở cửa Tam Vương. Có thể đi tiếp qua cột vàng, nhận Hạc Giấy để vào cột lam hoặc nhận Bạo Trứng để vào cột đỏ. Đài luyện trong sương có ba công đoạn. Người chơi đọc mức lửa, tăng hoặc hạ từng nấc rồi luyện công đoạn tương ứng. Mỗi thao tác hợp lệ tốn một lượt. Luyện sai nhiệt tốn lượt và giữ nguyên tiến độ phôi. Người Lông hoàn thành sau bảy lượt, còn người chơi được tính công đoạn cuối trước ở lượt thứ bảy. Thua dùng luồng Hồi sinh hiện có.

Bí phương của đài, mức lửa và giới hạn lượt thuộc thiết kế demo. Mã lượt chọn một trong ba bí phương. Bộ Cổ chiến đấu, bảo vật và việc hợp luyện trong Sổ bị phong cấm khi vào phúc địa. Hạc Giấy vẫn được ghi trong Sổ sau thử thách. Nhật ký v24 giữ chọn cửa, Hạc Giấy, nhiệt lò và tiến độ hai bên. Nhật ký cũ đi thẳng từ đường núi tới cột vàng vẫn phát lại.

## Vòng đầu Bạo Vương · Bãi đá núi lửa

Chương 466 mô tả bãi đá núi lửa đỏ nhạt, nơi người Trứng Gà Đỏ ra khỏi các nhà đá và vây Phương Nguyên. Phúc địa cho dùng một Bạo Trứng Cổ để vượt thử thách. Đoàn buôn tặng chìa khóa và cách chơi trên lưới là thiết kế demo. [Chương 392](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-392.html) · [Chương 466](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-466.html)

Sau cột đỏ, dùng các ô có chấm xanh để di chuyển một ô mỗi lượt. Đối thủ áp sát theo vị trí bạn đứng đầu lượt. Khi chúng đã ở sát bên, ô của bạn báo đỏ. Rời ô để tránh đòn hoặc Thủ thế tại chỗ để hồi 1 chân nguyên và giảm sát thương nhận. Đá chặn đường đi và không thể chọn làm tâm tác dụng.

Chọn **Ngắm Bạo Trứng** rồi chọn tâm cách 2–4 ô. Bàn hiện vùng chữ thập và số mục tiêu trúng trước khi chốt. Ngắm và hủy ngắm không trừ tài nguyên hay lượt. **Thi triển** dùng 1 chân nguyên và tiêu luôn Bạo Trứng trong Sổ Cổ. Nếu cả ba đối thủ nằm trong vùng, bạn vượt ải. Nếu còn đối thủ, lượt chơi đi vào Hồi sinh.

Nhật ký v25 ghi cột sáng, chìa khóa và từng lượt để tải lại vị trí hai bên, sinh lực và chân nguyên. Đã thử cả ba bố cục ở 1 sinh lực với 0 hoặc 1 chân nguyên đầu trận. Cả sáu cấu hình có đường thắng.

## Kiểm tra cơ chế và thứ tự làm tiếp

| Phần | Đã chơi được trong v29 | Mốc tiếp |
| --- | --- | --- |
| Mua đồ | Quầy trừ đúng nguyên thạch khi mua Sinh Cơ Diệp hoặc đổi bảo vật. Tải lại giữ túi, giá và món đã mua. | Kiểm thêm lối bỏ qua quầy và nhánh giữ nguyên thạch khi mở vùng mới. |
| Mua và nhận Cổ | Sổ ghi số còn lại và nguồn nhận. Quầy bán 3 Tiểu Quang với 4 nguyên thạch cùng Ngọc Bì giá 3. Chiến lợi phẩm ở hai màn Nhị chuyển cấp Tiểu Quang và Bạch Thỉ. | Kiểm giá và nguồn khi thêm bí phương của hệ khác. |
| Luyện Cổ | Đã có Nguyệt Mang tại quầy, Bạch Ngọc, Tứ Vị Tửu Trùng và Ẩn Lân trong Sổ Cổ. Mẻ thử thành công cố định. | Đối chiếu nguồn nguyên liệu khi mở Cổ bậc cao hơn. |
| Tạo sát chiêu | Liên Nguyệt và Bạch Quang Hộ Thể dùng chung ô 8, chỉ cấp theo Cổ Nhị chuyển cùng Tiểu Quang đang sở hữu. Đã so chi phí và hiệu quả đến Đường núi Tam Xoa. | Dùng cùng cấu trúc ô khi mở sát chiêu cho hệ khác. |
| Truyền thừa | Tám vòng Khuyển Vương và vòng đầu mỗi nhánh Tín Vương, Bạo Vương. Cửa Tam Vương dùng chìa khóa riêng từng nhánh. | Phát triển các vòng kế và chuẩn bị quyền chọn đối thủ từ vòng mười Khuyển Vương. |

Mỗi lần thêm bí phương hoặc màn mới, kiểm cả bộ sở hữu và bộ cấp sẵn. Tách luật của mỗi nhánh truyền thừa trước khi mở thêm cửa.

Bí phương Nguyệt Mang lấy từ chương 98. Liên Nguyệt là sát chiêu riêng của demo, dùng nguyên tắc phối hợp nhiều Cổ trong truyện. Giá, tầm, sát thương và cách hành động trên lưới là số của trò chơi. [Chương 98](https://truyenhh3d.com/truyen/co-chan-nhan/chuong-98) · [Chương 719](https://tangthuvienhd.com/truyen/co-chan-nhan/chuong-719.html)

## Sổ Cổ sở hữu

Sổ mở từ màn kết quả, quầy, xưởng hoặc trận đang chơi. Nút Quay lại đưa về đúng chỗ đang chơi, giữ nguyên lượt và tài nguyên. Sổ hiển thị bậc, số Cổ còn lại và nguồn đã nhận. Một Cổ đã dùng hết vẫn hiện với số lượng 0. Bộ cấp sẵn ở xưởng và sát chiêu đang có được trình bày riêng khỏi số Cổ sở hữu.

- Quầy giữ giá 4 nguyên thạch cho gói 3 Tiểu Quang và thêm Ngọc Bì giá 3 nguyên thạch. Gói Tiểu Quang giới hạn một lần mỗi quầy. Đã sở hữu Ngọc Bì từ quầy hoặc phần thưởng đầu lượt thì không thể mua trùng ở quầy sau.
- Sau khi thắng Sườn đá Mù Sương, nhận túi gồm 2 Tiểu Quang. Sau khi thắng Bãi Đá Suối Sấm, nhận hộp chứa 1 Bạch Thỉ. Hai phần thưởng được thiết kế cho demo. Người chơi chọn **Nhận chiến lợi phẩm** ở kết quả trước khi đi tiếp. Mỗi phần chỉ nhận được một lần trong lượt.
- Sổ phát lại từ nhật ký, gồm Nguyệt Quang đầu lượt, giao dịch, chiến lợi phẩm, đợt hợp luyện và Ngự Khuyển nhận hoặc dùng trong Khuyển Vương. Mở sổ không nâng bản lưu. Nhận chiến lợi phẩm mới hoặc mua Ngọc Bì ở quầy nâng bản lưu lên v19. Khi nâng từ v4–v6, nhật ký vẫn phát lại các màn trước lúc nhận thưởng theo luật cũ.

Ngọc Bì và Bạch Thỉ là hai thành phần của Bạch Ngọc trong truyện. [Chương 98](https://truyenhoan.com/co-chan-nhan/chuong-98.html)

## Hợp luyện Bạch Ngọc và Bạch Quang Hộ Thể

Từ màn kết quả Bãi Đá Suối Sấm, nhận Bạch Thỉ rồi mở **Sổ Cổ** trước khi vào trận tiếp. Hợp luyện tiêu đúng một Ngọc Bì và một Bạch Thỉ, nhận một Bạch Ngọc nhị chuyển. Bản thử dùng kết quả cố định, với nguyên liệu dựa vào bí phương chương 98. Chương 99 mô tả việc dùng nanh Lợn Rừng Vương để tăng xác suất thành công trong lần luyện của Phương Nguyên. [Chương 98](https://truyenhoan.com/co-chan-nhan/chuong-98.html) · [Chương 99](https://truyenhoan.com/co-chan-nhan/chuong-99.html)

**Bạch Quang Hộ Thể** là sát chiêu riêng của demo. Chọn phối từ Bạch Ngọc và Tiểu Quang đang sở hữu. Hai Cổ được giữ cả khi phối lẫn sau khi dùng. Mang Bạch Ngọc trong bộ chiến đấu để dùng phím `8`. Một lần mỗi trận, tốn 3 chân nguyên. Lớp phòng hộ chặn tối đa 9 sát thương mỗi đòn, trong hai đòn hoặc ba lượt tính từ lúc thi triển. Nó thay phiên với các lớp ngọc thường và không kích hoạt Phản đòn. Sổ cho đọc giữa trận và trong phúc địa, còn thao tác hợp luyện và phối chiêu dành cho điểm chuẩn bị bên ngoài.

Kịch bản cân bằng sau dùng cùng hai hành động. Hành động đầu là chiêu phòng thủ trong cột. Hành động kế là đánh tay không nếu còn đòn thứ hai. Các ô ghi tổng sinh lực mất trong hai hành động ở luật Nhị chuyển hiện tại.

| Sát thương đến | Thủ thế | Ngọc Bì | Bạch Ngọc | Bạch Quang |
| --- | ---: | ---: | ---: | ---: |
| 8 rồi 8 | 11 | 11 | 8 | 0 |
| 18 rồi 18 | 24 | 31 | 25 | 18 |
| Một đòn 24 | 8 | 19 | 13 | 15 |
| 24 rồi 8 | 16 | 27 | 21 | 15 |

Một phép tìm đường thắng ở Hẻm Đá Phục Kích và Lôi Nha Đài dùng ba bố cục và bốn Cổ Nhất chuyển đi cùng Bạch Ngọc. Cả 24 cấu hình có đường thắng khi có hoặc không có sát chiêu. Khi yêu cầu dùng Bạch Quang ít nhất một lần, cả 24 vẫn có đường thắng. Đường có dùng chiêu giữ nhiều sinh lực hơn đường đối chiếu ở 18 cấu hình. Đây là so sánh các đường mô phỏng, với thứ tự hành động có thể khác nhau.

Phát lại bản lưu v19 nâng lên v20 ở thao tác hợp luyện. Kiểm từng lượng nhập xuất, điều kiện sở hữu, trần hai lần chặn, hết hạn, cấp phím theo bộ Cổ và tải lại sau khi dùng chiêu.

## Chi phí và ô trang bị sát chiêu

| Bộ | Đường nhận Cổ | Giá thi triển và tác dụng |
| --- | --- | --- |
| Liên Nguyệt | Hợp luyện 1 Nguyệt Quang và 2 Tiểu Quang thành Nguyệt Mang. Giữ 1 Tiểu Quang để phối chiêu. Gói 3 Tiểu Quang giá 4 nguyên thạch, vừa đủ từ phần thưởng Sườn đá. Túi chiến lợi phẩm cấp 2 Tiểu Quang. Nếu dùng cả hai để hợp luyện, cần thêm 1 Tiểu Quang để phối chiêu. | 4 chân nguyên, 42 sát thương cơ bản, tầm 5 ô. Nguyệt Mang thường tốn 3, tầm 6 ô và cũng đạt 42 sát thương khi đã đặt ấn Nguyệt Quang. |
| Bạch Quang Hộ Thể | Ngọc Bì từ phần thưởng đầu lượt hoặc mua giá 3 nguyên thạch. Bạch Thỉ là chiến lợi phẩm sau Bãi Đá Suối Sấm. Giữ 1 Tiểu Quang phụ trợ từ túi Sườn đá hoặc quầy. | 3 chân nguyên, chặn tối đa 9 mỗi đòn trong tối đa hai đòn và ba lượt. Thủ thế có lợi hơn trước một đòn nặng. |

Trang bị một Cổ Nhị chuyển và một Cổ Nhất chuyển. Ô sát chiêu `8` đi theo Cổ Nhị chuyển tương ứng, kể cả khi phối hệ. Để có sát chiêu phải học và sở hữu cả Cổ chính lẫn Tiểu Quang. Tiểu Quang trong Sổ không chiếm ô Nhất chuyển và giữ nguyên số lượng khi trang bị hoặc thi triển. Bộ cấp sẵn vẫn dùng được các kỹ năng cơ bản. Hai sát chiêu dùng tối đa một lần mỗi trận và chịu phong cấm trong truyền thừa Khuyển Vương.

- Đối chiếu 228 cặp mô phỏng có và không có sát chiêu, với 3 bố cục mỗi màn, 4 Cổ Nhất chuyển, 44 sinh lực, 4 chân nguyên và 2 Sinh Cơ Diệp. Liên Nguyệt được thử từ Bãi Đá Suối Sấm đến Đường núi Tam Xoa, gồm nhánh tinh anh Ổ Điện Lang. Bạch Quang bắt đầu từ Hẻm Đá Phục Kích vì cần Bạch Thỉ từ màn trước. Mỗi cấu hình đều tìm được đường thắng ở cả hai cách trang bị.
- Liên Nguyệt được dùng trong 96/120 đường tìm được, rút lượt ở 43/120 cấu hình. Bạch Quang không xuất hiện khi ưu tiên kết thúc nhanh ở bài 44 sinh lực. Khi yêu cầu dùng Bạch Quang, cả 108 cấu hình vẫn có đường thắng, 74 cấu hình chặn được sát thương và 49 kết thúc với nhiều sinh lực hơn đường đối chiếu.
- Bài thử Bạch Quang bắt đầu với 18 sinh lực, 4 chân nguyên, 1 Sinh Cơ Diệp và ưu tiên giữ lá khi so các đường cùng số lượt. Sát chiêu được chọn ở 23/108 cấu hình. Có 19 cấu hình chặn được sát thương, trong đó có những lượt chặn đủ 18. Các phép thử tìm đường trong một số trạng thái cố định. Kết quả dùng để so vai trò trong chiến đấu, chưa đo tỷ lệ thắng của người chơi.

Giữ giá, tầm, sát thương và phòng hộ hiện có. Kiểm thêm mức đủ chân nguyên trước khi Châu Hoàn Nguyên hoàn phí, phát lại nhật ký v18 có Liên Nguyệt và tải lại lớp phòng hộ của v20.

## Hợp luyện Tứ Vị Tửu Trùng

Chương 121 mô tả hai Tửu Trùng được hợp luyện với rượu Dương Mai chua, rượu mật Hoàng Kim ngọt, rượu Khổ Bối đắng và Bạch Lương dịch cay. Thành phẩm tinh luyện chân nguyên Nhị chuyển và giúp tăng một tiểu cảnh giới. [Chương 121](https://truyenhoan.com/co-chan-nhan/chuong-121.html)

Trong demo, cả hai quầy bán gói 2 Tửu Trùng giá 4 nguyên thạch và một bộ bốn rượu giá 2 nguyên thạch. Có thể mua gói Tửu Trùng ở điểm dừng đầu rồi mua rượu sau khi thắng Bãi Đá Suối Sấm, hoặc để dành đủ 6 nguyên thạch mua cả hai ở quầy sau. Quầy ghi bốn tên rượu, còn Sổ theo dõi nguyên bộ trong mục nguyên liệu. Hợp luyện ngoài trận dùng trọn cả hai thành phần và thêm 1 Tứ Vị Tửu Trùng vào sở hữu. Giá, nguồn mua, mẻ thành công cố định và hiệu ứng chiến đấu dưới đây thuộc thiết kế demo.

Nhấn phím `7` với Tứ Vị trang bị để dùng hiệu ứng Tinh nguyên hiện có. Có thể ghép với Tửu Trùng cấp sẵn hoặc Cổ Nhất chuyển hệ khác. Không cấp thêm sát chiêu ô `8`. Quầy từ chối nếu đã mua món ở điểm dừng này hoặc thiếu nguyên thạch. Sổ chặn hợp luyện khi thiếu nguyên liệu, đang giao chiến hoặc còn trong phúc địa Khuyển Vương.

Bản lưu cũ không tự nhận nguyên liệu. Giao dịch mới nâng nhật ký lên v21. Khi tải lại, số rượu và Cổ được khôi phục bằng giao dịch đã ghi, gồm cả lượt hợp luyện và hiệu ứng trong trận.

## Hợp luyện Ẩn Lân

Chương 123 ghi bí phương dùng Ẩn Thạch và Ngư Lân. Chương 127 kể Phương Nguyên đổi Hắc Thỉ với Thanh Thư để lấy Ngư Lân. Các đoạn đã đối chiếu xác nhận vai trò nguyên liệu của Ngư Lân. Sổ để trống bậc của Cổ này. [Chương 123](https://tamhoan.com/co-chan-nhan/197826) · [Chương 127](https://medoctruyencv.com/truyen/co-chan-nhan-1000000016/1000013847)

Demo bán Ẩn Thạch với 3 nguyên thạch và Ngư Lân với 2 tại hai quầy. Có thể mua Ẩn Thạch ở điểm dừng đầu, qua Suối Sấm rồi mua Ngư Lân và giữ 1 nguyên thạch. Sổ Cổ hợp luyện ngoài trận, tiêu 1 Ẩn Thạch và 1 Ngư Lân để nhận 1 Ẩn Lân với kết quả cố định. Ẩn Lân sở hữu dùng cùng hiệu ứng mất dấu và cùng mức chân nguyên với bộ cấp sẵn. Mua hoặc hợp luyện ghi vào nhật ký v22. Phúc địa Khuyển Vương vẫn khóa bí phương và thi triển Ẩn Lân.

## Đồ họa trong trận

Godot dùng các khung của bảy Cổ và Sinh Cơ Diệp cho cả Huyền bào và Áo rêu. Nguyệt Mang bay theo hàng riêng khi có Nguyệt Ấn. Ngọc Bì và Bạch Ngọc có khung tụ, duy trì và va chạm riêng. Tứ Vị đổi dấu sáng theo số lần tăng lực còn lại. Khi Ẩn Lân làm đòn nhắm trượt, Điện Lang hiện dấu mất mục tiêu đúng nhịp. Sinh lực tăng ở khung trị thương Sinh Cơ Diệp và chân nguyên tăng tại khung Tửu Trùng có hiệu lực.

Mặt nước Suối Sấm nối theo bốn cạnh của các ô nước đã lưu. Dấu điện tím chỉ phủ các ô đang bị đòn khóa. Hẻm Đá vẽ ô nứt đi được và đá chặn theo dữ liệu bàn, đồng thời dùng dấu hổ phách cho đá rơi. Hàng lao của tinh anh và quét của Cuồng Điện Lang dùng chung hệ dấu theo hướng và bỏ qua ô đá.

PNG và thiết lập nhập của Godot nằm ở các thư mục asset tương ứng. Nguồn chỉnh sửa, bảng khung và ảnh duyệt được lưu tại các commit bàn giao. [Ngọc Bì và Sinh Cơ](https://github.com/whaticando0110/cochannhan-web-demo/commit/971abaa) · [Nguyệt Mang và Bạch Ngọc](https://github.com/whaticando0110/cochannhan-web-demo/commit/5205ab5) · [Tửu và Suối Sấm](https://github.com/whaticando0110/cochannhan-web-demo/commit/d42a56a) · [Ẩn và Hẻm Đá](https://github.com/whaticando0110/cochannhan-web-demo/commit/d19a143) · [Vách che và đòn theo hàng](https://github.com/whaticando0110/cochannhan-web-demo/commit/f5fc683)

<details>
<summary>Kế hoạch của bản thử thú triều trước đây</summary>

Tài liệu này ghi kế hoạch của bản thử thú triều. Hướng web hiện hành là [roguelike theo lượt](../README.md), dùng lại Đại điển Khai Khiếu làm phần mở đầu.

Bản hiện tại chơi được từ Đại điển Khai Khiếu qua cảnh Cuồng Điện Lang đánh lũy, báo tin ở hậu trại và theo đội trưởng qua đường rừng đến cuộc chạm trán một con sói. Bản đồ 42 × 26 ô đã có tìm đường, đi bộ, chạy, lối giữa cầu thang và giao chiến thời gian thực. Trận Đấu nhanh ở Thềm Hứng Mây giữ chế độ đánh theo lượt.

## Mạch của bản demo

Chọn giới tính và Cổ nhất chuyển → Khai Khiếu, hiện tư chất → Sơn Trại trong thú triều → theo đồng đội qua lối hông → cùng NPC đánh đợt sói đầu → Sói Vương áp sát → rút lui, đồng đội đỡ đòn → rơi xuống vách núi → thử một tương tác truyền thừa → cảnh kết.

Kịch bản mở đầu nối lễ Khai Khiếu sang thú triều bằng một đoạn chuyển thời gian ngắn. Tĩnh Nghi đưa người chơi qua bài học phòng thủ, rồi sai đi gọi viện binh khi Cuồng Điện Lang xuất hiện. Đội trưởng phái hai cổ sư lên lũy và dẫn người chơi qua cổng đông bên hông tới điểm tập kết. Kịch bản tiếp theo đặt đội viện trợ đang phá vòng vây trong rừng. Một Điện Lang tách đàn phát hiện người chơi và mở trận hướng dẫn theo lượt. Sau trận, người chơi tới nói chuyện với đội. [Brief Sơn Trại trong thú triều](brief-co-nguyet-son-trai.md) · [Bố cục rừng để duyệt](forest-ambush/README.md)

## Thứ tự làm

| Mốc | Phần làm | Điều kiện hoàn thành |
| --- | --- | --- |
| 1 | Dựng luồng dẫn truyện từ màn chọn nhân vật đến trận sói hiện có bằng các cảnh ngắn. Nối giới tính, Cổ đã chọn và tư chất vào trạng thái người chơi. | Chơi được từ màn mở đầu đến lượt đầu của trận. Nút chơi lại đưa về đầu, còn thử lại trận giữ lựa chọn ban đầu. |
| 2 | Dựng Sơn Trại lúc thú triều từ tileset đang có. Thêm dấu hiệu giao chiến trên lũy, đồng đội ở ngã rẽ và lối hông ra rừng. | Người chơi nhìn ra đường cần đi, có thể khám phá sân và lũy, đến điểm hẹn bằng phím hoặc cảm ứng. |
| 3 | Thấy đội viện trợ phá vây. Một Điện Lang phát hiện người chơi, mở bài hướng dẫn đánh theo lượt. | Cả hai skin chơi được từ lúc thấy đội tới sau trận và tương tác với đội viện trợ. Hướng dẫn bám hành động và ý định thật của đối thủ. |
| 4 | Sói Vương xuất hiện sau đợt đầu. Mục tiêu đổi sang rút lui và hiện ô thoát. Tại đó, đồng đội đỡ đòn rồi nhân vật rơi xuống vách núi. | Người chơi nhìn thấy mục tiêu mới và tự điều khiển tới lối thoát. Cảnh rơi phát một lần rồi chuyển vị trí sang khu truyền thừa. |
| 5 | Dựng khoang truyền thừa và một tương tác có kết quả rõ ràng. Phát cảnh kết rồi hiện lựa chọn chơi lại. | Có thể hoàn thành toàn bộ demo từ lần vào đầu tiên đến cảnh kết bằng bàn phím hoặc cảm ứng. |

## Việc cụ thể đầu tiên

- Map Đại điển Khai Khiếu được dựng trước dưới dạng màn chơi riêng, với vườn Nguyệt Lan, áp lực nguyên khí và tư chất tính theo độ sâu. [Luật và nguồn truyện](dai-dien-khai-khieu.md)
- Phác ba màn theo thứ tự **Chọn nhân vật → Chọn Cổ nhất chuyển → Khai Khiếu**. Hai giới tính hiển thị cùng một bộ thông tin. Mẫu nam dùng Huyền bào, mẫu nữ lấy từ bộ đã duyệt trước khi nối vào game.
- Nối kết quả Đại điển vào hồ sơ nhân vật và hiện tác dụng cụ thể trên thanh chân nguyên. Chốt danh sách Cổ nhất chuyển từ dữ liệu dự án trước khi gắn chỉ số.
- Nối cảnh Khai Khiếu với điểm xuất phát trên map hiện có. Chèn báo động và mục tiêu gặp đồng đội làm tín hiệu chuyển cảnh.
- Thử hai giới tính, mỗi Cổ khởi đầu, chơi lại và thử lại trận trên máy tính và điện thoại trước khi dựng các cảnh tiếp theo.

</details>
