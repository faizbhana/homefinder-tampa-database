-- ISM 4212 Group C HomeFinder Tampa D4 live demo

-- Query 1: Which available Tampa properties have >=2 bedrooms and rent <= $3,000?
SELECT p.PropertyID, p.StreetAddress, z.City, p.Bedrooms,
       p.MonthlyRent, a.FirstName || ' ' || a.LastName AS ManagingAgent
FROM Property AS p
JOIN Zip_Code AS z ON p.ZipCode = z.ZipCode
JOIN Agent AS a ON p.AgentID = a.AgentID
WHERE p.ListingStatus = 'Available' AND z.City = 'Tampa'
  AND p.Bedrooms >= 2 AND p.MonthlyRent <= 3000
ORDER BY p.MonthlyRent, p.StreetAddress;

-- Query 2: How many leases and how much recorded commission per leasing agent?
SELECT a.AgentID, a.FirstName || ' ' || a.LastName AS AgentName,
       COUNT(l.LeaseID) AS LeasesSigned,
       ROUND(COALESCE(SUM(c.CommissionAmount), 0), 2) AS CommissionEarned
FROM Agent AS a
LEFT JOIN Lease AS l ON l.FacilitatingAgentID = a.AgentID
LEFT JOIN Commission AS c ON c.LeaseID = l.LeaseID
GROUP BY a.AgentID, a.FirstName, a.LastName
ORDER BY CommissionEarned DESC, AgentName;

-- Query 3: Which TENANT-FACING lease invoices are unpaid or marked overdue?
SELECT i.InvoiceID, p.StreetAddress, z.City, 
        a.FirstName || ' ' || a.LastName AS ManagingAgent, 
        l.StartDate AS LeaseStart, i.AmountDue, i.DueDate, i.PaymentStatus
FROM Invoice AS i
JOIN Lease AS l ON i.LeaseID = l.LeaseID
JOIN Property AS p ON l.PropertyID = p.PropertyID
JOIN Zip_Code AS z ON p.ZipCode = z.ZipCode
Join Agent AS a on p.AgentID = a.AgentID
WHERE i.PaymentStatus IN ('Unpaid', 'Overdue')
ORDER BY i.DueDate, i.InvoiceID;
