CREATE DATABASE IF NOT EXISTS db05 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db05;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE products (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(500),
    price DECIMAL(12, 2) NOT NULL,
    image_url VARCHAR(255),
    stock INT NOT NULL DEFAULT 0,
    category_id BIGINT,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories (id)
) ENGINE=InnoDB;

CREATE TABLE orders (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_number VARCHAR(40) NOT NULL UNIQUE,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(50) NOT NULL,
    address VARCHAR(255) NOT NULL,
    total_amount DECIMAL(12, 2) NOT NULL,
    status VARCHAR(30) NOT NULL,
    created_at DATETIME NOT NULL
) ENGINE=InnoDB;

CREATE TABLE order_items (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    order_id BIGINT,
    product_id BIGINT,
    quantity INT NOT NULL,
    unit_price DECIMAL(12, 2) NOT NULL,
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders (id),
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products (id)
) ENGINE=InnoDB;

CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(60) NOT NULL UNIQUE,
    password VARCHAR(120) NOT NULL,
    role VARCHAR(20) NOT NULL,
    merchant_status VARCHAR(20) DEFAULT 'NONE'
) ENGINE=InnoDB;

CREATE TABLE auth_tokens (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    token VARCHAR(80) NOT NULL UNIQUE,
    user_id BIGINT,
    expires_at DATETIME NOT NULL,
    CONSTRAINT fk_auth_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB;

INSERT INTO categories (name) VALUES
('Tops'),
('Bottoms'),
('Outerwear');

INSERT INTO products (name, description, price, image_url, stock, category_id) VALUES
('Classic Oxford Shirt', 'Slim fit cotton oxford shirt for business casual', 299.00, 'https://picsum.photos/seed/shirt1/400/400', 50, 1),
('Everyday Crew Tee', 'Heavyweight cotton tee with relaxed cut', 129.00, 'https://picsum.photos/seed/tee1/400/400', 80, 1),
('Tailored Chino', 'Tapered chino pants with stretch for comfort', 349.00, 'https://picsum.photos/seed/pants1/400/400', 60, 2),
('Selvedge Denim', '12oz raw denim with clean straight fit', 499.00, 'https://picsum.photos/seed/denim1/400/400', 40, 2),
('Lightweight Bomber', 'Matte nylon bomber jacket for early fall', 699.00, 'https://picsum.photos/seed/bomber1/400/400', 25, 3),
('Wool Topcoat', 'Single-breasted wool topcoat for winter commutes', 1299.00, 'https://picsum.photos/seed/coat1/400/400', 15, 3);

INSERT INTO users (username, password, role, merchant_status) VALUES
('user01', '$2a$10$X6VqkIj/a9ZXQ6mE6xPDWeA5fEU36LFEe3cLoMKPxeY0F38hO3Sce', 'USER', 'NONE'),
('merchant01', '$2a$10$X6VqkIj/a9ZXQ6mE6xPDWeA5fEU36LFEe3cLoMKPxeY0F38hO3Sce', 'MERCHANT', 'APPROVED'),
('admin01', '$2a$10$X6VqkIj/a9ZXQ6mE6xPDWeA5fEU36LFEe3cLoMKPxeY0F38hO3Sce', 'ADMIN', 'NONE')
ON DUPLICATE KEY UPDATE username=VALUES(username);
