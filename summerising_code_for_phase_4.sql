USE `Profit_Navigator`;


USE Profit_Navigator;



SELECT
    t.Trip_ID,
    t.Trip_Name,
    t.Destination,

    COUNT(b.Booking_ID) AS Total_Bookings,

    SUM(b.Final_Price) AS Total_Revenue,

    SUM(b.Passengers) * t.Base_Cost AS Estimated_Base_Cost,

    COALESCE(exp_summary.Total_Expenses, 0) AS Total_Extra_Expenses,

    SUM(b.Final_Price)
        - (SUM(b.Passengers) * t.Base_Cost)
        - COALESCE(exp_summary.Total_Expenses, 0)
        AS Estimated_Profit

FROM Trips t

JOIN Bookings b
    ON b.Trip_ID = t.Trip_ID
    AND b.Status = 'COMPLETED'

LEFT JOIN
(
    SELECT
        b2.Trip_ID,
        SUM(e.Cost_Amount) AS Total_Expenses

    FROM Trip_Expenses e

    JOIN Bookings b2
        ON b2.Booking_ID = e.Booking_ID

    GROUP BY b2.Trip_ID

) AS exp_summary

    ON exp_summary.Trip_ID = t.Trip_ID

GROUP BY
    t.Trip_ID,
    t.Trip_Name,
    t.Destination,
    t.Base_Cost,
    exp_summary.Total_Expenses

ORDER BY Estimated_Profit DESC;




SELECT
    DATE_FORMAT(Booking_Date, '%Y-%m') AS Booking_Month,

    COUNT(*) AS Bookings_Count,

    SUM(Final_Price) AS Total_Revenue,

    AVG(Final_Price) AS Avg_Booking_Value

FROM Bookings

WHERE Status = 'COMPLETED'

GROUP BY Booking_Month

ORDER BY Booking_Month;



SELECT
    t.Trip_ID,
    t.Trip_Name,

    COUNT(*) AS Total_Bookings,

    SUM(
        CASE
            WHEN b.Status = 'CANCELLED'
            THEN 1
            ELSE 0
        END
    ) AS Cancelled_Count,

    ROUND(
        SUM(
            CASE
                WHEN b.Status = 'CANCELLED'
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        1
    ) AS Cancellation_Rate_Pct

FROM Bookings b

JOIN Trips t
    ON t.Trip_ID = b.Trip_ID

GROUP BY
    t.Trip_ID,
    t.Trip_Name

ORDER BY Cancellation_Rate_Pct DESC;




SELECT
    mc.Channel_ID,
    mc.Channel_Name,

    mc.Ad_Spend,
    mc.Leads,
    mc.Clicks,

    COUNT(DISTINCT c.Customer_ID) AS Customers_Acquired,

    COALESCE(
        SUM(b.Final_Price),
        0
    ) AS Revenue_Generated,

    ROUND(
        COALESCE(SUM(b.Final_Price), 0)
        / NULLIF(mc.Ad_Spend, 0),
        2
    ) AS Revenue_Per_Ad_Egp

FROM Marketing_Channels mc

LEFT JOIN Customers c
    ON c.Channel_ID = mc.Channel_ID

LEFT JOIN Bookings b
    ON b.Customer_ID = c.Customer_ID
    AND b.Status = 'COMPLETED'

GROUP BY
    mc.Channel_ID,
    mc.Channel_Name,
    mc.Ad_Spend,
    mc.Leads,
    mc.Clicks

ORDER BY Revenue_Per_Ad_Egp DESC;



SELECT
    t.Trip_ID,
    t.Trip_Name,

    ROUND(
        AVG(cr.Rating),
        2
    ) AS Avg_Rating,

    COUNT(cr.Review_ID) AS Reviews_Count,

    SUM(
        CASE
            WHEN cr.Complaint_Category <> 'No Complaint'
            THEN 1
            ELSE 0
        END
    ) AS Complaints_Count

FROM Trips t

JOIN Bookings b
    ON b.Trip_ID = t.Trip_ID

JOIN Customer_Reviews cr
    ON cr.Booking_ID = b.Booking_ID

GROUP BY
    t.Trip_ID,
    t.Trip_Name

HAVING COUNT(cr.Review_ID) > 0

ORDER BY Avg_Rating ASC;



SELECT
    c.Customer_ID,
    c.first_name,
    c.last_name,
    c.City,

    spend.Total_Spent,
    spend.Total_Bookings

FROM Customers c

JOIN
(
    SELECT
        Customer_ID,

        SUM(Final_Price) AS Total_Spent,

        COUNT(*) AS Total_Bookings

    FROM Bookings

    WHERE Status = 'COMPLETED'

    GROUP BY Customer_ID

) AS spend

    ON spend.Customer_ID = c.Customer_ID

ORDER BY spend.Total_Spent DESC

LIMIT 10;



SELECT
    t.Trip_ID,
    t.Trip_Name,

    SUM(b.Final_Price) AS Trip_Revenue

FROM Trips t

JOIN Bookings b
    ON b.Trip_ID = t.Trip_ID
    AND b.Status = 'COMPLETED'

GROUP BY
    t.Trip_ID,
    t.Trip_Name

HAVING SUM(b.Final_Price) >
(
    SELECT
        AVG(trip_totals.rev)

    FROM
    (
        SELECT
            SUM(b2.Final_Price) AS rev

        FROM Bookings b2

        WHERE b2.Status = 'COMPLETED'

        GROUP BY b2.Trip_ID

    ) AS trip_totals
)

ORDER BY Trip_Revenue DESC;