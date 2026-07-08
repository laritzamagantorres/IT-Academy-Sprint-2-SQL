USE transactions;

-- Exercici 2

#Utilitzant JOIN realitzaràs les següents consultes:
#Llistat dels països que estan generant vendes.

SELECT DISTINCT c.country
FROM company c
JOIN transaction t ON c.id = t.company_id
WHERE declined = 0;


#Des de quants països es generen les vendes.
SELECT count(distinct c.country)
FROM company c
JOIN transaction t ON c.id = t.company_id
WHERE declined = 0;


#Identifica la companyia amb la mitjana més gran de vendes.
SELECT c.id, c.company_name, round(avg(t.amount),2) as media
FROM company c
JOIN transaction t ON c.id = t.company_id
WHERE declined = 0
GROUP BY c.id, c.company_name
ORDER BY media desc
LIMIT 1;

-- Exercici 3

#Utilitzant només subconsultes (sense utilitzar JOIN):
#Mostra totes les transaccions realitzades per empreses d'Alemanya.

SELECT *
FROM transaction t
WHERE company_id IN (
		SELECT c.id
        FROM company c 
        WHERE c.country = 'Germany') 
AND t.declined = 0;


#Llista les empreses que han realitzat transaccions per un amount superior a la mitjana de totes les transaccions.
SELECT c.id, c.company_name
FROM company c
WHERE c.id IN (
		SELECT t.company_id
		FROM transaction t
		WHERE t.amount > (
					SELECT avg(t.amount)
                    FROM transaction t)
		AND t.declined = 0
				);



#Eliminaran del sistema les empreses que no tenen transaccions registrades, entrega el llistat d'aquestes empreses.
SELECT c.id, c.company_name
FROM company c
WHERE c.id NOT IN (
		SELECT t.company_id
		FROM transaction t
		);


-- Exercici 4
#La teva tasca és dissenyar i crear una taula anomenada "credit_card" que emmagatzemi detalls crucials sobre les targetes de crèdit.
#La nova taula ha de ser capaç d'identificar de manera única cada targeta i establir una relació adequada amb les altres dues taules ("transaction" i "company"). 
#Després de crear la taula serà necessari que ingressis la informació del document denominat "dades_introduir_credit". 
#Recorda mostrar el diagrama i realitzar una breu descripció d'aquest.

CREATE TABLE credit_card(
id VARCHAR (60) PRIMARY KEY,
iban VARCHAR (60),
pan VARCHAR (60),
pin VARCHAR (60),
cvv VARCHAR (60),
expiring_date VARCHAR (60)
);

SELECT * FROM credit_card;
DESCRIBE credit_card;

SELECT MAX(CHAR_LENGTH(id))
FROM credit_card;

-- Uso el ALTER TABLE para modificar el VARCHAR de id,no hace falta que sea grande y es mejor dejarlo en uno menor, 15 por ejemplo.
ALTER TABLE credit_card
MODIFY id VARCHAR(15) NOT NULL;

SHOW CREATE TABLE transaction;

ALTER TABLE transaction
ADD CONSTRAINT fk_transaction_credit_card
FOREIGN KEY (credit_card_id) REFERENCES credit_card(id);


-- Exercici 5
#El departament de Recursos Humans ha identificat un error en el número de compte associat a la targeta de crèdit amb ID CcU-2938.
#La informació que ha de mostrar-se per a aquest registre és: TR323456312213576817699999. 
#Recorda mostrar que el canvi es va realitzar.

SELECT *
FROM credit_card 
WHERE id = 'CcU-2938';

UPDATE credit_card
SET iban = 'TR323456312213576817699999'
WHERE id = 'CcU-2938';

SELECT * FROM credit_card
WHERE iban = 'TR323456312213576817699999';


-- Exercici 6
-- Se rellenan las tablas company y credit_card con datos coherentes (aunque permiten NULL) para simular un registro realista, para el ejercicio;
-- la FK solo exige que el id exista.

INSERT INTO company (id, company_name, phone, email, country, website)
VALUES ('B-9999', 'Test Company SL', '+34911234567', 'contacto@testcompany.com', 'España', 'www.testcompany.com');

