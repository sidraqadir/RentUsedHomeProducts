create database RentUsedHomeProductsDB
use RentUsedHomeProductsDB

-- USERS
CREATE TABLE Users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    city VARCHAR(100),
    phone_no VARCHAR(20),
    avg_owner_rating FLOAT DEFAULT 0,
    avg_renter_rating FLOAT DEFAULT 0
);
select * from Users
DELETE FROM Users
WHERE user_id BETWEEN 10 AND 1012;

-- CATEGORIES
CREATE TABLE Categories (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description VARCHAR(MAX)
);
select * from Categories



-- PRODUCTS
CREATE TABLE Products (
    product_id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(MAX),
    user_id INT,
    category_id INT,
    sub_category_id INT, -- Sub Category link
    condition INT,
    price_per_day DECIMAL(18,2),
    status VARCHAR(50) DEFAULT 'Available',
    location VARCHAR(255),
    avg_rating FLOAT DEFAULT 0,
    quantity INT DEFAULT 1,
    
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE SET NULL,
    FOREIGN KEY (sub_category_id) REFERENCES Category_Attributes(attribute_id)
);
select * from Products

-- CATEGORY ATTRIBUTES
CREATE TABLE Category_Attributes (
    attribute_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    type VARCHAR(50),
    category_id INT,

    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE CASCADE
);
select * from Category_Attributes


-- RENTALS
CREATE TABLE Rentals (
    rental_id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT,
    owner_id INT,
    renter_id INT,
    
    start_date DATE,
    end_date DATE,
    
    product_review VARCHAR(MAX),
    renter_review VARCHAR(MAX),
    
    product_rating FLOAT,
    owner_rating FLOAT,
    renter_rating FLOAT,
    
    initial_condition_rating FLOAT,
    initial_condition_review VARCHAR(MAX),
    return_condition_rating FLOAT,
    return_condition_review VARCHAR(MAX),
    
    status VARCHAR(50),

    FOREIGN KEY (product_id) REFERENCES Products(product_id),
    FOREIGN KEY (owner_id) REFERENCES Users(user_id),
    FOREIGN KEY (renter_id) REFERENCES Users(user_id)
);
select * from Rentals
SELECT *
FROM Rentals
WHERE renter_id BETWEEN 1 AND 9
   OR owner_id BETWEEN 1 AND 9;

   DELETE FROM Rentals
WHERE owner_id BETWEEN 10 AND 1012
   OR renter_id BETWEEN 10 AND 1012;

-- 1. Locations and other fields are now included in CREATE TABLE
-- ye bi add kre
ALTER TABLE Users ADD cnic NVARCHAR(MAX);


-- 2. Categories table mein sub-categories ke liye parent_id add karein
ALTER TABLE Categories ADD parent_id INT NULL;
ALTER TABLE Categories ADD CONSTRAINT FK_Categories_Parent FOREIGN KEY (parent_id) REFERENCES Categories(category_id);

-- 3. Rentals table mein total_amount add karein
ALTER TABLE Rentals ADD total_amount DECIMAL(18,2);

ALTER TABLE Category_Attributes ADD attributes_list VARCHAR(MAX);

-- 4. Product_Images table (agar pehle se nahi hai)
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Product_Images')
BEGIN
    CREATE TABLE Product_Images (
        image_id INT IDENTITY(1,1) PRIMARY KEY,
        product_id INT,
        image_url VARCHAR(MAX) NOT NULL,
        is_primary BIT DEFAULT 0,
        FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
    );
END
select * from Product_Images
--phela wala drop krka ye run karo ye new table ha
CREATE TABLE Product_Attribute_Values (
    id INT IDENTITY(1,1) PRIMARY KEY,
    product_id INT, -- Product se link karne ke liye
    category_attribute_id INT, -- Sub-category (Laptops) se link karne ke liye
    attribute_name VARCHAR(255) NOT NULL, -- Ismein 'Brand', 'RAM' wagera aayega
    value VARCHAR(MAX) NOT NULL, -- Ismein 'Apple', '16GB' wagera aayega
    
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (category_attribute_id) REFERENCES Category_Attributes(attribute_id)
);
-- Clean and Insert Categories
IF NOT EXISTS (SELECT * FROM Categories WHERE category_name = 'Electronics') INSERT INTO Categories (category_name) VALUES ('Electronics');
IF NOT EXISTS (SELECT * FROM Categories WHERE category_name = 'Furniture') INSERT INTO Categories (category_name) VALUES ('Furniture');
IF NOT EXISTS (SELECT * FROM Categories WHERE category_name = 'Tools') INSERT INTO Categories (category_name) VALUES ('Tools');
IF NOT EXISTS (SELECT * FROM Categories WHERE category_name = 'Kitchen') INSERT INTO Categories (category_name) VALUES ('Kitchen');
IF NOT EXISTS (SELECT * FROM Categories WHERE category_name = 'Others') INSERT INTO Categories (category_name) VALUES ('Others');



