create database excelrProject;

use excelrProject;

SHOW VARIABLES LIKE 'local_infile';

SET GLOBAL local_infile = 1;



create table debit_credit_banking_data (
	customer_ID VARCHAR(100),
    customer_Name VARCHAR(100),
    account_Number int,
    transaction_Date date,
    transaction_Type VARCHAR(20),
    amount double,
    balance double,
    description VARCHAR(100),
    branch VARCHAR(100),
    transaction_method VARCHAR(50),
    currency VARCHAR(10),
    bank_name VARCHAR(50)
);

LOAD DATA LOCAL INFILE 
'D:/SUJAL/Excelr/Project/Bank Analytics - 04022026/Dataset/Debit_Credit_banking_data.csv'
INTO TABLE debit_credit_banking_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


select * from debit_credit_banking_data;

drop table debit_credit_banking_data;

select count(*) from debit_credit_banking_data;




-- Q1. Total credit Amount 
select round(sum(amount), 2)Total_Credit_Amt
from debit_credit_banking_data
where transaction_Type = "Credit";

-- Q2. Total debit Amount 
select round(sum(amount), 2)Total_Debit_Amt
from debit_credit_banking_data
where transaction_Type = "Debit";


-- Q3. Credit - Debit Ratio
select round(sum(case when transaction_Type = "Credit" then amount else 0 end), 2)Total_Credit,
	   round(sum(case when transaction_Type = "Debit" then amount else 0 end), 2)Total_Debit,
	   round(sum(case when transaction_Type = "Credit" then amount else 0 end) / sum(case when transaction_Type = "Debit" then amount else 0 end), 4)Credit_Debit_Ration
from debit_credit_banking_data;

-- Q4. Net Transaction Amount
select round(sum(case when transaction_Type = "Credit" then amount else 0 end), 2)Total_Credit,
	   round(sum(case when transaction_Type = "Debit" then amount else 0 end),2)Total_Debit,
       round(sum(case when transaction_Type = "Credit" then amount else 0 end) - sum(case when transaction_Type = "Debit" then amount else 0 end), 2)Net_Transaction_Amt
from debit_credit_banking_data;


-- Q5. Month-wise credit
select mname, credit_amt
from ( select month(transaction_Date), monthname(transaction_Date)mname, round(sum(amount), 2)credit_amt
		from debit_credit_banking_data
        where transaction_Type = "Credit"
        group by 1, 2
        order by 1
)abc;

-- Q6. Month-wise Debit
select mname, debit_amt
from ( select month(transaction_Date), monthname(transaction_Date)mname, round(sum(amount), 2)debit_amt
		from debit_credit_banking_data
        where transaction_Type = "Debit"
        group by 1, 2
        order by 1
)abc;


-- Q7. Total Transaction Amount by Branch
select branch, round(sum(amount), 2)Total_Amt
from debit_credit_banking_data
group by 1
order by Total_Amt desc;


-- Q8. Transaction Volumne by Bank
select bank_name, round(sum(amount), 2)Total_Amt
from debit_credit_banking_data
group by 1
order by Total_Amt desc;


-- Q9. Branch Transaction Growth
-- i.e. growth% = (CP - PPeroid) / PPEroid * 100
delimiter @
create procedure branch_growth(p_branch varchar(30))
begin
		select branch, month_name, total_amt,
		   round((total_amt - lag(total_amt) over(partition by branch order by month_num)) / lag(total_amt) over(partition by branch order by month_num)* 100 ,2)Growth_Percentage
	from (select branch, month(transaction_Date)month_num, monthname(transaction_Date)month_name, round(sum(amount), 2)total_amt
	from debit_credit_banking_data
	group by 1,2,3
    order by 2,3)xyz
	where branch = p_branch;
    
end@
delimiter ;

call branch_growth("Main Branch");

select branch from debit_credit_banking_data;


-- Q10. Account Activity
select account_number,
	round(count(*) / round(max(balance), 2), 4)acc_activity
from debit_credit_banking_data
group by 1;


-- Q11. Day wise Transaction
select dname, total_transaction, (total_transaction - lag(total_transaction) over(order by dno))Difference
from(select weekday(transaction_Date)dno, dayname(transaction_Date)dname, count(*)total_transaction
		from debit_credit_banking_data
        group by 1, 2
        order by 1)day_wise;

-- Q12. Month wise transaction
select mname, total_transaction, (total_transaction - lag(total_transaction) over(order by mno))Difference
from(select month(transaction_Date)mno, monthname(transaction_Date)mname, count(*)total_transaction
		from debit_credit_banking_data
        group by 1, 2
        order by 1)month_wise;
        
-- Q13. High Risk Withdrawal Flag
SELECT 
    account_Number,
    transaction_date,
    transaction_type,
    amount,
    CASE 
        WHEN transaction_type = 'Debit' AND amount > 4000
        THEN 'High Risk Withdrawal'
        ELSE 'Normal'
    END AS risk_flag
FROM debit_credit_banking_data
where transaction_type = 'Debit';


-- Q14. Monthly Suspicious Transaction Frequency
SELECT 
    YEAR(transaction_date) AS year,
    MONTH(transaction_date) AS month,
    COUNT(*) AS suspicious_transactions
FROM debit_credit_banking_data
WHERE amount > 4000
GROUP BY YEAR(transaction_date), MONTH(transaction_date)
ORDER BY year, month;

select branch from debit_credit_banking_data;