INSERT INTO credit_card (id, iban, pan, pin, cvv, expiring_date)
VALUES ('CCU-9999', 'ES9121000418450200051332', '4111111111111111', '1234', '123', '12/28');

INSERT INTO transaction (id, credit_card_id, company_id, user_id, lat, longitude, amount, declined)
VALUES ('108B1D1D-5B23-A76C-55EF-C568E49A99DD', 'CCU-9999', 'B-9999', 9999, 829.999, -117.999, 111.11, 0);

SELECT * FROM transaction
WHERE id = '108B1D1D-5B23-A76C-55EF-C568E49A99DD';

-- Exercici 7
#Des de recursos humans et sol·liciten eliminar la columna "pan" de la taula credit_card. Recorda mostrar el canvi realitzat.

ALTER TABLE credit_card
DROP COLUMN pan;

SELECT * FROM credit_card;

-- Exercici 8
-- Descarrega els arxius CSV que trobaràs a l'apartat de recursos.
-- Estudia'ls i dissenya una base de dades amb un esquema d'estrella que contingui, almenys 4 taules de les quals puguis realitzar les següents consultes:
-- La taula de products.csv l'utilitzarem més endavant.

CREATE DATABASE sprint2_estrella;
USE sprint2_estrella;

CREATE TABLE users(
    id INT PRIMARY KEY,
    name VARCHAR(100),
    surname VARCHAR(100),
    phone VARCHAR(50),
    email VARCHAR(100),
    birth_date DATE,
    country VARCHAR(50),
    city VARCHAR(100),
    postal_code VARCHAR(50),
    address VARCHAR(255),
    signup_date DATE,
    user_segment VARCHAR(100),
    income_band VARCHAR(100)   
    );

    
CREATE TABLE companies(
    company_id VARCHAR(15) PRIMARY KEY,
    company_name VARCHAR(255),
    phone VARCHAR(50),
    email VARCHAR(100),
    country VARCHAR(100),
    website VARCHAR(255),
    merchant_category VARCHAR(100),
    merchant_price_position VARCHAR(50)
);

CREATE TABLE credit_cards(
    id VARCHAR(15) PRIMARY KEY,
    user_id INT,
    iban VARCHAR(50),
    pan VARCHAR(50),
    pin VARCHAR(10),
    cvv VARCHAR(10),
    track1 VARCHAR(255),
    track2 VARCHAR(255),
    expiring_date DATE,
    card_type VARCHAR(50),
    card_renewal_flag TINYINT(1)
);

CREATE TABLE transactions(
	id VARCHAR(50) PRIMARY KEY,
    card_id VARCHAR(15),
    business_id VARCHAR(15),
    timestamp DATETIME,
    amount DECIMAL(10,2),
    declined TINYINT(1),
    product_ids VARCHAR(255),
    user_id INT,
    lat DOUBLE,
    longitude DOUBLE,
    discount_amount DECIMAL(5,2),
    tax_amount DECIMAL(10,2),
    shipping_amount DECIMAL(10,2),
    channel VARCHAR(50),
    campaign_id VARCHAR(50),
    device_type VARCHAR(50),
    is_international TINYINT(1),
    decline_reason VARCHAR(255),
    distance_km DECIMAL(10,2)
);

SHOW TABLES;
-- Para permitir acceso al disco local, hago esto:
SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

-- Importo los datos desde el disco local a cada una de las tablas:
LOAD DATA LOCAL INFILE 'C:/Users/magan/OneDrive/Documentos/Proyectos/SQL/N1-Ex.8__american_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS
		(id, name, surname, phone, email, @birth_date, country, city, postal_code, address, signup_date, user_segment, income_band)
SET 
birth_date = STR_TO_DATE(@birth_date, "%b %e, %Y");

SHOW WARNINGS;
SELECT @@lc_time_names;
TRUNCATE TABLE users;