-- Foreign key checks temporarily off
ALTER TABLE Products NOCHECK CONSTRAINT FK_Products_SubCategory;

-- Sabse pehle dependent tables ka data delete karo

DELETE FROM Rentals;

DELETE FROM Products;

DELETE FROM Category_Attributes;

DELETE FROM Categories;

-- Constraint wapas enable karo
ALTER TABLE Products CHECK CONSTRAINT FK_Products_SubCategory;
-- Pehle purana data delete karo
DELETE FROM Category_Attributes;

-- ================================================
-- Categories
-- ================================================
INSERT INTO Categories (category_name, description) VALUES 
('Electronics', 'Electronic gadgets and devices'),
('Furniture', 'Home and office furniture'),
('Tools', 'Construction and repair tools'),
('Kitchen', 'Kitchenware and appliances'),
('Others', 'Miscellaneous items');

-- ================================================
-- ELECTRONICS
-- ================================================
INSERT INTO Category_Attributes (name, category_id, attributes_list) VALUES
('Laptops',      
 (SELECT category_id FROM Categories WHERE category_name = 'Electronics'),
 'Brand,Processor,RAM,Storage,Screen Size'),

('Smartphones',  
 (SELECT category_id FROM Categories WHERE category_name = 'Electronics'),
 'Brand,Model,RAM,Storage,Battery'),

('Cameras',      
 (SELECT category_id FROM Categories WHERE category_name = 'Electronics'),
 'Brand,Type,Megapixels,Storage Type,Lens'),

('Tablets',      
 (SELECT category_id FROM Categories WHERE category_name = 'Electronics'),
 'Brand,RAM,Storage,Screen Size,Connectivity'),

('Accessories',  
 (SELECT category_id FROM Categories WHERE category_name = 'Electronics'),
 'Type,Brand,Compatibility,Color,Condition');

-- ================================================
-- FURNITURE
-- ================================================
INSERT INTO Category_Attributes (name, category_id, attributes_list) VALUES
('Bed',          
 (SELECT category_id FROM Categories WHERE category_name = 'Furniture'),
 'Size,Material,Type,Color,Condition'),

('Sofa',         
 (SELECT category_id FROM Categories WHERE category_name = 'Furniture'),
 'Seating Capacity,Material,Type,Color,Condition'),

('Dining Table', 
 (SELECT category_id FROM Categories WHERE category_name = 'Furniture'),
 'Seating Capacity,Material,Shape,Color,Condition'),

('Wardrobe',     
 (SELECT category_id FROM Categories WHERE category_name = 'Furniture'),
 'Doors,Material,Size,Color,Condition'),

('Chair',        
 (SELECT category_id FROM Categories WHERE category_name = 'Furniture'),
 'Type,Material,Color,Adjustable,Condition');

-- ================================================
-- TOOLS
-- ================================================
INSERT INTO Category_Attributes (name, category_id, attributes_list) VALUES
('Power Drills & Drivers',    
 (SELECT category_id FROM Categories WHERE category_name = 'Tools'),
 'Drill Type,Voltage,Chuck Size,Maximum RPM,Motor Type'),

('Cutting & Sawing Tools',    
 (SELECT category_id FROM Categories WHERE category_name = 'Tools'),
 'Saw Type,Blade Diameter,Maximum Cut Depth,Bevel Capacity,Amperage'),

('Fastening Tools',           
 (SELECT category_id FROM Categories WHERE category_name = 'Tools'),
 'Tool Type,Fastener Size,Drive Size,Maximum Torque,Magazine Capacity'),

('Sanding & Grinding Tools',  
 (SELECT category_id FROM Categories WHERE category_name = 'Tools'),
 'Sander Type,Pad/Belt Size,Orbit Diameter,Speed,Dust Extraction Port'),

('Hand Tool Sets',            
 (SELECT category_id FROM Categories WHERE category_name = 'Tools'),
 'Set Type,Drive System,Material,Piece Count,Case Type');

-- ================================================
-- KITCHEN
-- ================================================
INSERT INTO Category_Attributes (name, category_id, attributes_list) VALUES
('Cookware & Bakeware',           
 (SELECT category_id FROM Categories WHERE category_name = 'Kitchen'),
 'Material,Heat Source Compatibility,Capacity/Size,Coating Type,Specialty Function'),

('Small Kitchen Appliances',      
 (SELECT category_id FROM Categories WHERE category_name = 'Kitchen'),
 'Appliance Type,Connectivity,Sustainability Rating,Form Factor,Finishes/Colors'),

('Tableware & Dinnerware',        
 (SELECT category_id FROM Categories WHERE category_name = 'Kitchen'),
 'Item Type,Style,Material,Color Palette,Durability'),

