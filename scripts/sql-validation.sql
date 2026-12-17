-- Azure SQL Database (sql-homelab-raja01 / db-homelab-app01)
-- Ticket #26: PaaS Database Table Creation & Query Verification

CREATE TABLE Tickets (
    Id INT PRIMARY KEY,
    Title VARCHAR(50)
);

INSERT INTO Tickets VALUES (26, 'Azure SQL RDS Test');

SELECT * FROM Tickets;
