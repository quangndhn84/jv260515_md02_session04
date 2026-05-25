/*
    CREATE TABLE [table_name](
        -- Khai báo các cột
        column_name datatype constraints
    )
*/
/*
    Tạo bảng từ thực thể danh mục có các thuộc tính là:
        - Mã danh mục - Thuộc tính chính
        - Tên danh mục
        - Mô tả danh mục
        - Trạng thái danh mục
*/
CREATE SCHEMA ecomerce;
-- PRIMARY KEY = NOT NULL + UNIQUE
CREATE TABLE ecomerce.categories(
    catalog_id SERIAL PRIMARY KEY,
    catalog_name VARCHAR(100) NOT NULL UNIQUE,
    catalog_description TEXT,
    catalog_status  BOOLEAN DEFAULT (TRUE)
);
/*
    Tạo bảng từ thực thể sản phẩm gồm các thuộc tính:
        - Mã sản phẩm: Pxxx, thuộc tính chính
        - Tên sản phẩm
        - Giá sản phẩm - có giá trị lớn hơn 0
        - Tiêu đề sản phẩm
        - Trạng thái sản phẩm
    Danh mục 1:N Sản phẩm
*/
CREATE TABLE ecomerce.products(
    pro_id CHAR(4) PRIMARY KEY,
    pro_name VARCHAR(200) NOT NULL UNIQUE,
    pro_price NUMERIC(10,2) CHECK(pro_price>0),
    pro_title TEXT,
    pro_status BOOLEAN DEFAULT(TRUE),
    -- Khóa ngoại thể hiển liên kết 1-N
    -- Khai báo khóa ngoại
    catalog_id INT,
    -- Tạo khóa ngoại tham chiếu tới khóa chính của bảng categories
    FOREIGN KEY (catalog_id) references  ecomerce.categories(catalog_id)
);
/*
    THỂ HIỆN LIÊN KẾT 1:1
    - CÁCH 1: Tạo khóa ngoại ở bất cứ bảng nào và cho rằng buộc UNIQUE
    - CÁCH 2: Dùng khóa chính tạo thành khóa ngoại
*/
CREATE TABLE ecomerce.product_info(
    pro_info_id SERIAL PRIMARY KEY ,
    -- C2: FOREIGN KEY(pro_info_id) REFERENCES ecommerce.products(pro_id)
    pro_info_name VARCHAR(100) NOT NULL,
    pro_info_value FLOAT,
    -- C1: Khóa ngoại unique --> 1:1
    pro_id INT UNIQUE,
    FOREIGN KEY (pro_id) REFERENCES ecomerce.products(pro_id)
);

-- Thêm cột năm sản xuất vào bảng product
ALTER TABLE ecomerce.products
    ADD COLUMN pro_year INT;
-- Sửa dữ liệu cột pro_year thành char(4)
ALTER TABLE ecomerce.products
    ALTER COLUMN pro_year TYPE CHAR(4);
-- Xóa cột pro_year
ALTER TABLE ecomerce.products
    DROP COLUMN pro_year;

-- Xóa cấu trúc bảng
DROP TABLE ecomerce.product_info;
-- Xóa cấu trúc bảng categories
DROP TABLE ecomerce.categories;

-- Thêm 1 danh mục gồm các thông tin: tên danh mục, mô tả, trạng thái
INSERT INTO ecomerce.categories(catalog_name, catalog_description, catalog_status)
VALUES ('Đồ điện lạnh','Danh mục đồ điện lạnh',TRUE);
SELECT * FROM ecomerce.categories;
SELECT * FROM ecomerce.products;
-- Thêm 2 danh mục gồm thông tin: mô tả, tên danh mục
INSERT INTO ecomerce.categories(catalog_description, catalog_name)
VALUES ('Danh mục đồ chơi','Đồ chơi'),
       ('Danh mục đồ ăn','Đồ ăn');
-- Thêm 1 sản phẩm với đầy đủ thông tin
INSERT INTO ecomerce.products
VALUES ('P005','Bánh mỳ',2,'Bánh mỳ sài gòn',true,10);
-- Cập nhật danh mục có mã là 10 với tên 'Đồ ăn trung quốc', trạng thái là FALSE
UPDATE ecomerce.categories
SET catalog_name = 'Đồ ăn trung quốc',
    catalog_status = FALSE