('Kitchen Organization & Storage',
 (SELECT category_id FROM Categories WHERE category_name = 'Kitchen'),
 'Storage Location,Container Type,Specialized Use,Material,Feature'),

('Preparation & Culinary Tools',  
 (SELECT category_id FROM Categories WHERE category_name = 'Kitchen'),
 'Tool Type,Material,Ergonomics,Functional Need,Aesthetic Style');

-- ================================================
-- OTHERS
-- ================================================
INSERT INTO Category_Attributes (name, category_id, attributes_list) VALUES
('Books',               
 (SELECT category_id FROM Categories WHERE category_name = 'Others'),
 'Subject,Language,Condition,Author Type,Edition'),

('Sports Equipment',    
 (SELECT category_id FROM Categories WHERE category_name = 'Others'),
 'Sport Type,Brand,Size,Material,Condition'),

('Musical Instruments', 
 (SELECT category_id FROM Categories WHERE category_name = 'Others'),
 'Instrument,Brand,Type,Material,Condition'),

('Garden Tools',        
 (SELECT category_id FROM Categories WHERE category_name = 'Others'),
 'Tool Type,Brand,Material,Size,Condition'),

('Baby Items',          
 (SELECT category_id FROM Categories WHERE category_name = 'Others'),
 'Item Type,Brand,Age Group,Color,Condition');

-- ==============================================================================
-- APPROACH B: RELATIONAL NORMALIZATION (Adjacency List Subcategories & Defaults)
-- ==============================================================================

-- 1. Populate 'type' in Category_Attributes
UPDATE Category_Attributes SET type = 'Select' WHERE type IS NULL;

-- 2. Populate Subcategories into Categories using parent_id
DECLARE @ElecId INT = (SELECT category_id FROM Categories WHERE category_name = 'Electronics' AND parent_id IS NULL);
DECLARE @FurnId INT = (SELECT category_id FROM Categories WHERE category_name = 'Furniture' AND parent_id IS NULL);
DECLARE @ToolId INT = (SELECT category_id FROM Categories WHERE category_name = 'Tools' AND parent_id IS NULL);
DECLARE @KitchId INT = (SELECT category_id FROM Categories WHERE category_name = 'Kitchen' AND parent_id IS NULL);
DECLARE @OtherId INT = (SELECT category_id FROM Categories WHERE category_name = 'Others' AND parent_id IS NULL);

-- Electronics Subcategories
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Laptops' AND parent_id = @ElecId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Laptops', 'Laptops and notebooks', @ElecId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Smartphones' AND parent_id = @ElecId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Smartphones', 'Mobile phones and smartphones', @ElecId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Cameras' AND parent_id = @ElecId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Cameras', 'Digital cameras and lenses', @ElecId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Tablets' AND parent_id = @ElecId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Tablets', 'Tablets and iPads', @ElecId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Accessories' AND parent_id = @ElecId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Accessories', 'Electronic accessories and peripherals', @ElecId);

-- Furniture Subcategories
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Bed' AND parent_id = @FurnId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Bed', 'Beds and mattresses', @FurnId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Sofa' AND parent_id = @FurnId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Sofa', 'Sofas and couches', @FurnId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Dining Table' AND parent_id = @FurnId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Dining Table', 'Dining tables and sets', @FurnId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Wardrobe' AND parent_id = @FurnId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Wardrobe', 'Wardrobes and cupboards', @FurnId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Chair' AND parent_id = @FurnId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Chair', 'Chairs and armchairs', @FurnId);

-- Tools Subcategories
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Power Drills & Drivers' AND parent_id = @ToolId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Power Drills & Drivers', 'Corded and cordless drills', @ToolId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Cutting & Sawing Tools' AND parent_id = @ToolId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Cutting & Sawing Tools', 'Saws and cutting tools', @ToolId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Fastening Tools' AND parent_id = @ToolId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Fastening Tools', 'Wrenches, drivers, and fasteners', @ToolId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Sanding & Grinding Tools' AND parent_id = @ToolId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Sanding & Grinding Tools', 'Sanders and grinders', @ToolId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Hand Tool Sets' AND parent_id = @ToolId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Hand Tool Sets', 'Toolboxes and manual toolkits', @ToolId);

-- Kitchen Subcategories
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Cookware & Bakeware' AND parent_id = @KitchId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Cookware & Bakeware', 'Pots, pans, and baking dishes', @KitchId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Small Kitchen Appliances' AND parent_id = @KitchId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Small Kitchen Appliances', 'Blenders, toasters, and mixers', @KitchId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Tableware & Dinnerware' AND parent_id = @KitchId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Tableware & Dinnerware', 'Plates, bowls, and cutlery', @KitchId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Kitchen Organization & Storage' AND parent_id = @KitchId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Kitchen Organization & Storage', 'Racks, containers, and organizers', @KitchId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Preparation & Culinary Tools' AND parent_id = @KitchId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Preparation & Culinary Tools', 'Knives, peelers, and cutting boards', @KitchId);

