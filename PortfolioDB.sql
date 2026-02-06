use PortfolioDB;

SELECT *
FROM Users;

SELECT *
from Stocks;

SELECT
    P.portfolio_name,
    S.ticker,
    H.total_quantity,
    H.average_cost,
    MP.current_price,
    (H.total_quantity * MP.current_price) AS Total_Value
FROM Holdings H
    JOIN Portfolios P ON H.portfolio_id = P.portfolio_id
    JOIN Stocks S ON H.stock_id = S.stock_id
    JOIN Market_Prices MP ON S.stock_id = MP.stock_id;