WHERE catalog_id = 10;
-- Cập nhật toàn bộ các danh mục với trạng thái là FALSE
UPDATE ecomerce.categories
SET catalog_status = FALSE;
-- Cập nhật tên sản phẩm thành 'Sản phẩm mới, giá là 25 với sản phẩm có mã là P002
-- Xóa danh mục có tên là danh mục đồ chơi
DELETE FROM ecomerce.categories
WHERE catalog_name = 'Đồ chơi';
-- Xóa danh mục có mã là 10
DELETE FROM ecomerce.categories
WHERE catalog_id = 10;
-- Xóa sản phẩm có mã là P002
-- Lấy ra ngày giờ server cài đặt CSDL Postgres
SELECT CURRENT_DATE;
/*
    SELECT: Các từ khóa có thể sử dụng
    - column: liệt kê các cột cần lấy dữ liệu
    - *: lấy tất cả dữ liệu trong bảng
    - Sử dụng các toán tử toán học: +, -, *, /
    - Sử dụng các hàm có sẵn của Postgres
    - distinct: lấy các dữ liệu không trùng lặp
*/
-- Lấy ra mã danh mục, tên danh mục và trạng thái danh mục
SELECT c.catalog_id, c.catalog_name, c.catalog_status
FROM ecomerce.categories AS c;
-- Lấy ra toàn bộ thông tin danh mục
SELECT *
FROM ecomerce.categories; -- Không tối ưu về tốc độ truy vấn --> không sử dụng *
SELECT c.catalog_id,c.catalog_name, c.catalog_description, c.catalog_status
FROM ecomerce.categories c;
-- Lấy thông tin sản phẩm gồm mã sản phẩm, tên sản phẩm, giá *2
SELECT p.pro_id,p.pro_name,p.pro_price * 2 AS NEW_PRICE
FROM ecomerce.products p;
-- Lấy ra giá lớn nhất, nhỏ nhất, giá trung bình, tổng giá của các sản phẩm
SELECT max(p.pro_price), min(p.pro_price), avg(p.pro_price), sum(p.pro_price)
FROM ecomerce.products p;
-- Lấy ra tất cả các danh mục đã có sản phẩm
SELECT DISTINCT p.catalog_id
FROM ecomerce.products p;
/*
    WHERE: các từ khóa sử dụng trong mệnh đề where
    - Toán tử so sánh (quan hệ): =, >, <, >=, <=, <>
    - Toán tử logic: AND, OR, NOT
    - BETWEEN a AND b: trong khoảng từ a đến b
    - IN (a,b,c): là 1 trong các giá trị a hoặc b hoặc c
    - LIKE: so sánh tương đối với các chuỗi
        + Ký tự %: Đại diện cho 0, 1 hoặc nhiều ký tự
        + ký tự _ : đại diện cho 1 ký tự
    - Khi so sánh với giá trị NULL thì phải so sánh với từ khóa IS NULL | IS NOT NULL
*/
-- Lấy ra các sản phẩm có giá lớn hơn 5
SELECT *
FROM ecomerce.products p
WHERE p.pro_price > 5;
-- Lấy ra các sản phẩm có giá lớn hơn hoặc bằng 5 và nhỏ hơn hoặc bằng 10
SELECT *
FROM ecomerce.products p
WHERE p.pro_price >= 5 AND p.pro_price <=10;
SELECT *
FROM ecomerce.products p
WHERE p.pro_price BETWEEN 5 AND 10;
-- Lấy ra các sản phẩm có giá là 5 hoặc 10 hoặc 15 hoặc 20
SELECT *
FROM ecomerce.products p
WHERE p.pro_price IN (5,10,15,20);
-- Lấy ra các danh mục có tên là 'Đồ ăn nhanh'
SELECT *
FROM ecomerce.categories c
WHERE c.catalog_name = 'Đồ ăn nhanh';
SELECT *
FROM ecomerce.categories c
WHERE c.catalog_name LIKE 'Đồ ăn nhanh';
-- Lấy ra các danh mục có tên bắt đầu là Đồ ăn
SELECT *
FROM ecomerce.categories c
WHERE c.catalog_name LIKE 'Đồ ăn%';
-- Lấy ra các danh mục chứ chữ 'ăn'
SELECT *
FROM ecomerce.categories c
WHERE c.catalog_name LIKE '%ăn%';
-- Lấy ra các danh mục có ký tự tự thứ 2 là 'ồ'
SELECT *
FROM ecomerce.categories c
WHERE c.catalog_name LIKE '_ồ%';
-- Lấy ra các danh mục có mô tả là NULL
SELECT *
FROM ecomerce.categories c
WHERE c.catalog_description IS NULL;
/*
    ORDER BY: sắp xếp dữ liệu tăng dần hoặc giảm dần
        + ASC: tăng dần (mặc định)
        + DESC: giảm dần
*/
-- Lấy ra các sản phẩm sắp xếp theo giá tăng dần
SELECT *
FROM ecomerce.products p
ORDER BY p.pro_price ASC;
-- Lấy ra các sản phẩm sắp xếp theo giá tăng dần, các sản phẩm có giá bằng nhau sắp xếp theo tên giảm dần
SELECT *
FROM ecomerce.products p
ORDER BY p.pro_price, p.pro_name DESC;
/*
    LIMIT: lấy bao nhiêu dữ liệu
    OFFSET: lấy từ vị trí nào
*/
-- Lấy 3 sản phẩm đầu tiên
SELECT *
FROM ecomerce.products p
LIMIT 3;
-- Lấy 2 sản phẩm từ vị trí thứ 3
SELECT *
FROM ecomerce.products p
LIMIT 2 OFFSET 3;