-- Others Subcategories
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Books' AND parent_id = @OtherId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Books', 'Books and educational materials', @OtherId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Sports Equipment' AND parent_id = @OtherId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Sports Equipment', 'Fitness and outdoor gear', @OtherId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Musical Instruments' AND parent_id = @OtherId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Musical Instruments', 'Guitars, keyboards, and audio instruments', @OtherId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Garden Tools' AND parent_id = @OtherId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Garden Tools', 'Lawn and gardening implements', @OtherId);
IF NOT EXISTS (SELECT 1 FROM Categories WHERE category_name = 'Baby Items' AND parent_id = @OtherId)
    INSERT INTO Categories (category_name, description, parent_id) VALUES ('Baby Items', 'Cribs, strollers, and infant care', @OtherId);

-- 3. Default column population
UPDATE Users SET profile_picture = '/uploads/profiles/default.png' WHERE profile_picture IS NULL;
UPDATE Users SET avg_owner_rating = 0.0 WHERE avg_owner_rating IS NULL;
UPDATE Users SET avg_renter_rating = 0.0 WHERE avg_renter_rating IS NULL;
UPDATE Products SET avg_rating = 0.0 WHERE avg_rating IS NULL;
UPDATE Rentals SET initial_condition_rating = 5.0, initial_condition_review = 'Initial condition verified at handover' WHERE initial_condition_rating IS NULL;

-- ==============================================================================
-- 4. WISHLIST & NOTIFICATION TABLES (Availability Alerts)
-- ==============================================================================
IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Wishlists')
BEGIN
    CREATE TABLE Wishlists (
        wishlist_id INT IDENTITY(1,1) PRIMARY KEY,
        user_id INT NOT NULL,
        product_id INT NOT NULL,
        notify_on_available BIT DEFAULT 1,
        created_at DATETIME DEFAULT GETDATE(),

        FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE NO ACTION,
        CONSTRAINT UQ_User_Product_Wishlist UNIQUE (user_id, product_id)
    );
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'Notifications')
BEGIN
    CREATE TABLE Notifications (
        notification_id INT IDENTITY(1,1) PRIMARY KEY,
        user_id INT NOT NULL,
        title VARCHAR(150) NOT NULL,
        message VARCHAR(MAX) NOT NULL,
        product_id INT NULL,
        is_read BIT DEFAULT 0,
        created_at DATETIME DEFAULT GETDATE(),

        FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE NO ACTION
    );
END


--Task1
-- Add security deposit to Products table
IF COL_LENGTH('Products', 'security_deposit') IS NULL
BEGIN
    ALTER TABLE Products
    ADD security_deposit DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_Products_security_deposit DEFAULT 0;
END;

-- Add deposit details to Rentals table
IF COL_LENGTH('Rentals', 'security_deposit') IS NULL
BEGIN
    ALTER TABLE Rentals
    ADD security_deposit DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_Rentals_security_deposit DEFAULT 0;
END;

IF COL_LENGTH('Rentals', 'deposit_deducted') IS NULL
BEGIN
    ALTER TABLE Rentals
    ADD deposit_deducted DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_Rentals_deposit_deducted DEFAULT 0;
END;

IF COL_LENGTH('Rentals', 'deposit_refunded') IS NULL
BEGIN
    ALTER TABLE Rentals
    ADD deposit_refunded DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_Rentals_deposit_refunded DEFAULT 0;
END;


SELECT
    r.rental_id,
    r.security_deposit,
    r.deposit_deducted,
    r.deposit_refunded,
    p.price_per_day,
    p.security_deposit AS ProductDeposit
FROM Rentals r
INNER JOIN Products p
    ON r.product_id = p.product_id
ORDER BY r.rental_id DESC;

SELECT
    r.rental_id,
    r.security_deposit AS RentalDeposit,
    p.security_deposit AS ProductDeposit,
    r.deposit_deducted,
    r.deposit_refunded
FROM Rentals r
JOIN Products p ON r.product_id = p.product_id
ORDER BY r.rental_id DESC;


---------------------------------------Task2
ALTER TABLE Rentals
ADD
    late_fee_per_day DECIMAL(18,2) NOT NULL DEFAULT 0,
    late_fee_amount DECIMAL(18,2) NOT NULL DEFAULT 0;

    SELECT *
FROM Rentals
WHERE rental_id = 67;

-- TASK 3: Add weekly and monthly discount columns
ALTER TABLE Products
ADD
    weekly_discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0,
    monthly_discount_percent DECIMAL(5,2) NOT NULL DEFAULT 0;

