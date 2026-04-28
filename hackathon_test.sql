create database test_45_phut;
use test_45_phut;
-- Tạo 4 bảng Users , Auction_Items , Bids , Winners với đúng cấu trúc, kiểu dữ liệu, khóa chính, khóa ngoại.
-- Thêm ràng buộc UNIQUE cho cặp (item_id, user_id) 
create table Users (
	user_id varchar(5) primary key not null,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(15) not null,
    account_type varchar(50) not null,
    join_date date not null
);
create table Auction_Items (
	item_id varchar(5) primary key not null,
    item_name varchar(100) not null unique,
    category varchar(50) not null,
    start_price decimal(15,2) not null,
    end_time datetime not null,
    status varchar(20) not null
);
create table Bids (
	bid_id int primary key not null auto_increment,
    bid_amount decimal(15,2) not null,
    bid_time datetime not null,
    item_id VARCHAR(5) not null,
    foreign key (item_id) references Auction_Items(item_id),
    user_id varchar(5) not null,
    foreign key (user_id) references Users(user_id),
    unique(item_id,user_id)
);
create table Winners (
	winner_id int primary key not null auto_increment,
    final_price decimal(15,2) not null,
    win_date date not null,
    item_id VARCHAR(5) not null,
    foreign key (item_id) references Auction_Items(item_id),
    user_id varchar(5) not null,
    foreign key (user_id) references Users(user_id),
    unique(item_id,user_id)
);
-- Chèn dữ liệu (10 điểm):
insert into Users value 
('U01','Nguyễn Anh Quân', 'quan.na@gmail.com', '0912345678', 'Premium', '2025-01-10'),
('U02','Trần Minh Tú', 'tu.tm@gmail.com', '0987654321', 'Standard', '2025-02-15'),
('U03','Lê Thu Thủy', 'thuy.lt@gmail.com', '0978123456', 'Premium', '2025-03-20'),
('U04', 'Phạm Gia Bảo', 'bao.pg@gmail.com', '0909876543', 'Standard', '2025-04-12');
insert into Auction_Items value 
('I01','Rolex Datejust 1970', 'Jewelry', 50000000, '2025-11-20 20:00:00', 'Active'),
('I02','Tranh sơn dầu Phố Cổ', 'Art', 15000000, '2025-11-21 18:00:00', 'Active'),
('I03','Macbook Pro M3 Max', 'Tech', 35000000, '2025-11-15 10:00:00', 'Closed'),
('I04','Rượu vang đỏ 1990', 'Collectible', 10000000, '2025-12-05 21:00:00', 'Active');
insert into Bids(bid_id,item_id,user_id,bid_amount,bid_time) value 
(1,'I01', 'U01', 55000000, '2025-11-10 09:00:00'),
(2,'I02', 'U02', 16000000, '2025-11-10 10:30:00'),
(3,'I01', 'U03', 60000000, '2025-11-11 14:00:00'),
(4,'I03', 'U04', 36000000, '2025-11-12 08:00:00'),
(5,'I02', 'U01', 17500000, '2025-11-12 15:20:00');
-- Sản phẩm 'I01' (Rolex) cực kỳ hot -> tăng giá khởi điểm (start_price) thêm 15%.
update Auction_Items
set start_price = start_price * 1.15
where item_id = 'I01' ;
-- Cập nhật account_type của người dùng 'U02' thành 'VIP'.
update Users
set account_type = 'VIP'
where user_id = 'U02'; 
-- Xóa tất cả các lượt trả giá (Bids) có số tiền nhỏ hơn 15,000,000.
set sql_safe_updates = 0;
delete from Bids
where bid_amount < 15000000;
-- Thêm ràng buộc cho cột bid_amount: số tiền trả giá phải lớn hơn 0.
alter table Bids
modify column bid_amount decimal(15,2) check(bid_amount > 0);
-- Thiết lập giá trị mặc định cho cột status trong bảng Auction_Items là 'Active'.
alter table Auction_Items 
modify column status varchar(20) default 'Active';
-- Thêm cột location (VARCHAR(100)) vào bảng Users sau khi tạo bảng.
alter table Users 
add column location VARCHAR(100);
-- Liệt kê tất cả các sản phẩm thuộc danh mục 'Tech' hoặc 'Jewelry'.
select item_id,item_name,category,start_price,end_time,status
from Auction_Items
where category = 'Tech' or category = 'Jewelry';
-- Lấy thông tin full_name, email của những người dùng có tên chứa ký tự 'a'.
select full_name,email
from Users
where full_name like '%a%';
-- Hiển thị danh sách các sản phẩm gồm item_id, item_name, end_time, sắp xếp theo end_time tăng dần.
select item_id,item_name,end_time
from Auction_Items
order by end_time asc;
-- Lấy ra 3 sản phẩm có giá khởi điểm (start_price) cao nhất.
select item_id,item_name,category,start_price,end_time,status
from Auction_Items
order by start_price desc
limit 3;
-- Hiển thị item_name, category từ bảng Auction_Items, bỏ qua sản phẩm đầu tiên và lấy 2 sản phẩm tiếp theo.
select item_name,category
from Auction_Items
limit 2 offset 1;
-- Giảm giá khởi điểm 10% cho tất cả các sản phẩm có end_time diễn ra trong buổi sáng (trước 12:00).
update Auction_Items
set start_price = start_price * 0.9
where time(end_time) < '12:00:00';
-- Chuyển đổi toàn bộ full_name của người dùng thành chữ in thường.
update Users
set full_name = lower(full_name);
-- Xóa tất cả sản phẩm có trạng thái 'Canceled' (nếu có) và xử lý ràng buộc khóa ngoại với bảng Bids.
delete from Bids
where item_id in (select item_id from Auction_Items where status = 'Canceled');
delete from Auction_Items
where status = 'Canceled' ;
-- Hiển thị bid_id, full_name (người dùng), item_name (sản phẩm), bid_amount của các lượt trả giá cho sản phẩm đang ở trạng thái 'Active'.
select b.bid_id,u.full_name, item_name, b.bid_amount 
from Bids b
inner join Users u on  b.user_id = u.user_id
inner join Auction_Items Ai on b.item_id = Ai.item_id
where Ai.status = 'Active';
-- Liệt kê tất cả các sản phẩm (item_name) và danh sách người dùng đã trả giá cho nó. Hiển thị cả những sản phẩm chưa có lượt trả giá nào.
select i.item_name,u.full_name
from Auction_Items i
left join Bids b on i.item_id = b.item_id
left join Users u on b.user_id = u.user_id;
-- Tính tổng số tiền trả giá (bid_amount) cho mỗi sản phẩm.
select i.item_name,sum(b.bid_amount) as total_bids
from Auction_Items i
inner join Bids b on b.item_id = i.item_id
group by i.item_id,i.item_name;
-- Thống kê số lượng sản phẩm mà mỗi người dùng đã tham gia đấu giá. Chỉ hiển thị những người tham gia từ 2 sản phẩm trở lên.
select u.full_name,count(b.item_id) as total_items
from Users u 
inner join Bids b on u.user_id = b.user_id
group by u.user_id,u.full_name
having count( b.item_id ) >= 2;
-- Lấy thông tin các lượt trả giá có số tiền (bid_amount) thấp hơn số tiền trả giá trung bình của toàn bộ sàn.
select bid_id,item_id,user_id,bid_amount,bid_time
from Bids 
where bid_amount < (select avg(bid_amount) from Bids);
-- Hiển thị full_name và account_type của những người dùng đã trả giá cho sản phẩm "Rolex Datejust 1970".
select u.full_name,u.account_type 
from Users u
inner join Bids b on b.user_id = u.user_id
inner join Auction_Items Ai on b.item_id = Ai.item_id
where Ai.item_name = "Rolex Datejust 1970";
-- Liệt kê danh sách các sản phẩm có thời gian kết thúc đấu giá trong tháng 11 năm 2025.
select item_id,item_name,category,start_price,end_time,status
from Auction_Items
where end_time >= '2025-11-01 00:00:00' and end_time <= '2025-11-30 23:59:59';
-- Tìm người dùng đang dẫn đầu (trả giá cao nhất) cho mỗi sản phẩm.
select Ai.item_name,u.full_name,b.bid_amount as max_bids
from Bids b
inner join Users u on b.user_id = u.user_id
inner join Auction_Items Ai on b.item_id = Ai.item_id
where b.bid_amount = (select max(bid_amount) from Bids where item_id = Ai.item_id);


