CREATE INDEX idx_carts_user_id ON carts(user_id);
CREATE INDEX idx_carts_cart_date ON carts(cart_date);
CREATE INDEX idx_cart_items_product_id ON cart_items(product_id);
CREATE INDEX idx_products_category ON products(category);