SELECT COUNT(*) FROM users;
SELECT * FROM users;

 LOAD DATA LOCAL INFILE 'C:/Users/magan/OneDrive/Documentos/Proyectos/SQL/N1-Ex.8__european_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS
	(id, name, surname, phone, email, @birth_date, country, city, postal_code, address, signup_date, user_segment, income_band)
SET 
birth_date = STR_TO_DATE(@birth_date, "%b %e, %Y");   
    
 LOAD DATA LOCAL INFILE 'C:/Users/magan/OneDrive/Documentos/Proyectos/SQL/N1-Ex.8__companies.csv'
 INTO TABLE companies
 FIELDS TERMINATED BY ','
 OPTIONALLY ENCLOSED BY '"'
 IGNORE 1 ROWS
	(company_id, company_name, phone, email, country, website, merchant_category, merchant_price_position);

SELECT COUNT(*) FROM companies;
SELECT * FROM companies;

LOAD DATA LOCAL INFILE 'C:/Users/magan/OneDrive/Documentos/Proyectos/SQL/N1-Ex.8__credit_cards.csv'
INTO TABLE credit_cards
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS
	(id, user_id, iban, pan, pin, cvv, track1, track2, @expiring_date, card_type, card_renewal_flag)
SET
expiring_date = STR_TO_DATE(@expiring_date, "%m/%d/%y");

SELECT COUNT(*) FROM credit_cards;
SELECT * FROM credit_cards;


LOAD DATA LOCAL INFILE 'C:/Users/magan/OneDrive/Documentos/Proyectos/SQL/N1-Ex.8__transactions.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ';'
OPTIONALLY ENCLOSED BY '"'
IGNORE 1 ROWS
(id, card_id, business_id, timestamp, amount, declined, product_ids, user_id, lat, longitude, discount_amount, tax_amount, 
shipping_amount, channel, campaign_id, device_type, is_international, decline_reason, distance_km);

SELECT * FROM transactions
LIMIT 5;

-- Creo las Foreign keys para las tablas según sus relaciones:

ALTER TABLE transactions
ADD CONSTRAINT fk_transactions_cards
FOREIGN KEY (card_id)
REFERENCES credit_cards(id);

ALTER TABLE transactions
ADD CONSTRAINT fk_transactions_users
FOREIGN KEY (user_id)
REFERENCES users(id);

ALTER TABLE transactions
ADD CONSTRAINT fk_transactions_companies
FOREIGN KEY (business_id)
REFERENCES companies(company_id);

ALTER TABLE credit_cards
ADD CONSTRAINT fk_credit_cards_users
FOREIGN KEY (user_id)
REFERENCES users(id);
    
SHOW CREATE TABLE transactions;

-- Exercici 9
-- Realitza una subconsulta que mostri tots els usuaris amb més de 80 transaccions utilitzant almenys 2 taules.

SELECT u.id, u.name, u.surname
FROM users u
WHERE u.id IN
			(SELECT t.user_id
			FROM transactions t
			GROUP BY t.user_id
			HAVING COUNT(*) > 80);
            
-- si se desea ver la cantidad de transacciones de cada user, hacemos la subconsulta en una JOIN.
SELECT u.id, u.name, u.surname, q.total_transactions
FROM users u
JOIN (
    SELECT user_id, COUNT(*) AS total_transactions
    FROM transactions
    GROUP BY user_id
    HAVING COUNT(*) > 80
) q ON u.id = q.user_id;

-- Exercici 10
-- Mostra la mitjana d'amount per IBAN de les targetes de crèdit a la companyia Donec Ltd, utilitza almenys 2 taules.

SELECT cc.iban, ROUND(AVG(t.amount),2) AS media_amount_por_iban
FROM transactions t
JOIN credit_cards cc ON cc.id = t.card_id
JOIN companies c ON c.company_id = t.business_id
WHERE c.company_name = 'Donec Ltd'
GROUP BY cc.iban;



-- NIVEL 2

-- Exercici 1
-- Identifica els cinc dies que es va generar la quantitat més gran d'ingressos a l'empresa per vendes. Mostra la data de cada transacció juntament amb el total de les vendes.

