SELECT 
  o.customer_id,
  c.name AS customer_name,
  o.order_id,
  SUM(oi.quantity * p.price) OVER (PARTITION BY o.customer_id ORDER BY o.order_id) AS running_total
FROM 
  orders o
  JOIN customers c ON o.customer_id = c.customer_id
  JOIN order_items oi ON o.order_id = oi.order_id
  JOIN products p ON oi.product_id = p.product_id
WHERE 
  o.order_id IN (
    SELECT 
      order_id
    FROM 
      order_items
    GROUP BY 
      order_id
    HAVING 
      SUM(quantity * (SELECT price FROM products WHERE product_id = product_id)) > 1000
  )
ORDER BY 
  o.customer_id, 
  o.order_id;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  name VARCHAR(255)
);

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  customer_id INT,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  price DECIMAL(10, 2)
);

CREATE TABLE order_items (
  order_id INT,
  product_id INT,
  quantity INT,
  FOREIGN KEY (order_id) REFERENCES orders(order_id),
  FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers (customer_id, name) 
VALUES 
  (1, 'John'),
  (2, 'Jane'),
  (3, 'Bob');

INSERT INTO orders (order_id, customer_id) 
VALUES 
  (1, 1),
  (2, 1),
  (3, 2),
  (4, 3);

INSERT INTO products (product_id, price) 
VALUES 
  (1, 10.99),
  (2, 5.99),
  (3, 7.99);

INSERT INTO order_items (order_id, product_id, quantity) 
VALUES 
  (1, 1, 2),
  (1, 2, 3),
  (2, 3, 1),
  (3, 1, 4),
  (4, 2, 2);