USE Retail_DataWarehouse;
GO

TRUNCATE TABLE raw.orders;
TRUNCATE TABLE raw.products;
TRUNCATE TABLE raw.customers;
GO

-- ============================================================
-- BULK LOAD from CSV files
-- Update @data_path to the folder containing the CSV files.
-- ============================================================
BEGIN TRY
    DECLARE @data_path NVARCHAR(500) = 'C:\Retail_Data_Pipeline\data\';

    EXEC('BULK INSERT raw.customers FROM ''' + @data_path + 'customers.csv'' WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''\n'', TABLOCK);');
    EXEC('BULK INSERT raw.products  FROM ''' + @data_path + 'products.csv''  WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''\n'', TABLOCK);');
    EXEC('BULK INSERT raw.orders    FROM ''' + @data_path + 'orders.csv''    WITH (FIRSTROW = 2, FIELDTERMINATOR = '','', ROWTERMINATOR = ''\n'', TABLOCK);');
    PRINT 'CSV files loaded successfully via BULK INSERT.';
END TRY
BEGIN CATCH
    PRINT 'BULK INSERT unavailable or path not configured. Falling back to inline seed data...';
END CATCH
GO

-- ============================================================
-- FALLBACK: Inline seed data (used when BULK INSERT is unavailable)
-- ============================================================

-- Customers fallback
IF (SELECT COUNT(*) FROM raw.customers) = 0
BEGIN
    INSERT INTO raw.customers (customer_id, customer_name, city, email) VALUES
    ('1',  'Alice Johnson',   'New York',       'alice.johnson@email.com'),
    ('2',  'Bob Smith',       'Los Angeles',    'bob.smith@email.com'),
    ('3',  'Carol White',     'Chicago',        'carol.white@email.com'),
    ('4',  'David Brown',     'Houston',        'david.brown@email.com'),
    ('5',  'Emma Davis',      'Phoenix',        'emma.davis@email.com'),
    ('6',  'Frank Wilson',    'Philadelphia',   'frank.wilson@email.com'),
    ('7',  'Grace Lee',       'San Antonio',    'grace.lee@email.com'),
    ('8',  'Henry Taylor',    'San Diego',      'henry.taylor@email.com'),
    ('9',  'Isla Martin',     'Dallas',         'isla.martin@email.com'),
    ('10', 'Jack Anderson',   'San Jose',       'jack.anderson@email.com'),
    ('11', 'Karen Thomas',    'Austin',         'karen.thomas@email.com'),
    ('12', 'Liam Jackson',    'Jacksonville',   'liam.jackson@email.com'),
    ('13', 'Mia Harris',      'Fort Worth',     'mia.harris@email.com'),
    ('14', 'Noah Clark',      'Columbus',       'noah.clark@email.com'),
    ('15', 'Olivia Lewis',    'Charlotte',      'olivia.lewis@email.com'),
    ('16', 'Paul Robinson',   'Indianapolis',   'paul.robinson@email.com'),
    ('17', 'Quinn Walker',    'San Francisco',  'quinn.walker@email.com'),
    ('18', 'Rachel Hall',     'Seattle',        'rachel.hall@email.com'),
    ('19', 'Samuel Allen',    'Denver',         'samuel.allen@email.com'),
    ('20', 'Tina Young',      'Nashville',      NULL);
    PRINT 'Customer seed data inserted (20 rows).';
END
GO

-- Products fallback
IF (SELECT COUNT(*) FROM raw.products) = 0
BEGIN
    INSERT INTO raw.products (product_id, product_name, category, price) VALUES
    ('101', 'Wireless Bluetooth Headphones', 'Electronics',  '79.99'),
    ('102', 'Stainless Steel Water Bottle',  'Kitchen',      '24.99'),
    ('103', 'Running Shoes',                 'Footwear',     '89.99'),
    ('104', 'Yoga Mat',                      'Sports',       '35.00'),
    ('105', 'LED Desk Lamp',                 'Electronics',  '45.00'),
    ('106', 'Coffee Maker',                  'Kitchen',      '59.99'),
    ('107', 'Hiking Backpack',               'Outdoor',      '74.99'),
    ('108', 'Resistance Bands Set',          'Sports',       '19.99'),
    ('109', 'Portable Charger',              'Electronics',  '34.99'),
    ('110', 'Non-stick Pan',                 'Kitchen',      '39.99'),
    ('111', 'Sunglasses',                    'Accessories',  '29.99'),
    ('112', 'Smart Watch',                   'Electronics',  '199.99'),
    ('113', 'Laptop Stand',                  'Electronics',  '49.99'),
    ('114', 'Sneakers',                      'Footwear',     '65.00'),
    ('115', 'Camping Tent',                  'Outdoor',      '129.99'),
    ('116', 'Protein Shaker',               'Sports',       '14.99'),
    ('117', 'Electric Kettle',               'Kitchen',      '34.99'),
    ('118', 'Winter Jacket',                 'Clothing',     '119.99'),
    ('119', 'Wireless Mouse',                'Electronics',  '25.99'),
    ('120', 'Cycling Helmet',                'Outdoor',      '54.99');
    PRINT 'Product seed data inserted (20 rows).';
