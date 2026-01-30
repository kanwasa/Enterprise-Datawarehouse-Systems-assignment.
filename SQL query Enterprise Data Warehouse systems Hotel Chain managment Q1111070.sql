CREATE DATABASE hotel_chain_db;

USE hotel_chain_db;


CREATE TABLE chain (
  chain_id   INT AUTO_INCREMENT PRIMARY KEY,
  chain_name VARCHAR(120) NOT NULL UNIQUE,
  hq_country VARCHAR(80) NULL
);


CREATE TABLE branch_hotel (
  branch_id     INT AUTO_INCREMENT PRIMARY KEY,
  chain_id      INT NOT NULL,
  branch_name   VARCHAR(120) NOT NULL,
  city          VARCHAR(80)  NOT NULL,
  country       VARCHAR(80)  NOT NULL,
  address_line1 VARCHAR(160) NOT NULL,
  phone         VARCHAR(30)  NULL,
  UNIQUE KEY uq_branch (chain_id, branch_name),
  CONSTRAINT fk_branch_chain
    FOREIGN KEY (chain_id) REFERENCES chain(chain_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);


CREATE TABLE customer (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name  VARCHAR(60)  NOT NULL,
  last_name   VARCHAR(60)  NOT NULL,
  email       VARCHAR(120) NOT NULL UNIQUE,
  phone       VARCHAR(30)  NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE room_type (
  room_type_id      INT AUTO_INCREMENT PRIMARY KEY,
  type_name         VARCHAR(60) NOT NULL UNIQUE,
  max_occupancy     TINYINT NOT NULL,
  base_nightly_rate DECIMAL(10,2) NOT NULL
);


CREATE table room (
  room_id      INT AUTO_INCREMENT PRIMARY KEY,
  branch_id    INT NOT NULL,
  room_type_id INT NOT NULL,
  room_number  VARCHAR(10) NOT NULL,
  status       ENUM('AVAILABLE','MAINTENANCE','OUT_OF_SERVICE')
              NOT NULL DEFAULT 'AVAILABLE',
  UNIQUE KEY uq_room (branch_id, room_number),
  CONSTRAINT fk_room_branch
    FOREIGN KEY (branch_id) REFERENCES branch_hotel(branch_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_room_roomtype
    FOREIGN KEY (room_type_id) REFERENCES room_type(room_type_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);


CREATE TABLE room_booking (
  room_booking_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id     INT NOT NULL,
  branch_id       INT NOT NULL,
  check_in        DATE NOT NULL,
  check_out       DATE NOT NULL,
  booking_status  ENUM('PENDING','CONFIRMED','CANCELLED','COMPLETED')
                 NOT NULL DEFAULT 'PENDING',
  created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_room_dates CHECK (check_out > check_in),
  CONSTRAINT fk_rb_customer
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_rb_branch
    FOREIGN KEY (branch_id) REFERENCES branch_hotel(branch_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

#M:N
CREATE TABLE room_booking_room (
  room_booking_id INT NOT NULL,
  room_id         INT NOT NULL,
  rate_per_night  DECIMAL(10,2) NOT NULL,
  num_guests      TINYINT NOT NULL DEFAULT 1,
  PRIMARY KEY (room_booking_id, room_id),
  CONSTRAINT fk_rbr_booking
    FOREIGN KEY (room_booking_id) REFERENCES room_booking(room_booking_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_rbr_room
    FOREIGN KEY (room_id) REFERENCES room(room_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);


CREATE TABLE banquet_hall (
  hall_id          INT AUTO_INCREMENT PRIMARY KEY,
  branch_id        INT NOT NULL,
  hall_name        VARCHAR(120) NOT NULL,
  capacity         INT NOT NULL,
  base_hourly_rate DECIMAL(10,2) NOT NULL,
  status           ENUM('AVAILABLE','MAINTENANCE','OUT_OF_SERVICE')
                  NOT NULL DEFAULT 'AVAILABLE',
  UNIQUE KEY uq_hall (branch_id, hall_name),
  CONSTRAINT fk_hall_branch
    FOREIGN KEY (branch_id) REFERENCES branch_hotel(branch_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

#M:N
CREATE TABLE event_booking (
  event_booking_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id      INT NOT NULL,
  branch_id        INT NOT NULL,
  hall_id          INT NOT NULL,
  event_title      VARCHAR(160) NOT NULL,
  start_dt         DATETIME NOT NULL,
  end_dt           DATETIME NOT NULL,
  guest_count      INT NOT NULL,
  booking_status   ENUM('PENDING','CONFIRMED','CANCELLED','COMPLETED')
                  NOT NULL DEFAULT 'PENDING',
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_event_dates CHECK (end_dt > start_dt),
  CONSTRAINT fk_eb_customer
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_eb_branch
    FOREIGN KEY (branch_id) REFERENCES branch_hotel(branch_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_eb_hall
    FOREIGN KEY (hall_id) REFERENCES banquet_hall(hall_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);


CREATE TABLE service (
  service_id    INT AUTO_INCREMENT PRIMARY KEY,
  service_name  VARCHAR(120) NOT NULL UNIQUE,
  pricing_model ENUM('FLAT','PER_HOUR','PER_GUEST') NOT NULL,
  base_price    DECIMAL(10,2) NOT NULL,
  active_flag   TINYINT(1) NOT NULL DEFAULT 1
);
#M:N
CREATE TABLE event_booking_service (
  event_booking_id INT NOT NULL,
  service_id       INT NOT NULL,
  quantity         DECIMAL(10,2) NOT NULL DEFAULT 1,
  unit_price       DECIMAL(10,2) NOT NULL,
  PRIMARY KEY (event_booking_id, service_id),
  CONSTRAINT fk_ebs_event
    FOREIGN KEY (event_booking_id) REFERENCES event_booking(event_booking_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_ebs_service
    FOREIGN KEY (service_id) REFERENCES service(service_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
);

CREATE TABLE payment (
  payment_id       INT AUTO_INCREMENT PRIMARY KEY,
  customer_id      INT NOT NULL,
  amount           DECIMAL(12,2) NOT NULL,
  method           ENUM('CARD','CASH','BANK_TRANSFER','ONLINE') NOT NULL,
  status           ENUM('PENDING','PAID','REFUNDED','FAILED') NOT NULL DEFAULT 'PAID',
  payment_dt       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

  room_booking_id  INT NULL,
  event_booking_id INT NULL,

  CONSTRAINT fk_pay_customer
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),

  CONSTRAINT fk_pay_room_booking
    FOREIGN KEY (room_booking_id) REFERENCES room_booking(room_booking_id),

  CONSTRAINT fk_pay_event_booking
    FOREIGN KEY (event_booking_id) REFERENCES event_booking(event_booking_id)
);

CREATE TABLE staff (
  staff_id    INT AUTO_INCREMENT PRIMARY KEY,
  branch_id   INT NOT NULL,
  first_name  VARCHAR(60) NOT NULL,
  last_name   VARCHAR(60) NOT NULL,
  role        VARCHAR(80) NOT NULL,
  email       VARCHAR(120) UNIQUE,
  phone       VARCHAR(30),
  active_flag TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_staff_branch
    FOREIGN KEY (branch_id) REFERENCES branch_hotel(branch_id)
);

CREATE TABLE feature (
  feature_id   INT AUTO_INCREMENT PRIMARY KEY,
  feature_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE staff_assignment (
  event_booking_id INT NOT NULL,
  staff_id         INT NOT NULL,
  assigned_role    VARCHAR(80) NOT NULL,
  hours_assigned   DECIMAL(6,2) NOT NULL DEFAULT 0,
  PRIMARY KEY (event_booking_id, staff_id),
  CONSTRAINT fk_sa_event
    FOREIGN KEY (event_booking_id) REFERENCES event_booking(event_booking_id)
    ON DELETE CASCADE,
  CONSTRAINT fk_sa_staff
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
    ON DELETE RESTRICT
);


CREATE TABLE hall_feature (
  hall_id    INT NOT NULL,
  feature_id INT NOT NULL,
  PRIMARY KEY (hall_id, feature_id),
  CONSTRAINT fk_hf_hall
    FOREIGN KEY (hall_id) REFERENCES banquet_hall(hall_id)
    ON DELETE CASCADE,
  CONSTRAINT fk_hf_feature
    FOREIGN KEY (feature_id) REFERENCES feature(feature_id)
    ON DELETE RESTRICT
);


-- values --
INSERT INTO chain (chain_name, hq_country) VALUES
('Aurora Hotels','UK'),
('Aurora Hotels Intl','USA'),
('Aurora Luxury','France'),
('Aurora Budget','Germany'),
('Aurora Resorts','Spain'),
('Aurora City','Italy'),
('Aurora Stay','Netherlands'),
('Aurora Grand','UAE'),
('Aurora Comfort','Canada'),
('Aurora Select','Australia');

INSERT INTO branch_hotel (chain_id, branch_name, city, country, address_line1, phone) VALUES
(1,'Aurora London','London','UK','10 Baker Street','0201111111'),
(1,'Aurora Manchester','Manchester','UK','22 King Road','0161222222'),
(2,'Aurora NYC','New York','USA','5th Avenue','2123333333'),
(2,'Aurora LA','Los Angeles','USA','Sunset Blvd','3104444444'),
(3,'Aurora Paris','Paris','France','Rue Rivoli','0145555555'),
(4,'Aurora Berlin','Berlin','Germany','Alexanderplatz','0306666666'),
(5,'Aurora Madrid','Madrid','Spain','Gran Via','915777777'),
(6,'Aurora Rome','Rome','Italy','Via Veneto','064888888'),
(7,'Aurora Amsterdam','Amsterdam','Netherlands','Damrak','020999999'),
(8,'Aurora Dubai','Dubai','UAE','Sheikh Zayed Rd','971555000');

INSERT INTO customer (first_name, last_name, email, phone) VALUES
('John','Smith','john.smith@email.com','0700000001'),
('Emma','Brown','emma.brown@email.com','0700000002'),
('Liam','Wilson','liam.w@email.com','0700000003'),
('Olivia','Taylor','olivia.t@email.com','0700000004'),
('Noah','Anderson','noah.a@email.com','0700000005'),
('Ava','Thomas','ava.t@email.com','0700000006'),
('James','Moore','james.m@email.com','0700000007'),
('Sophia','Martin','sophia.m@email.com','0700000008'),
('William','Lee','william.l@email.com','0700000009'),
('Isabella','Clark','isabella.c@email.com','0700000010');

INSERT INTO room_type (type_name, max_occupancy, base_nightly_rate) VALUES
('Standard',2,100),
('Deluxe',2,150),
('Superior',3,180),
('Family',4,220),
('Suite',4,300),
('Junior Suite',3,250),
('Executive',2,200),
('Twin',2,120),
('Studio',2,170),
('Penthouse',6,500);

INSERT INTO room (branch_id, room_type_id, room_number) VALUES
(1,1,'101'), (1,2,'102'),
(2,1,'201'), (2,3,'202'),
(3,4,'301'), (3,5,'302'),
(4,6,'401'), (5,7,'501'),
(6,8,'601'), (7,9,'701');

INSERT INTO room_booking (customer_id, branch_id, check_in, check_out, booking_status) VALUES
(1,1,'2026-02-01','2026-02-05','CONFIRMED'),
(2,1,'2026-02-03','2026-02-06','CONFIRMED'),
(3,2,'2026-02-10','2026-02-12','COMPLETED'),
(4,3,'2026-03-01','2026-03-04','CONFIRMED'),
(5,4,'2026-03-10','2026-03-15','PENDING'),
(6,5,'2026-04-01','2026-04-05','CONFIRMED'),
(7,6,'2026-04-10','2026-04-12','CANCELLED'),
(8,7,'2026-05-01','2026-05-03','CONFIRMED'),
(9,8,'2026-05-10','2026-05-14','CONFIRMED'),
(10,9,'2026-06-01','2026-06-05','CONFIRMED');

INSERT INTO room_booking_room (room_booking_id, room_id, rate_per_night, num_guests) VALUES
(1,1,100,2),
(2,2,150,2),
(3,3,100,1),
(4,4,180,2),
(5,5,220,4),
(6,6,300,2),
(7,7,250,2),
(8,8,200,2),
(9,9,120,2),
(10,10,170,2);

INSERT INTO banquet_hall (branch_id, hall_name, capacity, base_hourly_rate) VALUES
(1,'Grand Hall',300,500),
(1,'Royal Hall',200,400),
(2,'City Hall',150,350),
(3,'Empire Hall',400,600),
(4,'Sunset Hall',250,450),
(5,'Elite Hall',180,380),
(6,'Classic Hall',220,420),
(7,'Canal Hall',160,360),
(8,'Desert Hall',500,700),
(9,'Garden Hall',140,340);

INSERT INTO event_booking (customer_id, branch_id, hall_id, event_title, start_dt, end_dt, guest_count, booking_status) VALUES
(1,1,1,'Wedding','2026-03-01 10:00','2026-03-01 22:00',250,'CONFIRMED'),
(2,1,2,'Conference','2026-03-05 09:00','2026-03-05 18:00',150,'CONFIRMED'),
(3,2,3,'Corporate Meet','2026-03-10 10:00','2026-03-10 17:00',120,'COMPLETED'),
(4,3,4,'Gala Dinner','2026-04-01 18:00','2026-04-01 23:00',300,'CONFIRMED'),
(5,4,5,'Birthday Party','2026-04-10 17:00','2026-04-10 22:00',180,'PENDING'),
(6,5,6,'Product Launch','2026-05-01 10:00','2026-05-01 20:00',160,'CONFIRMED'),
(7,6,7,'Anniversary','2026-05-10 18:00','2026-05-10 23:00',200,'CONFIRMED'),
(8,7,8,'Seminar','2026-06-01 09:00','2026-06-01 16:00',140,'CONFIRMED'),
(9,8,9,'Wedding','2026-06-10 11:00','2026-06-10 23:00',450,'CONFIRMED'),
(10,9,10,'Workshop','2026-07-01 09:00','2026-07-01 15:00',120,'CONFIRMED');

INSERT INTO service (service_name, pricing_model, base_price) VALUES
('Catering','PER_GUEST',40),
('Audio Visual','FLAT',500),
('Decoration','FLAT',800),
('Security','PER_HOUR',50),
('Photography','FLAT',600),
('Live Band','FLAT',1000),
('DJ','FLAT',700),
('Lighting','FLAT',400),
('Stage Setup','FLAT',900),
('Cleaning','FLAT',300);

INSERT INTO event_booking_service (event_booking_id, service_id, quantity, unit_price) VALUES
(1,1,250,40),
(2,2,1,500),
(3,3,1,800),
(4,4,5,50),
(5,5,1,600),
(6,6,1,1000),
(7,7,1,700),
(8,8,1,400),
(9,9,1,900),
(10,10,1,300);

INSERT INTO payment (customer_id, amount, method, status, room_booking_id, event_booking_id) VALUES
(1,500,'CARD','PAID',1,NULL),
(2,600,'CARD','PAID',2,NULL),
(3,300,'CASH','PAID',3,NULL),
(4,800,'ONLINE','PAID',NULL,1),
(5,400,'CARD','PENDING',NULL,2),
(6,1200,'ONLINE','PAID',NULL,3),
(7,700,'CARD','REFUNDED',4,NULL),
(8,900,'BANK_TRANSFER','PAID',NULL,4),
(9,1500,'ONLINE','PAID',NULL,9),
(10,650,'CARD','PAID',10,NULL);

INSERT INTO staff (branch_id, first_name, last_name, role, email, phone) VALUES
(1,'Alice','Green','Event Manager','alice.green@aurora.com','0710000001'),
(1,'Ben','Hall','Server','ben.hall@aurora.com','0710000002'),
(2,'Cara','Mills','Chef','cara.mills@aurora.com','0710000003'),
(2,'Dan','Price','Security','dan.price@aurora.com','0710000004'),
(3,'Eva','Stone','AV Technician','eva.stone@aurora.com','0710000005'),
(4,'Finn','Wright','Server','finn.wright@aurora.com','0710000006'),
(5,'Gina','Young','Decorator','gina.young@aurora.com','0710000007'),
(6,'Hugo','King','Event Manager','hugo.king@aurora.com','0710000008'),
(7,'Iris','Scott','Cleaner','iris.scott@aurora.com','0710000009'),
(8,'Jack','Baker','Security','jack.baker@aurora.com','0710000010');

INSERT INTO staff_assignment (event_booking_id, staff_id, assigned_role, hours_assigned) VALUES
(1,1,'Event Manager',10),
(1,2,'Server',8),
(2,3,'Chef',6),
(2,4,'Security',9),
(3,5,'AV Technician',7),
(4,6,'Server',5),
(5,7,'Decorator',6),
(6,8,'Event Manager',9),
(7,9,'Cleaner',4),
(8,10,'Security',7);

INSERT INTO feature (feature_name) VALUES
('Projector'),
('Stage'),
('Dance Floor'),
('Sound System'),
('Microphones'),
('LED Lighting'),
('Partition Wall'),
('VIP Seating'),
('Bar Area'),
('Wheelchair Access');

INSERT INTO hall_feature (hall_id, feature_id) VALUES
(1,2),
(1,3),
(2,1),
(3,4),
(4,8),
(5,6),
(6,7),
(7,10),
(8,9),
(9,5);

-- end of values--

-- querying on joins, select statment for nested query and more --
-- view on monthly summary of the whole branch --
CREATE OR REPLACE VIEW vw_branch_monthly_revenue AS
SELECT
    bh.branch_id,
    bh.branch_name,
    bh.city,
    DATE_FORMAT(p.payment_dt, '%Y-%m') AS revenue_month,
    SUM(p.amount) AS total_revenue
FROM payment p
JOIN branch_hotel bh
    ON bh.branch_id = (
        SELECT rb.branch_id
        FROM room_booking rb
        WHERE rb.room_booking_id = p.room_booking_id
        UNION
        SELECT eb.branch_id
        FROM event_booking eb
        WHERE eb.event_booking_id = p.event_booking_id
    )
WHERE p.status = 'PAID'
GROUP BY
    bh.branch_id,
    bh.branch_name,
    bh.city,
    DATE_FORMAT(p.payment_dt, '%Y-%m');

-- view to checck the banquet hall usage --
CREATE OR REPLACE VIEW vw_banquet_hall_utilisation AS
SELECT
    bh.hall_id,
    bh.hall_name,
    br.branch_name,
    COUNT(eb.event_booking_id) AS total_events,
    SUM(eb.guest_count) AS total_guests,
    AVG(eb.guest_count) AS avg_guests_per_event
FROM banquet_hall bh
JOIN branch_hotel br
    ON bh.branch_id = br.branch_id
LEFT JOIN event_booking eb
    ON bh.hall_id = eb.hall_id
    AND eb.booking_status IN ('CONFIRMED','COMPLETED')
GROUP BY
    bh.hall_id,
    bh.hall_name,
    br.branch_name;

-- advanced queries --
-- top branch by month --
SELECT
  bh.branch_id,
  bh.branch_name,
  DATE_FORMAT(p.payment_dt, '%Y-%m') AS revenue_month,
  SUM(p.amount) AS total_revenue
FROM payment p
JOIN branch_hotel bh
  ON bh.branch_id = COALESCE(
      (SELECT rb.branch_id
       FROM room_booking rb
       WHERE rb.room_booking_id = p.room_booking_id),
      (SELECT eb.branch_id
       FROM event_booking eb
       WHERE eb.event_booking_id = p.event_booking_id)
  )
JOIN chain c
  ON c.chain_id = bh.chain_id
WHERE p.status = 'PAID'
GROUP BY bh.branch_id, bh.branch_name, DATE_FORMAT(p.payment_dt, '%Y-%m')
ORDER BY revenue_month, total_revenue DESC;

-- halls hosting 2 or more events --
SELECT
  bhall.hall_name,
  br.branch_name,
  COUNT(*) AS event_count
FROM event_booking eb
JOIN banquet_hall bhall ON bhall.hall_id = eb.hall_id
JOIN branch_hotel br ON br.branch_id = bhall.branch_id
WHERE eb.booking_status IN ('CONFIRMED','COMPLETED')
GROUP BY bhall.hall_name, br.branch_name
HAVING COUNT(*) >= 2
ORDER BY event_count DESC;

-- customer hierarchy by amount spent --
SELECT
  c.customer_id,
  CONCAT(c.first_name,' ',c.last_name) AS customer_name,
  SUM(CASE WHEN p.status='PAID' THEN p.amount ELSE 0 END) AS total_paid,
  CASE
    WHEN SUM(CASE WHEN p.status='PAID' THEN p.amount ELSE 0 END) >= 1500 THEN 'HIGH'
    WHEN SUM(CASE WHEN p.status='PAID' THEN p.amount ELSE 0 END) >= 700  THEN 'MEDIUM'
    ELSE 'LOW'
  END AS spend_segment
FROM customer c
LEFT JOIN payment p ON p.customer_id = c.customer_id
GROUP BY c.customer_id, customer_name
ORDER BY total_paid DESC;

-- events costing more than the average of the total event booking --
SELECT
  eb.event_booking_id,
  eb.event_title,
  SUM(ebs.quantity * ebs.unit_price) AS service_cost
FROM event_booking eb
JOIN event_booking_service ebs ON ebs.event_booking_id = eb.event_booking_id
GROUP BY eb.event_booking_id, eb.event_title
HAVING service_cost >
  (SELECT AVG(x.event_cost)
   FROM (
     SELECT SUM(quantity * unit_price) AS event_cost
     FROM event_booking_service
     GROUP BY event_booking_id
   ) x)
ORDER BY service_cost DESC;

-- rank the services by revenue --
SELECT *
FROM (
  SELECT
    s.service_name,
    SUM(ebs.quantity * ebs.unit_price) AS total_service_revenue,
    RANK() OVER (ORDER BY SUM(ebs.quantity * ebs.unit_price) DESC) AS rnk
  FROM event_booking_service ebs
  JOIN service s ON s.service_id = ebs.service_id
  GROUP BY s.service_id, s.service_name
) t
WHERE rnk <= 3
ORDER BY rnk;

-- done with 5 query --

-- stored function use --

SELECT fn_event_service_total(1) AS total_service_cost;

-- stored procedure use --

CALL sp_events_in_hall_range(
  1,
  '2026-03-01 00:00:00',
  '2026-03-31 23:59:59'
);


-- optimize query yet to do --

-- optimize by removing the subquery --
-- monthly reveniue per branch --
SELECT
  bh.branch_name,
  DATE_FORMAT(p.payment_dt, '%Y-%m') AS month,
  SUM(p.amount) AS total_revenue
FROM payment p
LEFT JOIN room_booking rb
  ON rb.room_booking_id = p.room_booking_id
LEFT JOIN event_booking eb
  ON eb.event_booking_id = p.event_booking_id
JOIN branch_hotel bh
  ON bh.branch_id = COALESCE(rb.branch_id, eb.branch_id)
JOIN chain c
  ON c.chain_id = bh.chain_id
WHERE p.status = 'PAID'
GROUP BY bh.branch_name, DATE_FORMAT(p.payment_dt, '%Y-%m')
ORDER BY month, total_revenue DESC;


-- pre aggregate before rank for ranking sales based on the service revenue --
WITH svc AS (
  SELECT
    s.service_id,
    s.service_name,
    SUM(ebs.quantity * ebs.unit_price) AS total_service_revenue
  FROM event_booking_service ebs
  JOIN service s
    ON s.service_id = ebs.service_id
  GROUP BY s.service_id, s.service_name
)
SELECT *
FROM (
  SELECT
    service_name,
    total_service_revenue,
    RANK() OVER (ORDER BY total_service_revenue DESC) AS rnk
  FROM svc
) t
WHERE rnk <= 3
ORDER BY rnk;

-- multi-table join--
SELECT
  rb.room_booking_id,
  CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
  bh.branch_name,
  rb.check_in,
  rb.check_out,
  rb.booking_status
FROM room_booking rb
JOIN customer c
  ON rb.customer_id = c.customer_id
JOIN branch_hotel bh
  ON rb.branch_id = bh.branch_id
ORDER BY rb.check_in;