SELECT DATE(timestamp), sum(amount) AS ingresos_totales
FROM transactions
WHERE declined = 0
GROUP BY DATE(timestamp)
ORDER BY ingresos_totales DESC
LIMIT 5;



-- Exercici 2
-- Presenta el nom, telèfon, país, data i amount, d'aquelles empreses que van realitzar transaccions amb un valor comprès entre 350 i 400 euros i en alguna d'aquestes dates:
-- 29 d'abril del 2015, 20 de juliol del 2018 i 13 de març del 2024. Ordena els resultats de major a menor quantitat.

SELECT c.company_name, c.phone, c.country, DATE(t.timestamp) AS fecha_transacción, t.amount
FROM transactions t
JOIN companies c ON c.company_id = t.business_id
WHERE t.amount BETWEEN 350 AND 400 
	AND DATE(t.timestamp) IN ('2015-04-29', '2018-07-20', '2024-03-13')
    AND declined = 0
ORDER BY t.amount DESC;


-- Exercici 3
-- Necessitem optimitzar l'assignació dels recursos i dependrà de la capacitat operativa que es requereixi,
-- per la qual cosa et demanen la informació sobre la quantitat de transaccions que realitzen les empreses,
-- però el departament de recursos humans és exigent i vol un llistat de les empreses on especifiquis si tenen igual o més de 400 transaccions o menys.

-- Uso la expresión condicional CASE:
SELECT c.company_name, COUNT(t.id) AS cantidad_transacciones,
    CASE
        WHEN COUNT(t.id) >= 400 THEN '400 o más transacciones'
        ELSE 'Menos de 400 transacciones'
    END AS clasificacion
FROM companies c
JOIN transactions t 
    ON c.company_id = t.business_id
GROUP BY c.company_name
ORDER BY cantidad_transacciones DESC;


-- Exercici 4
-- Elimina de la taula transaction el registre amb ID 000447FE-B650-4DCF-85DE-C7ED0EE1CAAD de la base de dades.

DELETE FROM transactions
WHERE id= '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

SELECT * 
FROM transactions
LIMIT 5;



-- Exercici 5
-- La secció de màrqueting desitja tenir accés a informació específica per a realitzar anàlisi i estratègies efectives.
-- S'ha sol·licitat crear una vista que proporcioni detalls clau sobre les companyies i les seves transaccions. 
-- Serà necessària que creïs una vista anomenada VistaMarketing que contingui la següent informació:
-- Nom de la companyia. Telèfon de contacte. País de residència. Mitjana de compra realitzat per cada companyia. 
-- Presenta la vista creada, ordenant les dades de major a menor mitjana de compra.

CREATE VIEW VistaMarketing AS
SELECT c.company_name, c.phone, c.country, AVG(t.amount) as media_compra
FROM companies c 
JOIN transactions t ON c.company_id = t.business_id
WHERE t.declined = 0
GROUP BY c.company_name, c.phone, c.country;

SELECT company_name, phone, country, media_compra
FROM VistaMarketing
ORDER BY media_compra DESC;


-- NIVEL 3

-- Ejercicio 1
-- Crea una nueva tabla que refleje el estado de las tarjetas de crédito basado en si las tres últimas transacciones han sido declinadas
-- entonces es inactivo, si al menos una no es rechazada entonces es activo.
-- Partiendo de esta tabla responde: Cuántas tarjetas están activas?

SELECT card_id, declined, timestamp,
	ROW_NUMBER() OVER(PARTITION BY card_id
		ORDER BY timestamp DESC) AS numero_transaccion
FROM transactions;

WITH ultimas_transacciones AS (
	SELECT card_id, declined, timestamp,
		ROW_NUMBER() OVER(PARTITION BY card_id
			ORDER BY timestamp DESC) AS numero_transaccion
	FROM transactions)
SELECT card_id, declined, timestamp, numero_transaccion
FROM ultimas_transacciones
WHERE numero_transaccion <=3;

WITH ultimas_transacciones AS (
    SELECT card_id, declined, timestamp,
        ROW_NUMBER() OVER (PARTITION BY card_id
            ORDER BY timestamp DESC) AS numero_transaccion
    FROM transactions)