END
GO

-- Orders fallback
IF (SELECT COUNT(*) FROM raw.orders) = 0
BEGIN
    INSERT INTO raw.orders (order_id, customer_id, product_id, quantity, order_date) VALUES
    ('1001', '1',  '101', '2', '2024-01-05'),
    ('1002', '2',  '112', '1', '2024-01-07'),
    ('1003', '3',  '103', '1', '2024-01-10'),
    ('1004', '4',  '106', '1', '2024-01-12'),
    ('1005', '5',  '104', '3', '2024-01-15'),
    ('1006', '6',  '119', '2', '2024-01-18'),
    ('1007', '7',  '115', '1', '2024-01-20'),
    ('1008', '8',  '118', '1', '2024-01-22'),
    ('1009', '9',  '102', '4', '2024-02-01'),
    ('1010', '10', '108', '2', '2024-02-03'),
    ('1011', '11', '113', '1', '2024-02-05'),
    ('1012', '12', '101', '1', '2024-02-08'),
    ('1013', '13', '109', '2', '2024-02-10'),
    ('1014', '14', '107', '1', '2024-02-14'),
    ('1015', '15', '116', '3', '2024-02-18'),
    ('1016', '16', '111', '2', '2024-02-20'),
    ('1017', '17', '112', '1', '2024-02-22'),
    ('1018', '18', '105', '2', '2024-03-01'),
    ('1019', '19', '117', '1', '2024-03-05'),
    ('1020', '20', '114', '2', '2024-03-08'),
    ('1021', '1',  '104', '1', '2024-03-10'),
    ('1022', '3',  '119', '3', '2024-03-12'),
    ('1023', '5',  '101', '2', '2024-03-15'),
    ('1024', '7',  '106', '1', '2024-03-18'),
    ('1025', '9',  '112', '1', '2024-03-20'),
    ('1026', '2',  '115', '1', '2024-04-02'),
    ('1027', '4',  '103', '2', '2024-04-05'),
    ('1028', '6',  '118', '1', '2024-04-08'),
    ('1029', '8',  '113', '1', '2024-04-10'),
    ('1030', '10', '102', '3', '2024-04-12'),
    ('1031', '11', '108', '4', '2024-04-15'),
    ('1032', '12', '117', '1', '2024-04-18'),
    ('1033', '13', '111', '2', '2024-04-20'),
    ('1034', '14', '120', '1', '2024-04-22'),
    ('1035', '15', '101', '3', '2024-05-01'),
    ('1036', '16', '104', '2', '2024-05-05'),
    ('1037', '17', '109', '1', '2024-05-08'),
    ('1038', '18', '112', '1', '2024-05-10'),
    ('1039', '19', '107', '2', '2024-05-12'),
    ('1040', '20', '116', '5', '2024-05-15'),
    ('1041', '1',  '113', '1', '2024-05-18'),
    ('1042', '3',  '106', '2', '2024-05-20'),
    ('1043', '5',  '115', '1', '2024-05-22'),
    ('1044', '7',  '119', '2', '2024-06-01'),
    ('1045', '9',  '118', '1', '2024-06-03'),
    ('1046', '11', '103', '1', '2024-06-05'),
    ('1047', '13', '101', '2', '2024-06-08'),
    ('1048', '15', '112', '1', '2024-06-10'),
    ('1049', '17', '104', '3', '2024-06-12'),
    ('1050', '19', '120', '2', '2024-06-15');
    PRINT 'Order seed data inserted (50 rows).';
END
GO

PRINT 'load_data.sql completed successfully.';
GO
