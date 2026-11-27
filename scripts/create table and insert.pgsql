/*CREATE TABLE IF NOT EXISTS products (
    -- Primary Identifier
    product_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Core Details
    sku VARCHAR(64) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    description TEXT,
    brand VARCHAR(100),
    category_id INT, -- Can be linked via FOREIGN KEY to a categories table
    
    -- Pricing & Inventory (Use NUMERIC/DECIMAL for exact currency math)
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    compare_at_price NUMERIC(10, 2) CHECK (compare_at_price >= 0),
    cost_price NUMERIC(10, 2) CHECK (cost_price >= 0),
    currency CHAR(3) NOT NULL DEFAULT 'INR',
    stock_quantity INT NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    
    -- Media & Flexible Attributes
    image_url TEXT,
    gallery_urls TEXT[], -- Array of additional image URLs
    attributes JSONB DEFAULT '{}'::jsonb, -- Stores dynamic specs (e.g., {"color": "Black", "size": "L"})
    
    -- Status & Visibility
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    
    -- Audit Timestamps
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS credit_providers (
    -- Primary Identifier
    provider_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Core Provider Details
    name VARCHAR(150) NOT NULL, -- e.g., 'HDFC Bank', 'Bajaj Finserv', 'ICICI Bank'
    code VARCHAR(50) UNIQUE NOT NULL, -- Gateway/internal identifier, e.g., 'HDFC_CC_EMI', 'BAJAJ_FINSERV'
    provider_type VARCHAR(30) NOT NULL CHECK (
        provider_type IN ('BANK_CREDIT_CARD', 'BANK_DEBIT_CARD', 'NBFC', 'BNPL', 'CARDLESS_EMI')
    ),
    logo_url TEXT,
    
    -- Transaction & Tenure Rules
    min_order_amount NUMERIC(10, 2) NOT NULL DEFAULT 3000.00 CHECK (min_order_amount >= 0),
    max_order_amount NUMERIC(10, 2) CHECK (max_order_amount IS NULL OR max_order_amount >= min_order_amount),
    supported_tenures INT[] NOT NULL DEFAULT '{3, 6, 9, 12}', -- Allowed EMI months
    
    -- Interest & Fee Defaults
    default_interest_rate NUMERIC(5, 2) NOT NULL DEFAULT 15.00 CHECK (default_interest_rate >= 0), -- Annual % (APR)
    no_cost_emi_supported BOOLEAN NOT NULL DEFAULT FALSE,
    processing_fee NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (processing_fee >= 0),
    processing_fee_type VARCHAR(15) NOT NULL DEFAULT 'FLAT' CHECK (
        processing_fee_type IN ('FLAT', 'PERCENTAGE')
    ),
    
    -- Gateway Integration & Status
    gateway_config JSONB DEFAULT '{}'::jsonb, -- Stores gateway-specific codes/BIN prefixes
    display_order INT NOT NULL DEFAULT 0, -- Controls checkout sorting
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    
    -- Audit Timestamps
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);


INSERT INTO products (
    sku, name, slug, description, brand, category_id,
    price, compare_at_price, cost_price, currency, stock_quantity,
    image_url, gallery_urls, attributes, is_active, is_featured
) VALUES
(
    'ELEC-SNY-1000XM5',
    'Sony WH-1000XM5 Wireless Noise Cancelling Headphones',
    'sony-wh-1000xm5-wireless-headphones',
    'Industry-leading noise cancellation with 30-hour battery life and multipoint connectivity.',
    'Sony', 101,
    26990.00, 34990.00, 21500.00, 'INR', 45,
    'https://example.com',
    ARRAY['https://example.com', 'https://example.com'],
    '{"color": "Black", "battery_hours": 30, "connectivity": "Bluetooth 5.2", "weight_g": 250}'::jsonb,
    TRUE, TRUE
),
(
    'ELEC-APL-IP15-128',
    'Apple iPhone 15 (128 GB) - Blue',
    'apple-iphone-15-128gb-blue',
    '6.1-inch Super Retina XDR display, Dynamic Island, and 48MP Main camera with A16 Bionic chip.',
    'Apple', 102,
    69900.00, 79900.00, 62000.00, 'INR', 20,
    'https://example.com',
    ARRAY['https://example.com'],
    '{"color": "Blue", "storage": "128GB", "ram": "6GB", "display_inches": 6.1, "5g": true}'::jsonb,
    TRUE, TRUE
),
(
    'ELEC-SAM-S24U-256',
    'Samsung Galaxy S24 Ultra 5G (256 GB) - Titanium Gray',
    'samsung-galaxy-s24-ultra-256gb-titanium-gray',
    'Titanium exterior with built-in S Pen, 200MP camera system, and Snapdragon 8 Gen 3 processor.',
    'Samsung', 102,
    119999.00, 129999.00, 104000.00, 'INR', 15,
    'https://example.com',
    ARRAY['https://example.com'],
    '{"color": "Titanium Gray", "storage": "256GB", "ram": "12GB", "display_inches": 6.8}'::jsonb,
    TRUE, TRUE
),
(
    'LAP-LEN-TP-E14',
    'Lenovo ThinkPad E14 Gen 5 Business Laptop',
    'lenovo-thinkpad-e14-gen5-laptop',
    '14-inch FHD+ anti-glare laptop powered by Intel Core i5 13th Gen, 16GB RAM, and 512GB NVMe SSD.',
    'Lenovo', 103,
    64500.00, 78000.00, 56000.00, 'INR', 18,
    'https://example.com',
    ARRAY['https://example.com'],
    '{"processor": "Intel Core i5-1335U", "ram": "16GB DDR4", "ssd": "512GB", "os": "Windows 11 Pro"}'::jsonb,
    TRUE, FALSE
),
(
    'APPL-DYS-V12S',
    'Dyson V12 Detect Slim Cordless Vacuum Cleaner',
    'dyson-v12-detect-slim-vacuum',
    'Lightweight cordless vacuum with laser dust detection and up to 60 minutes of fade-free suction.',
    'Dyson', 201,
    48900.00, 55900.00, 41000.00, 'INR', 12,
    'https://example.com',
    ARRAY['https://example.com'],
    '{"runtime_mins": 60, "weight_kg": 2.2, "bin_volume_l": 0.35, "hepa_filter": true}'::jsonb,
    TRUE, FALSE
),
(
    'APPL-LG-28L-MW',
    'LG 28L Convection Microwave Oven with Charcoal Lighting',
    'lg-28l-convection-microwave-oven',
    'All-in-one convection microwave for baking, grilling, reheating, and defrosting with 271 Auto Cook menus.',
    'LG', 202,
    15490.00, 19999.00, 12800.00, 'INR', 30,
    'https://example.com',
    ARRAY[]::TEXT[],
    '{"capacity_liters": 28, "type": "Convection", "color": "Black", "warranty_years": 1}'::jsonb,
    TRUE, FALSE
),
(
    'WEAR-GRM-FR265',
    'Garmin Forerunner 265 GPS Running Smartwatch',
    'garmin-forerunner-265-smartwatch',
    'AMOLED touchscreen running watch with training readiness metrics, multi-band GPS, and 13-day battery.',
    'Garmin', 104,
    44990.00, 50490.00, 38000.00, 'INR', 22,
    'https://example.com',
    ARRAY['https://example.com'],
    '{"case_size_mm": 46, "display": "AMOLED", "water_rating": "5 ATM", "gps": "Multi-band"}'::jsonb,
    TRUE, TRUE
),
(
    'HOME-KCH-KETTLE',
    'Philips HD9306/06 1.5-Litre Stainless Steel Electric Kettle',
    'philips-1-5l-electric-kettle',
    '1800W rapid-boil cordless electric kettle with concealed heating element and steam sensor auto shut-off.',
    'Philips', 203,
    1399.00, 1795.00, 980.00, 'INR', 110,
    'https://example.com',
    ARRAY[]::TEXT[],
    '{"capacity_liters": 1.5, "wattage": 1800, "material": "Stainless Steel"}'::jsonb,
    TRUE, FALSE
),
(
    'ACC-LOG-MXM3S',
    'Logitech MX Master 3S Wireless Performance Mouse',
    'logitech-mx-master-3s-wireless-mouse',
    'Ergonomic wireless mouse with 8K DPI track-on-glass sensor, quiet clicks, and MagSpeed scrolling.',
    'Logitech', 105,
    8995.00, 10995.00, 7100.00, 'INR', 60,
    'https://example.com',
    ARRAY['https://example.com'],
    '{"color": "Graphite", "dpi": 8000, "charging": "USB-C", "multi_device": 3}'::jsonb,
    TRUE, FALSE
),
(
    'TV-SNY-55X74L',
    'Sony Bravia 55-inch 4K Ultra HD Smart LED Google TV',
    'sony-bravia-55-inch-4k-google-tv',
    '4K Processor X1, Dolby Audio, Live Color technology, and built-in Google TV with voice search.',
    'Sony', 106,
    54990.00, 99900.00, 47500.00, 'INR', 10,
    'https://example.com',
    ARRAY['https://example.com'],
    '{"screen_inches": 55, "resolution": "3840x2160", "refresh_rate_hz": 60, "os": "Google TV"}'::jsonb,
    TRUE, TRUE
);

INSERT INTO credit_providers (
    name, code, provider_type, logo_url,
    min_order_amount, max_order_amount, supported_tenures,
    default_interest_rate, no_cost_emi_supported, processing_fee, processing_fee_type,
    gateway_config, display_order, is_active
) VALUES
(
    'HDFC Bank Credit Card EMI',
    'HDFC_CC_EMI',
    'BANK_CREDIT_CARD',
    'https://example.com',
    3000.00, 500000.00, ARRAY[3, 6, 9, 12, 18, 24],
    15.00, TRUE, 199.00, 'FLAT',
    '{"razorpay_bank_code": "HDFC", "payu_ibibo_code": "HDFCEMI", "bin_prefixes": ["438628", "524178"]}'::jsonb,
    1, TRUE
),
(
    'ICICI Bank Credit Card EMI',
    'ICICI_CC_EMI',
    'BANK_CREDIT_CARD',
    'https://example.com',
    3000.00, 500000.00, ARRAY[3, 6, 9, 12, 18, 24],
    15.99, TRUE, 199.00, 'FLAT',
    '{"razorpay_bank_code": "ICIC", "payu_ibibo_code": "ICICIEMI", "bin_prefixes": ["437551", "541919"]}'::jsonb,
    2, TRUE
),
(
    'SBI Card EMI',
    'SBI_CC_EMI',
    'BANK_CREDIT_CARD',
    'https://example.com',
    2500.00, 400000.00, ARRAY[3, 6, 9, 12, 18],
    15.00, TRUE, 99.00, 'FLAT',
    '{"razorpay_bank_code": "SBIN", "payu_ibibo_code": "SBIEMI", "bin_prefixes": ["459150", "512652"]}'::jsonb,
    3, TRUE
),
(
    'Bajaj Finserv EMI Network Card',
    'BAJAJ_FINSERV_EMI',
    'NBFC',
    'https://example.com',
    4500.00, 200000.00, ARRAY[3, 6, 9, 12],
    0.00, TRUE, 1.50, 'PERCENTAGE',
    '{"razorpay_provider": "bajaj", "requires_otp_verification": true}'::jsonb,
    4, TRUE
),
(
    'Axio Cardless EMI',
    'AXIO_CARDLESS',
    'CARDLESS_EMI',
    'https://example.com',
    3000.00, 100000.00, ARRAY[3, 6, 9],
    18.00, FALSE, 0.00, 'FLAT',
    '{"razorpay_provider": "walnut369", "kyc_flow": "PAN_AADHAAR_OTP"}'::jsonb,
    5, TRUE
);


SELECT 
    p.name AS product_name,
    p.price,
    cp.name AS eligible_provider,
    cp.supported_tenures,
    cp.no_cost_emi_supported
FROM products p
JOIN credit_providers cp 
    ON p.price >= cp.min_order_amount 
    AND (cp.max_order_amount IS NULL OR p.price <= cp.max_order_amount)
WHERE cp.is_active = TRUE
ORDER BY p.price DESC, cp.display_order ASC;*/

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL
);

-- Password for both test users below is: password123
INSERT INTO users (email, password, role) VALUES 
('customer@example.com', '$2a$10$8.UnVuG9HHgffUDAlk8qfOuVGkqRzgVymGe07xd00DMxs.AQubh4a', 'ROLE_USER'),
('admin@example.com', '$2a$10$8.UnVuG9HHgffUDAlk8qfOuVGkqRzgVymGe07xd00DMxs.AQubh4a', 'ROLE_ADMIN');


