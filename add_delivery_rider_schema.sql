-- Run once against the EasyRent database before using delivery riders.
IF COL_LENGTH('Users', 'delivery_available') IS NULL
    ALTER TABLE Users ADD delivery_available BIT NOT NULL CONSTRAINT DF_Users_DeliveryAvailable DEFAULT 0;
IF COL_LENGTH('Users', 'delivery_latitude') IS NULL
    ALTER TABLE Users ADD delivery_latitude DECIMAL(10,7) NULL;
IF COL_LENGTH('Users', 'delivery_longitude') IS NULL
    ALTER TABLE Users ADD delivery_longitude DECIMAL(10,7) NULL;
IF COL_LENGTH('Users', 'delivery_fee') IS NULL
    ALTER TABLE Users ADD delivery_fee DECIMAL(18,2) NOT NULL CONSTRAINT DF_Users_DeliveryFee DEFAULT 0;
IF COL_LENGTH('Users', 'delivery_vehicle_type') IS NULL
    ALTER TABLE Users ADD delivery_vehicle_type VARCHAR(30) NULL;
IF COL_LENGTH('Users', 'delivery_vehicle_details') IS NULL
    ALTER TABLE Users ADD delivery_vehicle_details VARCHAR(150) NULL;
IF COL_LENGTH('Users', 'delivery_vehicle_plate') IS NULL
    ALTER TABLE Users ADD delivery_vehicle_plate VARCHAR(30) NULL;

IF COL_LENGTH('Rentals', 'delivery_type') IS NULL
    ALTER TABLE Rentals ADD delivery_type VARCHAR(30) NOT NULL CONSTRAINT DF_Rentals_DeliveryType DEFAULT 'SelfPickup';
IF COL_LENGTH('Rentals', 'delivery_rider_id') IS NULL
    ALTER TABLE Rentals ADD delivery_rider_id INT NULL;
IF COL_LENGTH('Rentals', 'delivery_status') IS NULL
    ALTER TABLE Rentals ADD delivery_status VARCHAR(40) NOT NULL CONSTRAINT DF_Rentals_DeliveryStatus DEFAULT 'NotRequired';
IF COL_LENGTH('Rentals', 'delivery_fee') IS NULL
    ALTER TABLE Rentals ADD delivery_fee DECIMAL(18,2) NOT NULL CONSTRAINT DF_Rentals_DeliveryFee DEFAULT 0;
IF COL_LENGTH('Rentals', 'pickup_location') IS NULL
    ALTER TABLE Rentals ADD pickup_location NVARCHAR(500) NULL;
IF COL_LENGTH('Rentals', 'dropoff_location') IS NULL
    ALTER TABLE Rentals ADD dropoff_location NVARCHAR(500) NULL;
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name = 'FK_Rentals_DeliveryRider')
    ALTER TABLE Rentals ADD CONSTRAINT FK_Rentals_DeliveryRider FOREIGN KEY (delivery_rider_id) REFERENCES Users(user_id);