SELECT card_id,
	CASE
		WHEN sum(declined) = 3 THEN 'INACTIVA'
        ELSE 'ACTIVA'
	END AS estado
FROM ultimas_transacciones
WHERE numero_transaccion <=3
GROUP BY card_id;

-- Una vez visualizado los resultados, creo la tabla y agrego la información que he visualizado, añadiendo la instrucción DROP TABLE IF EXISTS,
-- que no añadí en los anteriores ejercicios pero ahora entiendo que es mejor hacerlo, y asi reutilizar el script mientras voy probando resultados:

DROP TABLE IF EXISTS estado_tarjetas;
CREATE TABLE estado_tarjetas AS

WITH ultimas_transacciones AS (
    SELECT card_id, declined, timestamp,
        ROW_NUMBER() OVER (PARTITION BY card_id
            ORDER BY timestamp DESC) AS numero_transaccion
    FROM transactions
)
SELECT card_id,
    CASE
        WHEN SUM(declined) = 3 THEN 'INACTIVA'
        ELSE 'ACTIVA'
    END AS estado
FROM ultimas_transacciones
WHERE numero_transaccion <= 3
GROUP BY card_id;
 
SELECT * FROM estado_tarjetas;

SELECT COUNT(*) AS TarjetasActivas
FROM estado_tarjetas
WHERE estado = 'ACTIVA';

SELECT COUNT(*) AS TarjetasInactivas
FROM estado_tarjetas
WHERE estado = 'INACTIVA';


-- Ejercicio 2
-- Crea una tabla con la que podamos unir los datos del archivo de products.csv con la base de datos creada (ya que hasta ahora no podíamos hacerlo),
-- teniendo en cuenta que desde transaction tienes product_ids. Genera la siguiente consulta:
-- Necesitamos conocer el número de veces que se ha vendido cada producto.


DROP TABLE IF EXISTS products;

CREATE TABLE products (
    id INT PRIMARY KEY,
    product_name VARCHAR(100),
    price DECIMAL(10,2),
    colour VARCHAR(20),
    weight DECIMAL(5,2),
    warehouse_id VARCHAR(10),
    category VARCHAR(50),
    brand VARCHAR(50),
    cost DECIMAL(10,2),
    launch_date DATE
);
LOAD DATA LOCAL INFILE 'C:/Users/magan/OneDrive/Documentos/Proyectos/SQL/N1-Ex.8__products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, product_name, @price, colour, weight, warehouse_id, category, brand, @cost, launch_date)
SET
	price = REPLACE (@price, '$', ''),
    cost = REPLACE (@cost, '$', '');

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

DROP TABLE IF EXISTS transaction_products;

CREATE TABLE transaction_products (
    transaction_id VARCHAR(50),
    product_id INT,

    PRIMARY KEY (transaction_id, product_id),

    CONSTRAINT fk_transaction_products_transaction
        FOREIGN KEY (transaction_id)
        REFERENCES transactions(id),

    CONSTRAINT fk_transaction_products_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
);

INSERT INTO transaction_products (transaction_id, product_id)
SELECT
    t.id AS transaction_id,
    jt.product_id
FROM transactions AS t
JOIN JSON_TABLE(
    t.product_ids,
    '$[*]' COLUMNS (
        product_id INT PATH '$'
    )
) AS jt;

INSERT INTO transaction_products (transaction_id, product_id)
SELECT
    t.id AS transaction_id,
    jt.product_id
FROM transactions AS t
JOIN JSON_TABLE(
    CONCAT('[', t.product_ids, ']'),
    '$[*]' COLUMNS (
        product_id INT PATH '$'
    )
) AS jt;
TRUNCATE TABLE transaction_products;


SELECT *
FROM transaction_products;

SELECT p.id AS product_id, p.product_name, COUNT(tp.product_id) AS veces_vendido
FROM products AS p
JOIN transaction_products AS tp ON p.id = tp.product_id
JOIN transactions t ON tp.transaction_id = t.id
WHERE t.declined = 0
GROUP BY p.id, p.product_name
ORDER BY veces_vendido DESC;


